# Gegenlesen: frage-design-flugtracker-3

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3-store.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-1.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-2.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-3.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-4.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-5.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-3/gebaut-6.jpg · geschätzte Kosten: 0.77 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Teil 1: Blindurteil (DESIGN_STANDARD 4)

**Gesamturteil: 66/100. Rollfeld-Grün behalten. Noch keine Spitzen-App.**

Avinota sieht ordentlich, verständlich und weitgehend konsistent aus. Sie sieht aber noch nicht nach einem Produkt aus, bei dem ein sehr gutes Designstudio die letzten 20 Prozent herausgearbeitet hat. Die Grundidee „Taktlinie“ trägt. Die Ausführung bleibt zu häufig bei einer großen Zahl, einer Liste mit Trennlinien und einer grünen Aktion stehen.

Der Wechsel von Orchidee zu Grün ist eine Verbesserung der **Markeneigenständigkeit**, aber keine wesentliche Verbesserung der gestalterischen Qualität. Ich würde keine weitere Farbrunde machen.

**Einordnung meiner Aussagen:**

- **[Sicher]** Direkt auf den sechs Nachbildungen erkennbar oder rechnerisch überprüfbar.
- **[Gedächtnis]** Fachwissen über Gestaltung, Apple und Fluggastrechte, ohne aktuelle externe Gegenprüfung.
- **[Urteil]** Meine gestalterische oder produktstrategische Einschätzung, einschließlich sämtlicher Punktzahlen.

Ein vollkommen unvoreingenommenes Blindurteil ist nicht mehr möglich, da die früheren Bewertungen und Änderungen im Auftrag stehen. Ich bewerte die vorliegenden Bilder dennoch nach ihrem sichtbaren Ergebnis, nicht nach dem Aufwand der bisherigen Runden. Die tatsächliche SwiftUI-App, Animationen und Bedienung konnte ich nicht prüfen.

## 1.1 Bewertung je Bildschirm und gesamt

Alle Bewertungen in dieser Tabelle sind **[Urteil]**. „KI-Standard“ bezeichnet den gestalterischen Eindruck, nicht eine Behauptung über die tatsächliche Urheberschaft.

| Bildschirm | (a) Leicht, modern, hochwertig wie Spitzen-App? | (b) Studio oder KI-Standard? | (c) Rollfeld-Grün | Punkte |
|---|---|---|---|---:|
| **1 · Flüge** | Teilweise | Eher Studio, mit eigenständigem Ansatz | Ja, aber zu viele semantische Rollen | **74** |
| **2 · Flug eintragen** | Teilweise | Eher KI-/SwiftUI-Standard | Ja, ausgezeichnet für Auswahl und Hauptaktion | **60** |
| **3 · Detail** | Teilweise | Mischform, überwiegend Standard | Ja, aber der grüne Zeittrenner ist fragwürdig | **67** |
| **4 · Fluggastrechte** | Nein | Eher KI-generierte Finanzübersicht | Ja für die Aktion, neutraler Geldbetrag richtig | **55** |
| **5 · Logbuch** | Ja, mit Einschränkungen | Eher Studio | Ja, hier am überzeugendsten eingesetzt | **76** |
| **6 · Ich** | Teilweise | Klarer SwiftUI-Standard | Ja, der Abo-Block dominiert allerdings | **64** |
| **Gesamt** | **Teilweise** | **Eigenständiger Ansatz auf generischem Grundgerüst** | **Behalten** | **66** |

Der Gesamtwert ist das ungewichtete arithmetische Mittel.

**Zum Bezug Cal AI:** Gemeint ist für mich nicht, dass Avinota ähnlich aussehen soll. Gemeint ist die Selbstverständlichkeit einer sehr guten mobilen Oberfläche: eindeutige Hierarchie, wenige konkurrierende Informationen, souveräne Typografie, bewusst komponierte Freiräume und pro Bildschirm eine klar erkennbare Hauptaufgabe.

Bei Avinota sind die Einzelteile überwiegend sauber. Die Komposition ist noch nicht durchgehend souverän.

## 1.2 Farbentscheidung: Rollfeld-Grün #2F7A14

### Technische und gestalterische Prüfung

| Kriterium | Bewertung |
|---|---|
| Kontrast zu Weiß | **5,36 : 1** [Sicher, berechnet] |
| Weißer Text auf Grün | **5,36 : 1** [Sicher, berechnet] |
| Kontrast auf dem sehr hellen App-Hintergrund | Rund 5 : 1 [Schätzung anhand der Nachbildung] |
| WCAG-AA-Kontrast für normalen Text | Erfüllt auf Weiß [Gedächtnis: Schwelle 4,5 : 1] |
| Farbton | Rund 104° [Sicher, berechnet] |
| Abstand zu Pulsbuch und Pakuno | Sehr gut [Urteil] |
| Abstand zu ManuLinea und Fonotinta | Sehr gut [Urteil] |
| Passung zum Flugthema | Gut, erinnert an Freigabe, Betriebsbereitschaft und Orientierung |
| Premiumwirkung | Ordentlich, aber etwas funktional und naturfarben |
| Eigenständigkeit innerhalb des Portfolios | Sehr gut |

**Meine Empfehlung: #2F7A14 verbindlich festschreiben.**

Eine Alternative wie **#246B20** wäre etwas dunkler, ruhiger und weniger gelblich. Sie würde aber das gegenwärtige Hauptproblem nicht lösen. Der Unterschied rechtfertigt aus meiner Sicht keine weitere Gestaltungsrunde.

Orange-Gelb wäre für Verspätungen semantisch naheliegend, als alleinige Bedienfarbe aber schwieriger. Fuchsia löst das Portfolio-Problem nicht überzeugend.

### Das eigentliche Problem: Grün hat zu viele Bedeutungen

Auf Bild 1 steht dasselbe Grün für:

- die aktive Navigation,
- einen Bestandteil der Uhrzeit,
- die Bewertung des Umstiegs,
- einen Abschnitt der Zeitachse,
- den Flugstatus „Planmäßig“.

Das ist formal konsistent, semantisch aber unscharf.

Ich würde folgende verbindliche Rollen festlegen:

| Element | Darstellung |
|---|---|
| Hauptaktion | Grün gefüllt, weiße Schrift |
| Aktive Navigation und Auswahl | Grün |
| Bearbeitbare Bedienaktionen | Grün |
| Positive Bewertung, z. B. guter Umstieg | Grüner Punkt oder grünes Symbol, Text vorzugsweise dunkel |
| Verspätung | Dunkle, deutlich gewichtete Schrift mit explizitem Wort |
| Geldbeträge | Dunkle Schrift, keine Erfolgsfarbe |
| Flugzeiten | Dunkle Schrift, gewöhnlicher Doppelpunkt |
| Diagramm/Fortschritt | Grün, wenn es tatsächlich eine hervorgehobene Größe bezeichnet |

**Die Rückkehr zur neutralen Darstellung von Verspätung und Geld halte ich grundsätzlich für richtig.** Neutral darf allerdings nicht bedeuten, dass eine wichtige Verspätung typografisch verschwindet. Genau das passiert auf Bild 3.

Und: Das grüne Gleichheitszeichen in der Uhrzeit würde ich entfernen. Es wirkt wie ein Versuch, Wiedererkennbarkeit zu erzwingen. Wiedererkennbarkeit sollte aus dem gesamten Informationssystem entstehen.

## 1.3 Je Bildschirm die wichtigste konkrete Verbesserung

### 1 · Flüge/Start – 74/100

**Was funktioniert**

- Die Bordkarte mit VIE und FRA ist sofort als flugbezogenes Element erkennbar.
- Die ausgesparte Kante und Perforation sind zurückhaltend genug.
- Die Kombination aus nächstem Abflug und Umstieg besitzt echtes Produktpotenzial.
- Der Verzicht auf eine Sammlung schwebender Karten ist richtig.
- Die Flugliste erinnert an eine Abflugtafel, ohne diese aufdringlich nachzubauen.

**Was noch nicht funktioniert**

Der Bildschirm hat gleichzeitig vier visuelle Hauptbereiche: Uhrzeit, Bordkarte, Umstieg und Abflugtafel. Insbesondere die Uhrzeit ist groß, aber Gate und zugehörige Fluginformationen wirken eher angehängt.

Die grüne Darstellung `06=50` ist schlechter lesbar als `06:50` und wirkt mehr wie eine typografische Spielerei als wie ein hochwertiges Leitsystem.

Die Umstiegsinformation ist nützlich, aber mit mehreren kleinen Beschriftungen übererklärt.

**Wichtigste Verbesserung: Abflugzeit, Gate und Bordkarte zu einem einzigen Abflugmodul komponieren.**

Beispiel für die Hierarchie:

```text
Nächster Abflug                         Beispiel

Morgen · Wien                         Gate
06:50                                 F27

VIE                OS 111             FRA
06:50              1 h 25 min         08:15
──────────────────────────────────────────
Terminal 3                         Sitz 14A
```

Darunter die eigenständige Taktlinie für den Umstieg. Nicht noch eine weitere visuelle Karte ergänzen.

Die entscheidende Frage des Nutzers am Flughafen lautet: **Wann muss ich wohin?** Diese beiden Informationen müssen als Paar erfassbar sein.

**Zusätzlicher sachlicher Punkt [Sicher]:** Ohne Flugdatenquelle darf „Planmäßig“ bei echten, manuell eingetragenen Flügen nicht als aktuell überprüfter Betriebsstatus erscheinen. „Geplant“ wäre etwas anderes. Die Kennzeichnung des Beispiels oben ist gut, ersetzt diese Unterscheidung für echte Flüge aber nicht.

---

### 2 · Suche/Flug eintragen – 60/100

**Was funktioniert**

- Das neue Datumselement ist wesentlich besser als eine schwerfällige vollständige Kalenderansicht.
- Die ausgewählte Tageskarte ist eindeutig.
- „Bordkarte scannen“ ist sichtbar und plausibel platziert.
- Die Hauptaktion ist hervorragend erkennbar.

**Was nicht funktioniert**

Der Bildschirm ist eine Aneinanderreihung unterschiedlicher Eingabemethoden:

1. Flugnummer,
2. Bordkarte scannen,
3. Datum,
4. Suchergebnis,
5. Hinzufügen,
6. Oder,
7. Von Hand eintragen,
8. Einschränkung der Suchfunktion.

Das ist kein konzentrierter Eingabefluss.

Der stärkste Einwand ist produktseitig: **Die prominenteste Funktion ist eine Suche, die laut Bildschirm noch gar keine echten Flugtreffer liefert.** Der Nutzer lernt das erst unterhalb der Hauptaktion.

Das ist ungeachtet der Beispielkennzeichnung die falsche Priorisierung.

**Wichtigste Verbesserung: Die tatsächlich funktionierenden Erfassungswege zur Hauptaufgabe machen.**

Solange keine echte Datenquelle existiert:

```text
Flug eintragen

[  Bordkarte scannen                    ]

Flug manuell erfassen
Flugnummer
Abflugdatum
Von                              Nach
Abflug                           Ankunft

[  Flug speichern                       ]

Beispielflüge ausprobieren
```

Sobald eine verlässliche Suche angebunden ist, darf die Flugnummer wieder an die erste Stelle.

Zusätzlich muss die Datumswahl erkennbar Zugang zu einem beliebigen zukünftigen Datum bieten. Auf der Nachbildung sind nur vier Tage sichtbar. Ob horizontales Scrollen oder eine Kalenderöffnung möglich ist, kann ich nicht beurteilen.

**Die aktuelle Fassung sieht vor allem deshalb unfertig aus, weil eine Demonstration wie das eigentliche Produkt behandelt wird.**

---

### 3 · Detail – 67/100

**Was funktioniert**

- FRA nach JFK ist sofort verständlich.
- Abflug und Ankunft stehen in einer nachvollziehbaren Reihenfolge.
- Terminal, Gate und Sitz sind kompakt zusammengefasst.
- Die zusätzliche Herkunft des Flugzeugs könnte mit echten Daten ein wertvolles Differenzierungsmerkmal sein.

**Was nicht funktioniert**

Die wichtigste veränderte Information ist `+15 min`. Sie besitzt fast dieselbe visuelle Gewichtung wie eine gewöhnliche Nebenbemerkung.

Die Uhrzeit selbst ist groß, aber das Verhältnis aus planmäßiger und abweichender Uhrzeit erschließt sich erst beim Lesen der kleinen Zeile.

Auch hier wirkt `13=10` nicht überzeugend.

**Wichtigste Verbesserung: Die Zeitabweichung zur zweiten Hierarchieebene machen.**

```text
Abflug
10:05                 Wie geplant

Ankunft
13:10                 15 Min. später
                      Geplant 12:55
```

- Abweichung in dunkler, halbfetter Schrift.
- Planzeit kleiner und sekundär.
- Keine weitere Farbe notwendig.
- Die Information muss zwischen tatsächlich, geschätzt und manuell eingetragen unterscheiden.

**[Sicher]** Die dargestellte Flugzeit von 8 h 50 min entspricht bei den gezeigten Dezemberzeiten der planmäßigen Verbindung 10:05–12:55 einschließlich Zeitverschiebung. Bei Abflug 10:05 und Ankunft 13:10 wären es dagegen 9 h 05 min. Entweder „Geplante Flugzeit“ beschriften oder den Wert passend zur angezeigten Ankunft berechnen.

„Ihr Flugzeug kommt aus München“ und „am Boden“ wirken außerdem wie Live-Informationen. Sie gehören ohne entsprechende Quelle ausschließlich in einen eindeutig erkennbaren Beispieldatensatz.

---

### 4 · Fluggastrechte – 55/100

**Das ist der schwächste und zugleich geschäftlich sensibelste Bildschirm.**

**Was funktioniert**

- Der Geldbetrag ist neutral und nicht grün. Richtig.
- Die Liste enthält konkrete Flüge statt abstrakter Leistungsversprechen.
- Der kostenlose Prüfer wird erkennbar kommuniziert.
- Der Haftungshinweis ist vorhanden.

**Was nicht funktioniert**

`500,00 € offen aus 2 Flügen` wirkt wie eine bereits festgestellte Forderung. Der große Knopf `Jetzt fordern` verstärkt diesen Eindruck.

Die Einschränkung, dass es sich um eine Schätzung handelt, steht erst unterhalb der Liste in kleiner Schrift. Ein Nutzer darf den hervorgehobenen Betrag nicht erst nach Studium des Kleingedruckten richtig verstehen können.

Außerdem sieht dieser Bildschirm stärker nach einem generischen Forderungs- oder Cashback-Dashboard aus als nach einem Bestandteil von Avinota.

**Wichtigste Verbesserung: Aus einer vermeintlichen Forderungsübersicht eine nachvollziehbare Anspruchsprüfung machen.**

```text
Ihre Fluggastrechte

Mögliche Entschädigung

500 €
aus 2 Flügen · vorläufige Einschätzung

[  2 Ansprüche prüfen                   ]

Mögliche Ansprüche

Palma → Wien                       250 €
3 h 41 min später                   Prüfen >

Zürich → Wien                      250 €
Annulliert                          Prüfen >

Weitere geprüfte Flüge
...
```

Nach Prüfung des individuellen Falls:

- `Schreiben erstellen`
- `Schreiben teilen`

Nur wenn die App tatsächlich eine Forderung an die Fluggesellschaft übermittelt, wäre `Jetzt fordern` eine passende unmittelbare Handlungsbeschreibung.

**Konkrete Textänderungen:**

| Alt | Neu |
|---|---|
| 500,00 € | 500 € |
| offen aus 2 Flügen | mögliche Entschädigung aus 2 Flügen |
| Jetzt fordern | Ansprüche prüfen |
| nicht gefordert | Noch nicht geprüft / Schreiben noch nicht erstellt – abhängig vom tatsächlichen Zustand |
| kein Anspruch | Voraussichtlich kein Anspruch |
| Ankunft 3 Stunden später | Mindestens 3 Stunden später am Endziel |

**[Gedächtnis]** Eine Annullierung führt nicht automatisch zu einer Ausgleichszahlung. Auch bei erheblicher Verspätung und Nichtbeförderung müssen weitere Voraussetzungen geprüft werden. Ein pauschaler Verweis auf außergewöhnliche Umstände deckt nicht sämtliche Ausschluss- und Sonderfälle ab.

**[Sicher]** Auf Bild 4 fehlt außerdem die sichtbare Beispielkennzeichnung, obwohl hier offensichtlich Daten der Beispielszenarien verwendet werden. Gerade bei angezeigten Geldbeträgen ist das problematischer als auf dem Startbildschirm.

Ich widerspreche ausdrücklich der früheren Änderung auf „Jetzt fordern“. Sie ist als Conversion-Optimierung verführerisch, aber sachlich zu aggressiv.

---

### 5 · Logbuch – 76/100

**Der beste Bildschirm der sechs.**

**Was funktioniert**

- Der Wegfall des Zahlenkastens war richtig.
- Die Kilometerzahl hat Raum und dominiert eindeutig.
- Die Jahresauswahl ist unaufdringlich.
- Die Erdumrundung liefert einen emotionalen Bezug zu ansonsten trockenen Statistiken.
- Die Tabelle passt zum restlichen Informationssystem.
- Plus wird nicht mit einem aufdringlichen Werbekasten beworben.

**Was nicht funktioniert**

Der interessanteste Teil des Bildschirms ist zugleich der gestalterisch schwächste: die Erdumrundung.

Der kleine grüne Fortschrittsabschnitt mit zwei schwarzen Strichen sieht eher wie ein technisches Steuerelement oder ein Darstellungsfehler aus als wie ein Reisefortschritt.

Die zwei schwarzen Markierungen erzeugen keinen erkennbaren Mehrwert.

**Wichtigste Verbesserung: Die Erdumrundung zum eigenständigen visuellen Markenelement ausarbeiten.**

```text
Einmal um die Erde                    9,4 %

━━━━●─────────────────────────────────────

3.763 km zurückgelegt
Noch 36.312 km
```

Ein einzelner kleiner Flugzeugmarker oder ein klarer Punkt am Fortschrittsende genügt. Keine zusätzliche Karte, keine Weltkarte, keine dekorativen Verläufe.

**[Sicher]** 3.763 km von 40.075 km entsprechen rund 9,4 %. Die angezeigte Reststrecke ist rechnerisch konsistent.

Zusätzlich würde ich `Als Tabelle teilen (CSV) · Plus` in eine normale Funktionszeile überführen:

```text
Logbuch exportieren             CSV · Plus >
```

Das wirkt weniger nach einem unterhalb der eigentlichen Oberfläche platzierten Verkaufslink.

---

### 6 · Ich – 64/100

**Was funktioniert**

- Verständliche iOS-Einstellungen.
- Klar erkennbare Schalter.
- Keine unnötige Personalisierung, kein erfundenes Profilbild.
- Der lokale Speicherhinweis ist grundsätzlich sinnvoll.

**Was nicht funktioniert**

Der Bildschirm wirkt wie eine andere App. Die vorherigen fünf Bildschirme arbeiten mit Linien, offenen Flächen und einer besonderen Typografie. Hier erscheint plötzlich die klassische gruppierte Einstellungsansicht.

Das ist nicht automatisch falsch. Bei Einstellungen ist Vertrautheit häufig wichtiger als Originalität. Aber der Kopfbereich mit zwei nahezu bedeutungslosen Zählwerten verschenkt Fläche.

`Ich` ist bei einer App ohne Konto und ohne Profil zudem nicht die präziseste Bezeichnung.

**Wichtigste Verbesserung: Den oberen Bereich in eine nützliche Übersicht über den tatsächlichen Nutzungsumfang verwandeln.**

Für einen Nutzer des kostenlosen Angebots beispielsweise:

```text
Einstellungen

Ihre Flüge

3 von 3
kommenden Flügen gespeichert

Insgesamt 6 Flüge
```

Für Plus-Nutzer entsprechend ohne künstliche Begrenzung.

Weitere Änderungen:

- `Ich` → `Mehr` oder `Einstellungen`.
- `Davon kommend` → `Bevorstehende Flüge`.
- `Beispielflüge neu laden` in einen eigenen Bereich „Beispieldaten“ verschieben.
- Löschen der Beispieldaten mindestens ebenso zugänglich machen wie erneutes Laden.

Den gemeinsamen Abo-Block behandle ich ausdrücklich als nicht veränderbare Rahmenbedingung.

**Allerdings:** Der Block spricht von „Premium“ und „Auswertungen“, das Store-Paket von „Avinota Plus“ mit unbegrenzten Flügen, Erinnerungen und Export. Das ist eine sichtbare Produktinkonsistenz. Wenn der Kern unveränderbar ist, muss zumindest geklärt werden, ob dessen Aussagen tatsächlich zu Avinota passen.

## 1.4 Gesamtentscheidung und Reihenfolge der Nacharbeit

| Priorität | Änderung | Erwarteter Nutzen [Urteil] |
|---|---|---|
| **P0** | Beispielsuche nicht als tatsächliche Flugsuche präsentieren | Vertrauen und Produktverständnis |
| **P0** | Mögliche Entschädigung und tatsächliche Forderung sauber trennen | Vertrauen, sachliche Richtigkeit |
| **P0** | Beispiel-, Plan-, Schätz- und tatsächliche Daten einheitlich kennzeichnen | Vermeidung irreführender Statusangaben |
| **P1** | Uhrzeiten mit normalen Doppelpunkten und konsistenter Zifferntypografie | Lesbarkeit und hochwertige Wirkung |
| **P1** | Zeit, Gate und Bordkarte auf dem Startbildschirm zusammenführen | Schnelleres Erfassen |
| **P1** | Abweichungen auf Detailseiten stärker gewichten | Praktischer Nutzen |
| **P2** | Erdumrundung visuell ausarbeiten | Eigenständigkeit und emotionale Bindung |
| **P2** | Einstellungsübersicht verbessern | Konsistenz und verständlicher Plus-Nutzen |

**Mein strenges Fazit:** Kein Neustart des Designs. Keine neue Akzentfarbe. Keine weiteren dekorativen Experimente mit Ziffern. Avinota braucht jetzt eine Runde Informationsdesign und funktionale Ehrlichkeit.

Die Differenz zwischen einer soliden Eigenentwicklung und einer Spitzen-App liegt hier nicht mehr in der Farbwahl.

---

# Teil 2: Gegenlesen Store-Texte

## 2.1 Längenprüfung der sechs Sprachfassungen

**[Sicher]** Ich komme beim Nachzählen der angegebenen Zeichenfolgen einschließlich Leerzeichen und Satzzeichen auf dieselben Längen wie im Dokument. Die nachstehende Prüfung bezieht sich auf Zeichen, nicht auf die Markdown-Auszeichnung.

| Sprache | Name ≤ 30 | Untertitel ≤ 30 | Werbetext ≤ 170 | Stichwörter ≤ 100 | Stichwörter UTF-8-Bytes | Ergebnis |
|---|---:|---:|---:|---:|---:|---|
| Français | 24 | 25 | 146 | 81 | 81 | OK |
| Español | 26 | 30 | 137 | 79 | 81 | OK |
| Italiano | 23 | 27 | 136 | 82 | 82 | OK |
| Português | 24 | 28 | 135 | 77 | 82 | OK |
| Nederlands | 27 | 25 | 140 | 80 | 80 | OK |
| Polski | 21 | 30 | 124 | 82 | 87 | OK |

**Keine Längenüberschreitung im vorliegenden Entwurf.**

**[Gedächtnis]** Apple nennt in Teilen der Dokumentation für das Stichwortfeld eine Grenze von 100 Bytes, in anderen Darstellungen 100 Zeichen. Ich würde deshalb technisch immer zusätzlich die UTF-8-Bytelänge prüfen. Das betrifft insbesondere Polnisch und Portugiesisch. Alle sechs vorliegenden Fassungen bestehen auch die strengere Prüfung.

Für den Build-Prozess:

```python
assert len(name) <= 30
assert len(subtitle) <= 30
assert len(promotional_text) <= 170
assert len(keywords.encode("utf-8")) <= 100
```

## 2.2 Sprachübergreifende Befunde

Vor den einzelnen Sprachlisten stehen fünf Korrekturen, die für sämtliche sechs Fassungen gelten.

### A. EU-261 ist fast überall unpräzise bezeichnet

**[Gedächtnis, hohe Sicherheit]** Die einschlägige Rechtsgrundlage ist die Verordnung **(EG) Nr. 261/2004**, nicht einfach die „EU-Verordnung 261“. Bei einer umgangssprachlichen Produktbezeichnung ist „EU261“ verständlich. Im erklärenden Rechtstext sollten die offiziellen Sprachfassungen verwendet werden.

| Sprache | Korrekte Bezeichnung | Fachbegriff für Ausgleichszahlung |
|---|---|---|
| Français | règlement (CE) nº 261/2004 | indemnisation |
| Español | Reglamento (CE) n.º 261/2004 | compensación |
| Italiano | regolamento (CE) n. 261/2004 | compensazione pecuniaria |
| Português | Regulamento (CE) n.º 261/2004 | indemnização |
| Nederlands | Verordening (EG) nr. 261/2004 | compensatie |
| Polski | rozporządzenie (WE) nr 261/2004 | odszkodowanie |

Besonders wichtig: **Italienisch „rimborso“ bedeutet Erstattung und ist nicht dasselbe wie die hier beworbene Ausgleichszahlung.**

### B. Drei Stunden sind eine Mindestschwelle am Endziel

Die Formulierung muss sinngemäß immer heißen:

> Mindestens drei Stunden Verspätung bei der Ankunft am Endziel.

Nicht einfach „drei Stunden verspätet“, nicht Abflugverspätung und bei einer Anschlussverbindung nicht notwendigerweise die Verspätung des ersten Teilfluges.

**[Gedächtnis]** Die Ausgleichszahlung bei großer Ankunftsverspätung beruht auch auf der Rechtsprechung des EuGH. Die drei Geldstufen sind keine automatische Auszahlungsgarantie. Unter bestimmten Voraussetzungen kommen unter anderem Kürzungen, Ausschlüsse und abweichende Anspruchsvoraussetzungen in Betracht.

### C. Die Werbetexte widersprechen der eigenen Vorsichtsregel

Alle sechs versprechen mehr oder weniger unmittelbar einen Betrag nach EU-Recht. Keine der sechs Fassungen macht im Werbetext hinreichend deutlich, dass es um eine Einschätzung geht.

Dass weiter unten „keine Rechtsberatung“ steht, heilt dieses Problem kommunikativ nicht.

Ich ersetze deshalb die Werbetexte vollständig.

### D. Die Erfassungsbeschreibung verspricht eine Funktion, die der Bildschirm nicht zeigt

`Flugnummer und Tag, fertig.`

Das ist für echte Flüge gegenwärtig nicht belegt. Die auf Bild 2 sichtbare Suche liefert Beispiele. Gleichzeitig wird die neue Funktion zum Scannen einer Bordkarte in keiner der sechs Beschreibungen genannt.

Die neuen Fassungen nennen deshalb die manuelle Erfassung sowie den Scan. **Den Scantext nur übernehmen, wenn der Scan echte Bordkarten tatsächlich verarbeitet und nicht lediglich eine vorbereitete Oberfläche existiert.**

### E. Übersetzte Überschriften wirken maschinell

`HONNÊTE`, `HONESTO`, `ONESTO`, `EERLIJK`, `UCZCIWIE` sind wörtliche Übertragungen der deutschen Überschrift „EHRLICH“.

Das ist in diesen App-Beschreibungen überwiegend unnatürlich und teilweise unfreiwillig komisch. Wer seine eigene Ehrlichkeit als Überschrift behauptet, schafft nicht automatisch Vertrauen.

Besser: eine konkrete Überschrift zu Datenschutz und Kontofreiheit.

---

## 2.3 Français

**Sprachurteil:** Gut verständlich, aber sichtbar aus dem Deutschen übertragen. Mehrere Formulierungen klingen nicht nach einer ursprünglich französisch geschriebenen App-Beschreibung.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota : vols et droits | Unverändert | 24 |
| Untertitel | Vols, escales, indemnités | **Correspondances et indemnités** | 29 |
| Stichwort | droits | **annulation** | Gesamt: 85 |

`Escale` und `correspondance` sind nicht vollständig austauschbar. Hier geht es um den Anschluss beziehungsweise das Umsteigen. Außerdem steht `vols` bereits im Namen.

**Werbetext alt → neu (147 Zeichen):**

> Vol retardé ou annulé ? Vérifiez si vous pouvez demander une indemnisation et préparez votre courrier à la compagnie. Saisie manuelle des horaires.

**Stichwörter neu:**

```text
vol,retard,indemnisation,annulation,passager,eu261,carnet,correspondance,porte,voyage
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| Avinota range vos vols | Avinota vous aide à organiser vos vols |
| et vous dit ce qui vous revient en cas de retard | et à vérifier si vous pouvez prétendre à une indemnisation en cas de retard |
| comme sur le tableau de l'aéroport | comme sur le panneau des départs à l’aéroport |
| porte, siège et terminal | porte d’embarquement, siège et terminal |
| En correspondance, une frise horaire montre la marge qui reste. | En cas de correspondance, une ligne du temps indique la marge dont vous disposez. |
| Numéro de vol et jour, c'est tout. Ou à la main avec départ, arrivée et heure. | Scannez votre carte d’embarquement ou saisissez les aéroports de départ et d’arrivée, la date et les horaires. |
| VÉRIFICATEUR DES DROITS DES PASSAGERS (TOUJOURS GRATUIT) | VOS DROITS DE PASSAGER (VÉRIFICATION GRATUITE) |
| avec explication, délai et une lettre prête pour la compagnie | avec des explications, le délai applicable et un modèle de lettre à envoyer à la compagnie aérienne |
| Sans portail, sans commission sur votre argent. | Sans intermédiaire ni commission sur votre indemnisation. |
| Pas un conseil juridique. | Cette estimation ne constitue pas un conseil juridique. |
| heures en l'air | heures de vol |
| Partage en tableau avec Plus. | Avec Plus, partagez votre carnet de vol sous forme de tableau. |
| HONNÊTE | CONFIDENTIALITÉ |
| Remarque sur la première version | Dans cette première version |
| vérificateur des droits et carnet | vérification de vos droits et carnet de vol |
| annuel ou mensuel | abonnement annuel ou mensuel |
| Résiliable à tout moment dans les réglages de l'iPhone. | Vous pouvez résilier votre abonnement à tout moment dans les réglages de votre iPhone. |
| Nouveautés 1.0 : première version. | Première version. |

### Vollständiger korrigierter EU-261-Absatz

> **VOS DROITS DE PASSAGER (VÉRIFICATION GRATUITE)**
>
> Au moins 3 heures de retard à l’arrivée à destination finale, vol annulé ou refus d’embarquement ? Avinota vous aide à déterminer si vous pouvez prétendre à une indemnisation de 250, 400 ou 600 € par personne au titre du règlement (CE) nº 261/2004. Vous obtenez des explications, le délai applicable et un modèle de lettre à envoyer à la compagnie aérienne. Sans intermédiaire ni commission sur votre indemnisation. Cette estimation ne constitue pas un conseil juridique.

**Wichtigster Fehler:** „Avinota range vos vols“ klingt eher nach dem Aufräumen oder Einsortieren von Gegenständen. Die Funktionsbeschreibung braucht idiomatisches Französisch, keine direkte Übertragung von „ordnet Ihre Flüge“.

---

## 2.4 Español

**Sprachurteil:** Insgesamt eine der besseren Fassungen. Das formelle `usted` wird weitgehend konsistent verwendet. Die wichtigsten Probleme sind rechtliche Präzision und einige wörtlich übersetzte Produktbegriffe.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota: vuelos y derechos | Unverändert | 26 |
| Untertitel | Vuelos, conexión, compensación | **Conexiones y compensación** | 25 |
| Stichwort | derechos | **cancelación** | Gesamt: 82 |

**Werbetext alt → neu (148 Zeichen):**

> ¿Vuelo retrasado o cancelado? Compruebe si puede solicitar una compensación y prepare su reclamación a la aerolínea. Introduzca los horarios a mano.

**Stichwörter neu:**

```text
vuelo,retraso,compensación,cancelación,pasajero,eu261,diario,conexión,puerta,viaje
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| Avinota ordena sus vuelos | Avinota le ayuda a organizar sus vuelos |
| y le dice qué le corresponde si hay retraso | y a comprobar si tiene derecho a una compensación en caso de retraso |
| como en el panel del aeropuerto | como en el panel de salidas del aeropuerto |
| puerta, asiento y terminal | puerta de embarque, asiento y terminal |
| En las conexiones, una franja horaria muestra el margen que queda. | Si tiene un vuelo de conexión, una línea de tiempo muestra de cuánto margen dispone. |
| Número de vuelo y día, listo. O a mano con origen, destino y hora. | Escanee su tarjeta de embarque o introduzca manualmente el origen, el destino, la fecha y los horarios. |
| COMPROBADOR DE DERECHOS DEL PASAJERO | DERECHOS DE LOS PASAJEROS |
| con motivo, plazo y un escrito listo para la aerolínea | con una explicación, el plazo aplicable y un modelo de reclamación para enviar a la aerolínea |
| Sin portal y sin comisión sobre su dinero. | Sin intermediarios ni comisiones sobre su compensación. |
| No es asesoramiento legal. | Esta estimación no constituye asesoramiento jurídico. |
| horas en el aire | horas de vuelo |
| Compártalo como tabla con Plus. | Con Plus, puede compartir su diario de vuelos en formato de tabla. |
| HONESTO | PRIVACIDAD |
| 3 próximos vuelos | Hasta 3 vuelos próximos |
| comprobador de derechos y diario | consulta de sus derechos y diario de vuelos |
| recordatorios antes de salir | recordatorios antes de la salida del vuelo |
| Cancelable en cualquier momento en los Ajustes del iPhone. | Puede cancelar la suscripción en cualquier momento desde Ajustes en el iPhone. |
| Novedades de la 1.0: primera versión. | Primera versión. |

### Vollständiger korrigierter EU-261-Absatz

> **DERECHOS DE LOS PASAJEROS (CONSULTA SIEMPRE GRATUITA)**
>
> ¿Llegó a su destino final con 3 horas o más de retraso, le cancelaron el vuelo o le denegaron el embarque? Avinota comprueba si podría tener derecho a una compensación de 250, 400 o 600 € por persona con arreglo al Reglamento (CE) n.º 261/2004. Obtendrá una explicación, el plazo aplicable y un modelo de reclamación para enviar a la aerolínea. Sin intermediarios ni comisiones sobre su compensación. Esta estimación no constituye asesoramiento jurídico.

**Wichtigster sprachlicher Fehler:** `una franja horaria` ist typischerweise ein Zeitfenster, nicht die grafische Zeitachse, die hier beschrieben werden soll.

---

## 2.5 Italiano

**Sprachurteil:** Die fachlich problematischste Fassung. Die Begriffe zu Erstattung, Schadensersatz und Ausgleichszahlung werden vermischt. Dazu kommt eine falsche Beschreibung der kostenlosen Fluganzahl.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota: voli e diritti | Unverändert | 23 |
| Untertitel | Voli, coincidenze, rimborso | **Coincidenze e indennizzi** | 24 |
| Stichwort | risarcimento | **compensazione** | Gesamt: 83 |

`Indennizzo` ist als verbrauchernahe Kurzbezeichnung verständlich. Im eigentlichen Rechtsabschnitt sollte dagegen der präzise Begriff `compensazione pecuniaria` stehen.

**Werbetext alt → neu (144 Zeichen):**

> Volo in ritardo o cancellato? Avinota stima l’eventuale indennizzo e prepara la lettera per la compagnia aerea. Gli orari si inseriscono a mano.

**Stichwörter neu:**

```text
volo,ritardo,compensazione,diritti,passeggero,eu261,diario,coincidenza,gate,viaggio
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| Avinota mette in ordine i suoi voli | Avinota la aiuta a organizzare i suoi voli |
| le dice che cosa le spetta | le permette di verificare se ha diritto a un indennizzo |
| Con una coincidenza, una striscia temporale mostra quanto margine resta. | In caso di coincidenza, una linea temporale mostra il tempo a disposizione per il cambio. |
| AGGIUNGERE UN VOLO | AGGIUNGA UN VOLO |
| Numero del volo e giorno, fatto. Oppure a mano con partenza, arrivo e orario. | Scansioni la carta d’imbarco oppure inserisca manualmente gli aeroporti di partenza e di arrivo, la data e gli orari. |
| Arrivato con 3 ore di ritardo | Ritardo di almeno 3 ore all’arrivo alla destinazione finale |
| imbarco negato | negato imbarco |
| regolamento UE 261 | regolamento (CE) n. 261/2004 |
| se probabilmente spettano | se potrebbe avere diritto a una compensazione pecuniaria di |
| una lettera pronta per la compagnia | un modello di lettera da inviare alla compagnia aerea |
| Senza portali e senza percentuali sui suoi soldi. | Senza intermediari né commissioni sull’indennizzo. |
| Non è consulenza legale. | Questa stima non costituisce una consulenza legale. |
| Con Plus si condivide come tabella. | Con Plus può condividere il diario di volo in formato tabellare. |
| ONESTO | PRIVACY |
| gli orari non vengono ancora aggiornati automaticamente | gli orari dei voli non vengono ancora acquisiti automaticamente |
| **3 voli in arrivo** | **fino a 3 voli in programma** |
| Disdetta in qualsiasi momento dalle Impostazioni dell'iPhone. | Può annullare l’abbonamento in qualsiasi momento dalle Impostazioni dell’iPhone. |
| Novità della 1.0: prima versione. | Prima versione. |

### Vollständiger korrigierter EU-261-Absatz

> **VERIFICA DEI DIRITTI DEI PASSEGGERI (SEMPRE GRATUITA)**
>
> Ritardo di almeno 3 ore all’arrivo alla destinazione finale, cancellazione del volo o negato imbarco? Avinota verifica se potrebbe avere diritto a una compensazione pecuniaria di 250, 400 o 600 € a persona ai sensi del regolamento (CE) n. 261/2004. Riceverà una spiegazione, l’indicazione del termine applicabile e un modello di lettera da inviare alla compagnia aerea. Senza intermediari né commissioni sull’indennizzo. Questa stima non costituisce una consulenza legale.

**Drei zwingende Korrekturen:**

1. `Rimborso` ist eine Erstattung, etwa des Flugpreises. Das ist nicht die beworbene Ausgleichszahlung.
2. `Risarcimento` bezeichnet eher Schadensersatz. Der Rechtsbegriff der beworbenen pauschalen Ausgleichszahlung ist präziser.
3. `Voli in arrivo` bedeutet ankommende Flüge, nicht die drei bevorstehenden gespeicherten Flüge.

Die italienische Fassung würde ich im gegenwärtigen Zustand nicht freigeben.

---

## 2.6 Português

**Sprachurteil:** Erkennbar europäisches Portugiesisch. Das ist grundsätzlich konsistent und sollte beibehalten werden. Nicht unbemerkt brasilianische Begriffe beimischen.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota: voos e direitos | Unverändert | 24 |
| Untertitel | Voos, ligações, indemnização | **Ligações e indemnizações** | 24 |
| Stichwort | direitos | **cancelamento** | Gesamt: 81 |

`Indemnização`, `quilómetros`, `Definições` und `polaco` passen zu Portugal. Diese Wörter nicht aufgrund brasilianischer Sprachgewohnheiten ändern.

**Werbetext alt → neu (139 Zeichen):**

> Voo atrasado ou cancelado? Veja se pode pedir uma indemnização e prepare a carta para a companhia aérea. Introduza os horários manualmente.

**Stichwörter neu:**

```text
voo,atraso,indemnização,cancelamento,passageiro,eu261,diário,ligação,porta,viagem
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| O Avinota organiza os seus voos | O Avinota ajuda-o a organizar os seus voos |
| diz-lhe o que lhe cabe em caso de atraso | permite-lhe verificar se tem direito a uma indemnização em caso de atraso |
| como no painel do aeroporto | como no painel de partidas do aeroporto |
| porta, lugar e terminal | porta de embarque, lugar e terminal |
| Em ligações, uma faixa horária mostra a margem que resta. | Se tiver um voo de ligação, uma linha temporal mostra quanto tempo tem para mudar de avião. |
| Número do voo e dia, pronto. Ou à mão com origem, destino e hora. | Digitalize o seu cartão de embarque ou introduza manualmente a origem, o destino, a data e os horários. |
| VERIFICADOR DE DIREITOS DOS PASSAGEIROS | DIREITOS DOS PASSAGEIROS |
| Regulamento UE 261 | Regulamento (CE) n.º 261/2004 |
| com fundamentação, prazo e uma carta pronta para a companhia | com uma explicação, o prazo aplicável e uma minuta de carta para enviar à companhia aérea |
| Sem portal e sem comissão sobre o seu dinheiro. | Sem intermediários nem comissões sobre a indemnização. |
| Não é aconselhamento jurídico. | Esta estimativa não constitui aconselhamento jurídico. |
| horas no ar | horas de voo |
| Partilhe como tabela com o Plus. | Com o Plus, pode partilhar o diário de voo em formato de tabela. |
| HONESTO | PRIVACIDADE |
| 3 próximos voos | até 3 voos futuros |
| verificador de direitos e diário | verificação dos seus direitos e diário de voo |
| 7 dias de teste grátis | 7 dias de avaliação gratuita |
| Sem assinatura semanal. | Sem subscrição semanal. |
| Cancele quando quiser nas Definições do iPhone. | Pode cancelar a subscrição a qualquer momento nas Definições do iPhone. |
| Novidades da 1.0: primeira versão. | Primeira versão. |

### Vollständiger korrigierter EU-261-Absatz

> **DIREITOS DOS PASSAGEIROS (VERIFICAÇÃO SEMPRE GRATUITA)**
>
> Chegou ao destino final com um atraso de pelo menos 3 horas, o seu voo foi cancelado ou foi-lhe recusado o embarque? O Avinota ajuda-o a verificar se poderá ter direito a uma indemnização de 250, 400 ou 600 € por pessoa ao abrigo do Regulamento (CE) n.º 261/2004. Recebe uma explicação, o prazo aplicável e uma minuta de carta para enviar à companhia aérea. Sem intermediários nem comissões sobre a indemnização. Esta estimativa não constitui aconselhamento jurídico.

**Wichtigster produktsprachlicher Fehler:** `assinatura semanal` ist verständlich, aber `subscrição semanal` passt besser zur portugiesischen App- und Apple-Terminologie.

Für eine Veröffentlichung in Brasilien wäre eine separate Lokalisierung zu empfehlen. Die vorliegende Fassung ist PT-PT, nicht neutral für alle portugiesischsprachigen Märkte.

---

## 2.7 Nederlands

**Sprachurteil:** Verständlich, aber auffällig viele deutsche Satzmuster und englische Ersatzwörter. Besonders die rechtliche Passage klingt übersetzt.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota: vluchten & rechten | Unverändert | 27 |
| Untertitel | Vluchten, overstap, claim | **Overstaptijd en compensatie** | 27 |
| Stichwort | rechten | **annulering** | |
| Stichwort | compensatie | **vergoeding** | Gesamt: 82 |

`Claim` ist im Niederländischen gebräuchlich, verwischt hier aber den Unterschied zwischen Anspruch, Antrag und tatsächlicher Ausgleichszahlung. `Compensatie` bezeichnet das beworbene Ergebnis besser.

**Werbetext alt → neu (151 Zeichen):**

> Vlucht vertraagd of geannuleerd? Ga na of u recht hebt op compensatie en stel een brief op voor de luchtvaartmaatschappij. Vul zelf uw vluchttijden in.

**Stichwörter neu:**

```text
vlucht,vertraging,vergoeding,annulering,passagier,eu261,logboek,overstap,gate,reis
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| Avinota houdt uw vluchten bij | Unverändert |
| en zegt u bij vertraging waar u recht op hebt | en helpt u bij vertraging na te gaan of u recht hebt op compensatie |
| De vertrektijd groot, zoals op het vertrekbord | Uw vertrektijd staat groot in beeld, net als op het vertrekbord |
| gate, stoel en terminal | gate, stoelnummer en terminal |
| hoeveel speling er overblijft | hoeveel tijd u overhoudt voor uw overstap |
| Vluchtnummer en dag, klaar. Of met de hand met vertrek, bestemming en tijd. | Scan uw instapkaart of vul zelf de vertrek- en aankomstluchthaven, de datum en de vluchttijden in. |
| PASSAGIERSRECHTEN-CHECK | UW RECHTEN ALS PASSAGIER |
| instappen geweigerd | instapweigering |
| EU-verordening 261 | Verordening (EG) nr. 261/2004 |
| 250, 400 of 600 € per persoon | € 250, € 400 of € 600 per persoon |
| een kant-en-klare brief aan de airline | een voorbeeldbrief voor de luchtvaartmaatschappij |
| Zonder claimbureau, zonder deel van uw geld. | Zonder claimbureau en zonder commissie over uw compensatie. |
| Geen juridisch advies. | Deze inschatting is geen juridisch advies. |
| uren in de lucht | vlieguren |
| airlines | luchtvaartmaatschappijen |
| Met Plus te delen als tabel. | Met Plus kunt u uw logboek als tabel delen. |
| EERLIJK | PRIVACY |
| gemarkeerd met „Voorbeeld” | gemarkeerd als ‘Voorbeeld’ |
| 3 komende vluchten | maximaal 3 toekomstige vluchten |
| rechten-check | controle van uw passagiersrechten |
| onbeperkt vluchten | een onbeperkt aantal vluchten |
| logboek-export | export van uw logboek |
| in de iPhone-instellingen | via de instellingen van uw iPhone |
| Nieuw in 1.0: eerste versie. | Eerste versie. |

### Vollständiger korrigierter EU-261-Absatz

> **UW RECHTEN ALS PASSAGIER (ALTIJD GRATIS)**
>
> Kwam u minstens 3 uur te laat aan op uw eindbestemming? Werd uw vlucht geannuleerd of werd u de toegang tot het vliegtuig geweigerd? Avinota gaat na of u op grond van Verordening (EG) nr. 261/2004 mogelijk recht hebt op € 250, € 400 of € 600 compensatie per persoon. U krijgt uitleg, informatie over de toepasselijke termijn en een voorbeeldbrief voor de luchtvaartmaatschappij. Zonder claimbureau en zonder commissie over uw compensatie. Deze inschatting is geen juridisch advies.

**Wichtigste Fehler:**

- Die Europosition folgt derzeit dem deutschen Muster.
- `zonder deel van uw geld` ist eine besonders unnatürliche wörtliche Übersetzung.
- `airline` und `airlines` sind verständlich, aber in einer sorgfältig lokalisierten Beschreibung vermeidbar.

---

## 2.8 Polski

**Sprachurteil:** Inhaltlich weitgehend verständlich, stilistisch stellenweise steif. Die Ansprache mit `Twoje`, `Ci` usw. ist passend, solange sie durchgehalten wird. Beim Rechtswortschatz sollte das Polnische konsequent den offiziellen Begriffen folgen.

### Metadaten: alt → neu

| Feld | Alt | Neu | Neue Länge |
|---|---|---|---:|
| Name | Avinota: loty i prawa | Unverändert | 21 |
| Untertitel | Loty, przesiadki, rekompensata | **Przesiadki i odszkodowania** | 26 |
| Stichwort | prawa | **odwołanie** | Gesamt: 86 |

`Rekompensata` ist nicht unverständlich, aber `odszkodowanie` ist im Zusammenhang mit Fluggastrechten der passendere Begriff und entspricht auch der Begrifflichkeit der polnischen Verordnungsfassung.

**Werbetext alt → neu (147 Zeichen):**

> Lot opóźniony lub odwołany? Sprawdź, czy możesz ubiegać się o odszkodowanie, i przygotuj pismo do linii lotniczej. Godziny lotów wpisujesz ręcznie.

**Stichwörter neu:**

```text
lot,opóźnienie,odszkodowanie,odwołanie,pasażer,eu261,dziennik,przesiadka,bramka,podróż
```

### Beschreibung: alt → neu

| Alt | Neu |
|---|---|
| Avinota porządkuje Twoje loty | Avinota pomaga Ci organizować loty |
| a przy opóźnieniu mówi, co Ci przysługuje | a w razie opóźnienia pozwala sprawdzić, czy przysługuje Ci odszkodowanie |
| NAJBLIŻSZY ODLOT W JEDNYM SPOJRZENIU | NAJBLIŻSZY ODLOT W SKRÓCIE |
| Godzina odlotu w dużym formacie | Godzina odlotu wyświetlana dużą czcionką |
| jak na tablicy na lotnisku | jak na lotniskowej tablicy odlotów |
| Przy przesiadce pasek czasu pokazuje, ile zostaje zapasu. | W przypadku przesiadki oś czasu pokazuje, ile czasu masz w zapasie. |
| Numer lotu i dzień – gotowe. Albo ręcznie: skąd, dokąd i o której. | Zeskanuj kartę pokładową lub wpisz ręcznie lotnisko wylotu i przylotu, datę oraz godziny lotu. |
| SPRAWDZANIE PRAW PASAŻERA | SPRAWDŹ SWOJE PRAWA PASAŻERA |
| Przylot z 3-godzinnym opóźnieniem | Dotarcie do miejsca docelowego z co najmniej 3-godzinnym opóźnieniem |
| odmowa wejścia na pokład | odmowa przyjęcia na pokład |
| według rozporządzenia UE 261 | na podstawie rozporządzenia (WE) nr 261/2004 |
| czy prawdopodobnie przysługuje | czy może Ci przysługiwać odszkodowanie w wysokości |
| 250, 400 lub 600 € na osobę | 250, 400 lub 600 euro na osobę |
| z uzasadnieniem, terminem i gotowym pismem | wraz z uzasadnieniem, informacją o terminie i wzorem pisma |
| Bez portalu i bez prowizji od Twoich pieniędzy. | Bez pośredników i bez prowizji od odszkodowania. |
| To nie porada prawna. | Wynik ma charakter orientacyjny i nie stanowi porady prawnej. |
| godziny w powietrzu | czas spędzony w powietrzu |
| Z Plus udostępnisz go jako tabelę. | W wersji Plus możesz udostępnić dziennik lotów w formie tabeli. |
| UCZCIWIE | PRYWATNOŚĆ |
| Uwaga do pierwszej wersji | W pierwszej wersji aplikacji |
| 3 nadchodzące loty | do 3 nadchodzących lotów |
| sprawdzanie praw i dziennik | sprawdzanie praw pasażera i dziennik lotów |
| nielimitowane loty | nieograniczona liczba zapisanych lotów |
| Bez abonamentu tygodniowego. | Bez subskrypcji tygodniowej. |
| Możesz zrezygnować w każdej chwili w Ustawieniach iPhone'a. | Subskrypcję możesz anulować w dowolnym momencie w ustawieniach iPhone’a. |
| Nowości w 1.0: pierwsza wersja. | Pierwsza wersja. |

### Vollständiger korrigierter EU-261-Absatz

> **SPRAWDŹ SWOJE PRAWA PASAŻERA (ZAWSZE ZA DARMO)**
>
> Opóźnienie w dotarciu do miejsca docelowego wyniosło co najmniej 3 godziny? Twój lot odwołano lub odmówiono Ci przyjęcia na pokład? Avinota sprawdza, czy na podstawie rozporządzenia (WE) nr 261/2004 może Ci przysługiwać odszkodowanie w wysokości 250, 400 lub 600 euro na osobę. Otrzymasz uzasadnienie, informację o obowiązującym terminie oraz wzór pisma do linii lotniczej. Bez pośredników i bez prowizji od odszkodowania. Wynik ma charakter orientacyjny i nie stanowi porady prawnej.

**Wichtigster Fachfehler:** `odmowa wejścia na pokład` ist nicht so eindeutig wie `odmowa przyjęcia na pokład`. Letzteres bezeichnet die verweigerte Beförderung des Passagiers und ist der einschlägige Rechtsbegriff.

Die Abkürzung `wg` im bisherigen Werbetext wirkt zudem unnötig gedrängt. Bei einer ursprünglichen Länge von nur 124 Zeichen bestand kein Anlass dafür.

---

## 2.9 Längenprüfung der vorgeschlagenen neuen Metadaten

| Sprache | Name | Untertitel | Werbetext | Stichwörter Zeichen | Stichwörter UTF-8-Bytes | Ergebnis |
|---|---:|---:|---:|---:|---:|---|
| Français | 24 | 29 | 147 | 85 | 85 | OK |
| Español | 26 | 25 | 148 | 82 | 85 | OK |
| Italiano | 23 | 24 | 144 | 83 | 83 | OK |
| Português | 24 | 24 | 139 | 81 | 86 | OK |
| Nederlands | 27 | 27 | 151 | 82 | 82 | OK |
| Polski | 21 | 26 | 147 | 86 | 92 | OK |

Die Stichwortänderungen sind **[Urteil]** aus sprachlicher und ASO-strategischer Sicht. Sie vermeiden einige exakte Wiederholungen aus den Namen und ergänzen den relevanten Anwendungsfall Flugannullierung. Mir liegen keine aktuellen Suchvolumina oder Rankingdaten vor. Ich behaupte daher nicht, dass diese Stichwörter nachweislich mehr Downloads erzielen werden.

Die Namen müssen nicht geändert werden. Sie sind verständlich, kurz genug und konsistent.

## 2.10 Abschließende Freigabeprüfung des Store-Pakets

Die folgenden Punkte lassen sich nicht allein durch bessere Übersetzungen lösen.

| Punkt | Befund | Entscheidung |
|---|---|---|
| Zeichenlängen | Alle sechs Ausgangsfassungen innerhalb der Grenzen | **Freigabefähig** |
| Fremde Marken in Stichwörtern | Keine offensichtlichen fremden App-Markennamen in den geprüften Listen | **Freigabefähig** |
| EU-261-Bezeichnungen | In allen sechs Fassungen unpräzise | **Korrigieren** |
| Automatischer Geldanspruch | Werbetexte und Einstiege formulieren zu bestimmt | **Korrigieren** |
| Flugnummer und Datum genügen | Widerspricht dem sichtbaren Stand der Beispielsuche | **Vor Freigabe ändern** |
| Bordkartenscan | Neue Funktion in den Beschreibungen nicht berücksichtigt | **Nach Funktionstest ergänzen** |
| Sieben Tage kostenlos | Tatsächliche Konfiguration beider beworbener Abo-Varianten nicht belegt | **In App Store Connect prüfen** |
| Immer kostenloser Rechteprüfer | Dauerhaftes Leistungsversprechen | **Nur bei verbindlicher Produktentscheidung beibehalten** |
| Fristberechnung | Rechtsraum und korrekte Berechnung nicht aus den Bildern ersichtlich | **Fachlich prüfen** |
| Lokale Speicherung | Datenblatt und tatsächliche technische Datenflüsse nicht vorgelegt | **Technisch prüfen** |
| Plus/Premium | Store-Name und eingebauter Kern stimmen nicht überein | **Klären** |
| Beispielkennzeichnung | Nicht auf allen betroffenen Bildschirmen sichtbar | **Korrigieren** |

Drei Punkte verdienen besondere Aufmerksamkeit:

**1. Fristen:** [Gedächtnis] Es gibt keine einheitliche, für sämtliche Ansprüche nach der Verordnung geltende unionsweite Verjährungsfrist. Das anwendbare nationale Recht ist relevant. Wenn der Rechner lediglich einen pauschalen Zeitraum auf das Flugdatum addiert, darf keine der Sprachfassungen eine verlässliche Fristbestimmung versprechen.

**2. Testabo:** [Gedächtnis] Die Berechtigung für ein kostenloses Einführungsangebot hängt unter anderem von der tatsächlichen Produkt- und Angebotskonfiguration sowie der bisherigen Nutzung innerhalb der betreffenden Abonnementgruppe ab. Ein bereits früher berechtigter oder zahlender Nutzer bekommt nicht zwangsläufig erneut sieben kostenlose Tage. Die Store-Beschreibung sollte das Angebot nicht jedem Nutzer bedingungslos garantieren.

**3. Datenschutz:** Die Aussage, dass Flüge nur lokal in der App gespeichert werden, ist deutlich besser als ein pauschales „Alles bleibt auf dem iPhone“. Sie darf aber nicht aus dem Gestaltungskonzept abgeleitet werden. Zu prüfen sind insbesondere Synchronisierung, Sicherungen, Analyse- und Fehlerberichte sowie die Datenverarbeitung beim Bordkartenscan.

**[Gedächtnis]** Für die Store-Prüfung ist neben den im Auftrag genannten Metadatenregeln insbesondere die sachliche Übereinstimmung zwischen beworbenen Funktionen und tatsächlichem App-Verhalten relevant. Meine Apple-Einordnung ist keine aktuelle Live-Prüfung der Richtlinien zum Einreichungsdatum.

---

**Endurteil: Noch keine Einreichungsfreigabe.**

Das liegt weder am Rollfeld-Grün noch an den Zeichenlängen. Die entscheidenden Hindernisse sind die als reguläre Suche präsentierten Beispielflüge, die zu definitive Darstellung möglicher Ausgleichszahlungen und die noch nicht belegten Leistungsversprechen.

Das Design kann auf seiner bestehenden Grundlage verbessert werden. Die Store-Texte sind nach den genannten sprachlichen Korrekturen brauchbar – aber erst dann veröffentlichungsreif, wenn das tatsächliche Produkt genau das leistet, was sie versprechen.
