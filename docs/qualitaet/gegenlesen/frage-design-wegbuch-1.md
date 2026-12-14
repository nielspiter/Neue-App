# Gegenlesen: frage-design-wegbuch-1

Stand: 2026-12-14 20:41 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s1-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s1-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s1-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s1-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s1-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s2-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s2-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s2-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s2-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s2-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s3-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s3-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s3-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s3-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s3-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s4-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s4-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s4-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s4-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s4-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s5-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s5-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s5-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s5-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s5-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s6-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s6-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s6-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s6-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s6-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s7-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s7-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s7-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s7-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/s7-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch/stile.jpg · geschätzte Kosten: 0.67 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung V2–V5 nach A–F

**Bewertungsgrundlage und Sicherheit:**

- **[S] Sicher:** Sichtbare Gestaltung und Texte der vorgelegten Bilder, rechnerische Zusammenhänge, Angaben aus dem Auftrag. V1 ist die vorgelegte Nachzeichnung, nicht die von mir überprüfte aktuelle Driversnote-App.
- **[G] Gedächtniswissen:** Kenntnisse über iOS-Bedienmuster, SwiftUI, Barrierefreiheit und grundsätzliche steuerliche Unterschiede zwischen DE und AT. Keine aktuelle Rechts- oder Richtlinienprüfung.
- **[E] Einschätzung:** Sämtliche Punktwertungen, erwartete Bediengeschwindigkeit, Sonnenlesbarkeit, gestalterische Eigenständigkeit und erwarteter Implementierungsaufwand. Keine gemessenen Nutzertests.

Ich bewerte den **vorliegenden Entwurf**, nicht seine denkbare verbesserte Fassung. Fehlende Funktionen werden nicht wohlwollend hinzugedacht. Lesbarkeit im Auto bedeutet hier Bedienung im stehenden Fahrzeug, nicht während der Fahrt.

**Berechnung:** Summe = 0,25 A + 0,20 B + 0,15 C + 0,10 D + 0,20 E + 0,10 F. Maximum 5,00.

| Kriterium | Gewicht | Maßstab für 5 Punkte |
|---|---:|---|
| A – Hauptaufgabe | 25 % | Unmittelbar verständlich, minimale Interaktion, geringe Fehlergefahr |
| B – Lesbarkeit | 20 % | Auch beim kurzen Blick klare wichtigste Information, starke Kontraste |
| C – Ehrlichkeit | 15 % | Vorschlag, tatsächlicher Zustand und Konsequenz eindeutig unterschieden |
| D – Bewährter Ablauf | 10 % | Vertrautes, vorhersehbares Bedienmodell |
| E – Eigenständigkeit | 20 % | Produktspezifische Gestaltung statt austauschbarer App-Schablone |
| F – Robustheit | 10 % | Gut skalierbar bei großen Schriften, längeren Übersetzungen und wechselnden Daten |

### 1.1 Bildschirm 1 – Eingang

Hauptaufgabe: Offene Fahrten erkennen, dringende zuerst bearbeiten und korrekt einordnen.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| V2 | 4 | 3 | 2 | 4 | 5 | 3 | **3,60** | Herausragende Identität, aber zu viele Informationen und riskante Sammelbestätigung |
| V3 | 2 | 3 | 2 | 3 | 4 | 3 | **2,80** | Wochenkalender beantwortet die falsche Frage; zwei Fahrten sichtbar, vier werden bestätigt |
| **V4** | **5** | **5** | **5** | **4** | **4** | **4** | **4,60** | Eine Fahrt, drei eindeutige Entscheidungen, Vorschlag ausdrücklich gekennzeichnet |
| V5 | 3 | 3 | 2 | 4 | 4 | 3 | **3,15** | Übersichtliche Liste, aber zusätzliche Auswahlhandlung und unklare Korrekturmöglichkeit |

**Urteil:** V4 gewinnt deutlich. V2 ist der bessere Markenentwurf, V4 das bessere Werkzeug zum Einordnen.

[S] V2 zeigt „dienstlich · gespeicherter Kunde“ beinahe wie eine bereits feststehende Tatsache. Dass es Vorschläge sind, steht hauptsächlich im Sammelknopf. Das genügt mir nicht.

[E] Eine pauschale Bestätigung aller Fahrten ist gerade bei einem Fahrtenbuch kein uneingeschränktes Geschwindigkeitsmerkmal. Sie kann die falsche Handlung beschleunigen.

### 1.2 Bildschirm 2 – Einordnen

Hauptaufgabe: Eine konkrete Fahrt einschließlich der notwendigen Angaben prüfen, gegebenenfalls korrigieren und übernehmen.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| V2 | 4 | 3 | 3 | 4 | 5 | 3 | **3,75** | Sehr vollständige, produktspezifische Prüfung; zu viele kleine Informationen |
| V3 | 4 | 4 | 3 | 4 | 3 | 4 | **3,65** | Einfache Auswahl, aber keine sichtbare Prüfung der dienstlichen Angaben |
| V4 | 2 | 3 | 3 | 3 | 5 | 4 | **3,25** | Eigenständiger Belegcharakter, Arbeitsweg fehlt, Formulardichte zu hoch |
| **V5** | **5** | **4** | **4** | **4** | **4** | **4** | **4,25** | Beste Hierarchie für den häufigen Fall eines zutreffenden Vorschlags |

**Urteil:** V5. Hier stimmt die Reihenfolge: Fahrt → vorgeschlagene Kategorie → Begründung → prüfbare Angaben → Entscheidung.

[S] V2 enthält allerdings zwei besonders wertvolle Elemente, die V5 fehlen: die Tachostände und die verständliche Erklärung späterer Änderungen.

[G] „Pflichtangaben fürs Finanzamt“ würde ich nicht pauschal über dieselbe Feldgruppe für deutsche und österreichische Nutzer schreiben. Ebenso ist „Entfernungspauschale“ keine neutrale länderübergreifende Bezeichnung für den Arbeitsweg.

[E] V5 ist nicht als universeller Einordnungsbildschirm fertig. Für Fahrten ohne belastbaren Vorschlag braucht es einen gleichwertigen Zustand ohne vorausgewählte Kategorie.

### 1.3 Bildschirm 3 – Plus-Menü

Hauptaufgabe: Fahrt starten, Fahrt nachtragen oder Kilometerstand erfassen.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| V2 | 4 | 3 | 4 | 4 | 4 | 3 | **3,70** | Nützlicher Fahrzeugkontext, aber aus drei Aktionen wird eine ganze Informationsseite |
| V3 | 3 | 2 | 4 | 2 | 3 | 2 | **2,75** | Radialmenü sieht interessant aus, ist aber unnötig lernbedürftig und schlecht skalierbar |
| **V4** | **5** | **5** | **4** | **4** | **4** | **4** | **4,45** | Sofort verständlicher Fahrtstart und zwei klar getrennte Alternativen |
| V5 | 3 | 4 | 2 | 3 | 4 | 4 | **3,35** | Schnelle Wiederholungsfahrt, aber Ziel und typische Kilometer ergeben noch keine tatsächliche Fahrt |

**Urteil:** V4. Die große Startfläche ist hier funktional begründet, kein dekoratives Element.

[E] Allerdings ist die starke Bevorzugung des manuellen Fahrtstarts eine Produktentscheidung, die ich durch Nutzungsdaten überprüfen würde. Bei zuverlässiger automatischer Erkennung könnte „Fahrt nachtragen“ die wichtigere Plus-Funktion sein.

[S] V2 verwendet die gelbe letzte Tachoziffer ohne Fristbezug. Das verletzt bereits die eigene Gestaltungsregel.

### 1.4 Bildschirm 4 – Fahrten/Buch

Hauptaufgabe: Fahrten eines Monats nachvollziehen, Kilometerstände kontrollieren, Lücken und Änderungen finden.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **V2** | **5** | **3** | **2** | **4** | **5** | **3** | **3,85** | Mit Abstand stärkstes Kontrollwerkzeug; irreführende Zustands- und Lückenkommunikation |
| V3 | 3 | 4 | 4 | 4 | 3 | 5 | **3,65** | Angenehm lesbar, aber eher Fahrthistorie als prüfbares Fahrtenbuch |
| V4 | 2 | 2 | 3 | 3 | 4 | 2 | **2,65** | Kalender verschafft Überblick über Tage, nicht über die Kilometerkette |
| V5 | 3 | 2 | 2 | 4 | 4 | 2 | **2,85** | Klassische Buchhaltungstabelle, auf dem iPhone zu eng; Abkürzungen und unmarkierte Lücken |

**Urteil:** V2 ist der wichtigste eigene Entwurf im gesamten Satz. Hier hat Wegbuch einen nachvollziehbaren Produktunterschied gegenüber einer gewöhnlichen Fahrtenliste.

Aber:

- [S] „Kette geprüft“ steht neben einer prominent ausgewiesenen Lücke. Eine technische Prüfung und die inhaltliche Vollständigkeit werden nicht ausreichend unterschieden.
- [S] „Nachtragen oder als privat erfassen“ legt nahe, eine unbekannte Strecke bequem zu einer Privatfahrt erklären zu können.
- [S] In V5 beträgt die Differenz zwischen 47.998 und 48.144 km insgesamt 146 km. Die angegebene Fahrt erklärt davon 81 km. Die verbleibenden **65 km** werden nicht sichtbar problematisiert.

[E] V2 gewinnt trotz C = 2, nicht wegen akzeptabler Ehrlichkeit. Der Entwurf ist in dieser Form nicht freigabefähig.

### 1.5 Bildschirm 5 – Bericht

Hauptaufgabe: Einen Zeitraum auswählen, Vollständigkeit und Summen prüfen sowie PDF oder CSV exportieren.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **V2** | **5** | **4** | **1** | **4** | **5** | **3** | **3,90** | Sehr gute Berichtsarchitektur, aber mehrere gravierende Vertrauensprobleme |
| V3 | 4 | 1 | 2 | 5 | 3 | 3 | **2,90** | Vertraute Dokumentenvorschau, viel zu klein; sichtbare Wiederholungen im Beispieldokument |
| V4 | 2 | 3 | 1 | 3 | 3 | 4 | **2,55** | Steuerlicher Verkaufseffekt verdrängt die eigentliche Berichtsfunktion |
| V5 | 3 | 4 | 4 | 4 | 3 | 5 | **3,65** | Gute Vorabprüfung, aber keine Summen, kein sichtbarer CSV-Export und wenig Berichtskontext |

**Urteil:** V2 als Architektur, ausdrücklich **nicht** als fertiger Bildschirm.

Die drei schwerwiegenden Probleme:

1. **[S] „Buch unverändert“ und „1 Änderung mit Grund“.** Die Aussagen können technisch miteinander vereinbar sein, wenn die Integritätsprüfung eines Änderungsprotokolls gemeint ist. Für normale Nutzer wirken sie widersprüchlich.
2. **[S] Vier offene Fahrten fehlen in den Summen, während der Hauptknopf „PDF fürs Finanzamt teilen“ anbietet.** Das suggeriert einen höheren Fertigstellungsgrad, als der Bildschirm selbst ausweist.
3. **[S/G] Die behaupteten 2.140 € weniger zu versteuernder Vorteil sind anhand der sichtbaren Daten nicht nachvollziehbar.** Eine Schätzung und der Zusatz „keine Steuerberatung“ ersetzen keine belastbare Berechnungsgrundlage. Die deutsche 1-%-Regel ist zudem kein allgemeines österreichisches Vergleichsmodell.

Eine zusätzliche rechnerische Auffälligkeit über die Bildschirme hinweg:

| Angabe | Kilometer |
|---|---:|
| Bericht: eingeordnete Fahrten | 703 |
| Eingang: offene Fahrten | 166 |
| Summe | **869** |
| Buch: 48.215 − 47.346 | **869** |
| Zusätzlich ausgewiesene Tacholücke | **51** |

[S] Wenn diese Ansichten denselben Fahrzeug- und Monatsstand darstellen, bleibt für die 51-km-Lücke rechnerisch kein Platz, sofern die Fahrtkilometer und die Lücke getrennte Strecken darstellen. Entweder sind die Beispieldaten inkonsistent oder die Summendefinition ist unklar.

**Das gehört vor dem nächsten Gestaltungslauf bereinigt.** Ein Fahrtenbuch verkauft Vertrauen in seine Zahlen.

### 1.6 Bildschirm 6 – Mehr/Einstellungen

Hauptaufgabe: Fahrzeug, Erfassung, Vorschlagsregeln, Erinnerungen, Sicherung und Abonnement verwalten.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **V2** | **5** | **3** | **3** | **4** | **5** | **3** | **4,00** | Fahrzeugbezogen, unmittelbar veränderbar, eigenständige Einstellungslogik |
| V3 | 3 | 4 | 2 | 4 | 3 | 5 | **3,35** | Klare Schalter, aber verkürzte beziehungsweise irreführende Automatikbegriffe und nicht sichtbare Verwaltung |
| V4 | 3 | 4 | 4 | 3 | 2 | 3 | **3,15** | Schnell überfliegbar, aber generisches Kachelmenü ohne erkennbare Zustandslogik |
| V5 | 4 | 4 | 4 | 5 | 2 | 5 | **3,80** | Solide Standardlösung, aber wenig produktspezifisch; wichtige Bereiche fehlen sichtbar |

**Urteil:** V2 vor V5. Die Einstellungen als Erklärung der Arbeitsweise von Wegbuch zu gestalten, ist eine gute Idee.

[G] Die Aussage „Keine Cloud. Sicherung nur, wenn Sie sie selbst exportieren“ muss allerdings mit dem tatsächlichen iOS-Sicherungsverhalten abgeglichen werden. Kein eigenes Benutzerkonto und kein eigener Cloud-Dienst bedeuten nicht automatisch, dass Daten niemals in eine iCloud-Gerätesicherung gelangen.

[S] „Abo 44,99 €/Jahr“ ist sichtbar. Ob dies aktueller Preis, bestehendes Abonnement oder Kaufangebot ist, bleibt offen. **Der Preis selbst lässt sich aus diesen Entwürfen nicht seriös bewerten.**

### 1.7 Bildschirm 7 – Gesamtbild

**Wichtige Einschränkung [S]:** Die fünf Bilder zeigen jeweils einen weiteren Eingangsentwurf, keine vollständige Gegenüberstellung mehrerer Bildschirme. Einen tatsächlich durchgespielten Gesamtfluss kann ich daraus nicht bewerten. Ich bewerte daher die erkennbare Navigations- und Gestaltungsarchitektur sowie ihre Anschlussfähigkeit an die übrigen Entwürfe.

| Variante | A | B | C | D | E | F | Summe | Entscheidend |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **V2** | **4** | **3** | **2** | **4** | **5** | **3** | **3,60** | Stärkstes übergreifendes System mit sichtbarer laufender Fahrt und klarer Navigation |
| V3 | 3 | 4 | 4 | 4 | 2 | 5 | **3,45** | Gute Reduktion, aber überdimensionierter Kennzahlenkopf ohne entsprechende Handlungsfunktion |
| V4 | 2 | 2 | 4 | 2 | 5 | 2 | **2,90** | Sehr eigenständig, aber gedrehte Navigation ist auf dem iPhone ein unnötiger Bediennachteil |
| V5 | 2 | 2 | 2 | 3 | 3 | 2 | **2,30** | Dichte Tabelle ohne klare Unterscheidung zwischen offen und erledigt; sichtbare Wiederholungen |

**Urteil:** V2 als übergreifendes System. Nicht als Begründung, den kompletten Eingang aus Bildschirm 1 V2 zu übernehmen.

[S] Besonders problematisch: Aus „Alle 4 wie vorgeschlagen bestätigen“ in S1-V2 wird in S7-V2 „Alle 4 bestätigen“. Gerade die wichtige Einschränkung ist verschwunden.

**Meine Systementscheidung:** S7-V2 liefert Navigation und laufenden Aufnahmezustand. S1-V4 liefert die schnelle Einordnung. S2-V5 liefert die Detailprüfung, wenn zusätzliche Angaben oder Korrekturen erforderlich sind.

---

## 2. Abstand zum Marktführer V1

[E] Ich bewerte konservativ. Eine bloß andere Blaunuance zählt nicht als eigenständige Farbwelt. Ein nicht vorhandenes Diagramm auf beiden Seiten zählt als gleich. Eine andere Überschrift allein ist noch keine andere Bildschirmarchitektur.

**Legende:** ≠ anders · = gleich beziehungsweise kein belastbarer Unterschied sichtbar.

### 2.1 Sechs sichtbare Punkte

| Bildschirm / Favorit | Farbe | Schrift | Formen | Symbole | Startanordnung | Wortwahl | Anders |
|---|---|---|---|---|---|---|---:|
| **1 · V4** | = Blau/Weiß | ≠ Condensed | ≠ kantige Großflächen | = ähnliche Grundnavigation | ≠ Fortschritt und Einzelfahrt | ≠ „dienstlich“, „Arbeitsweg“ | **4/6** |
| **2 · V5** | = Blau/Weiß | ≠ Condensed | ≠ Prüfbeleg statt Segmentsteuerung | ≠ Stifte, Schließen | ≠ Vorschlag zuerst | ≠ „Vorschlag prüfen“, „Stimmt so“ | **5/6** |
| **3 · V4** | = Blau/Weiß | ≠ Condensed | ≠ großer Startkreis | ≠ Start-, Stift-, Tachosymbol | ≠ eigene Startseite | ≠ „Von Hand“, „Tachostand“ | **5/6** |
| **4 · V2** | = blaue Grundwelt | ≠ Condensed | ≠ Linienbuch | ≠ Zählwerk, Schloss, Schraffur | ≠ Monat und Tacho | ≠ „Lücke“, „Kette geprüft“ | **5/6** |
| **5 · V2** | = blaue Grundwelt | ≠ Condensed | ≠ Balken und Prüfrahmen | = Teilen als wesentliches Symbol | ≠ Zeitraum und Summen | ≠ „Bericht“, „eingeordnet“ | **4/6** |
| **6 · V2** | = blaue Grundwelt | ≠ Condensed | ≠ Fahrzeugtafel, Linien | ≠ Kennzeichen, Zählwerk | ≠ Fahrzeug statt Konto | ≠ „Mehr“, „So ordnet Wegbuch vor“ | **5/6** |
| **7 · V2** | = blaue Grundwelt | ≠ Condensed | ≠ Schild und Linienbuch | = ähnliche Navigationssymbole | ≠ laufende Fahrt und Schild | ≠ „Eingang“, „Neu“, „Mehr“ | **4/6** |

**Ergebnis:** Alle sieben Favoriten erreichen die sichtbare Mindestanforderung. Drei davon allerdings nur genau.

Die Farbe ist gegen die tatsächlichen V1-Bilder der schwächste Differenzierungsfaktor. Ich sehe dort bereits eine sehr ähnliche blaue Grundwelt; ein maßgeblicher Türkisanteil ist in diesen Vorlagen nicht erkennbar.

### 2.2 Sechs Aufbau-Punkte

| Bildschirm / Favorit | a Hauptelement | b Anordnung | c Diagrammart | d Hauptknöpfe | e Gruppierung/Menge | f Bildschirmaufteilung | Anders |
|---|---|---|---|---|---|---|---:|
| **1 · V4** | ≠ Einzelfahrt statt Kartenliste | ≠ vertikale Entscheidung | = keines | ≠ drei große Aktionen untereinander | ≠ eine statt mehrerer Fahrten | = Eingang innerhalb der Tab-Navigation | **4/6** |
| **2 · V5** | ≠ Vorschlagsprüfung statt Bearbeitungsformular | ≠ Kategorie vor Detailfeldern | = keines | ≠ Hauptaktion plus zwei Alternativen unten | ≠ begründete, kompakte Angaben | = eigene Fahrtdetailansicht | **4/6** |
| **3 · V4** | ≠ Startinstrument statt Aktionsliste | ≠ Kreis über zwei Alternativen | = keines | ≠ große Primärfläche | = drei fachliche Aktionen | ≠ eigene Seite statt Overlay | **4/6** |
| **4 · V2** | ≠ Tachokette statt Fahrtenkarten | ≠ Tachospalte und durchgehende Zeilen | = kein eigentliches Diagramm | = Auswahlleiste oben | ≠ einzelne Buchzeilen mit Lückeneintrag | = eigener Fahrten-Tab | **3/6** |
| **5 · V2** | ≠ aktueller Bericht statt Berichtsarchiv | ≠ Auswertung über Export | ≠ gestapelter Balken statt keines Diagramms | ≠ feste Exportaktionen unten | ≠ Zeitraum, Summen, Prüfstatus | ≠ direkte Erstellung statt Archiv plus Erstellungsweg | **6/6** |
| **6 · V2** | ≠ Fahrzeug und Vorschlagsregeln statt Kontoliste | = vertikale Einstellungsgruppen | = keines | ≠ direkte Schalter und Verwaltungsaktionen | ≠ Fahrzeug, Regeln und Verwaltung neu gruppiert | = eigener Einstellungsbereich | **3/6** |
| **7 · V2** | = Liste offener Fahrten | ≠ Status, Schild, Diagramm, Liste | ≠ Fahrtbalken | ≠ große Sammelaktion unten | = vier offene Fahrten als Gruppe | = fünfteilige Grundnavigation | **3/6** |

**Ergebnis:** Alle sieben bestehen formal. S4, S6 und S7 erreichen beim Aufbau nur die Mindestgrenze.

Der stärkste eigenständige Aufbau ist der **Bericht S5-V2**. Den größten verbleibenden strukturellen Gleichlauf sehe ich bei der fünfteiligen Navigation mit herausgehobener mittlerer Plus-Aktion.

Diese Abstandsprüfung ist eine gestalterische Bewertung nach dem vorgegebenen Raster, **keine rechtliche Unbedenklichkeitsprüfung**.

---

## 3. Mein Platz 1 je Bildschirm und die drei wichtigsten Verbesserungen

Die angegebenen A-Zielwerte sind [E] erwartete Werte nach Verbesserung, keine gemessenen Ergebnisse.

### 3.1 Eingang – **V4 · 4,60/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Dringlichkeit richtig priorisieren.** Die zuerst fällige Fahrt zuerst zeigen. Oben „1 von 4 · bis morgen einordnen“ und eine kompakte Aktion „Alle anzeigen“. Im vorliegenden Beispiel startet V4 mit einer Fahrt mit drei verbleibenden Tagen, obwohl im Eingang eine dringendere vorliegt. |
| 2 | **Die Fahrt statt der Kilometerzahl zum Hauptelement machen.** 81 km etwas verkleinern, Start und Ziel deutlich vergrößern. Abfahrtszeit und Ziel identifizieren die Fahrt besser als die große Kilometerzahl allein. |
| 3 | **Direkte, konsistente Entscheidung.** Drei sichtbare Tasten behalten, Wischgesten zusätzlich anbieten und nach der Einordnung unmittelbar die nächste Fahrt zeigen. Kurzzeitig „Rückgängig“ anbieten, ohne spätere Änderungen am Buch unsichtbar zu machen. |

**A-Ziel: 5.** Keine zusätzliche Pflichtbestätigung bei bereits vollständigen, eindeutig geprüften Angaben.

### 3.2 Einordnen – **V5 · 4,25/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Konkrete Bestätigung statt „Stimmt so“.** Beispielsweise „Als dienstlich übernehmen“. Bei einem anderen Vorschlag entsprechend wechseln. Ohne Vorschlag drei gleichwertige Kategorien zeigen. |
| 2 | **Tachostände und Datenherkunft ergänzen.** Unter der Fahrtzeile „Tacho 48.215 → 48.277“. Automatisch übernommene Angaben als solche kenntlich machen. „Angaben zur Fahrt“ statt pauschaler Finanzamtsformulierung. |
| 3 | **Nur Unvollständiges aufhalten.** Fehlende erforderliche Angaben direkt im betroffenen Feld anzeigen und bearbeitbar machen. Vollständige Fahrten mit einer Aktion übernehmen; nicht nach jeder Einordnung einen zweiten Prüfprozess erzwingen. |

**A-Ziel: 5 bei vollständigen Fahrten, mindestens 4 bei notwendiger Korrektur.**

Wichtig für das Zusammenspiel: S1-V4 und S2-V5 dürfen **nicht** zwei obligatorische Bestätigungsbildschirme für dieselbe Fahrt werden. S2 ist die vertiefte Prüfung, nicht die Wiederholung von S1.

### 3.3 Plus-Menü – **V4 · 4,45/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Fahrzeug und Startstand eindeutig zeigen.** Oberhalb des Startknopfs „VW Passat · M-WB 2741“, darunter „Letzter Buchstand: 48.215 km“. Den Buchstand nicht als aktuell abgelesenen Tachostand ausgeben. |
| 2 | **Aktionen vollständig benennen.** „Fahrt nachtragen“ statt „Von Hand“, „Kilometerstand erfassen“ statt „Tachostand“. Bei großen Schriftgrößen die unteren Aktionen untereinander anordnen. |
| 3 | **Aufnahmezustand absichern.** Ist eine Fahrt aktiv, ersetzt „Fahrt beenden“ die Startfunktion. Laufzeit und Kilometer anzeigen. Ein erneuter Start darf nicht versehentlich eine parallele Fahrt erzeugen. |

**A-Ziel: 5.** Fahrtstart bleibt unmittelbar erreichbar.

[E] Den Kreis würde ich etwas verkleinern, aber beibehalten. Er ist hier ein Bedieninstrument, kein dekorativer Fortschrittsring.

### 3.4 Fahrten – **V2 · 3,85/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Prüfzustände trennen.** „Änderungsprotokoll geprüft“ nur bei tatsächlich entsprechender Prüfung. Daneben beziehungsweise darunter „1 ungeklärte Tachodifferenz“. Kein grünes oder beruhigendes Gesamtsignal bei inhaltlich ungeklärtem Buch. |
| 2 | **Lücke neutral auflösen.** „51 km ungeklärt · Tacho 48.012 → 48.063 · Differenz prüfen“. Danach tatsächliche Fahrt nachtragen oder belegbaren Eingabefehler korrigieren. Keine bequeme pauschale Privatzuordnung. |
| 3 | **Tabelle zugänglich machen.** Fahrttyp zusätzlich ausgeschrieben, nicht nur durch Farbe und Schraffur. Bei großen Schriften dreispaltige Darstellung in zweizeilige Buchzeilen umstellen. Änderungen direkt antippbar mit Vorher/Nachher, Datum und Grund. |

**A-Ziel: 5.** Die Kilometerkette und die unmittelbare Sichtbarkeit von Abweichungen bleiben erhalten.

Hier würde ich außerdem die eigene Farbregel konsequent anwenden: Eine Tacholücke ist nicht automatisch eine Frist. Für sie eine eigene, zurückhaltende Warnkennzeichnung definieren statt dasselbe Umleitungsgelb zu verwenden.

### 3.5 Bericht – **V2 · 3,90/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Steuervergleich vollständig vom Bericht entfernen.** Die 2.140-€-Behauptung streichen. An der Stelle Zeitraum, Fahrzeug, Änderungsanzahl und Vollständigkeit anzeigen. Ein möglicher Steuervergleich wäre ein separates, länderspezifisches Produktmerkmal. |
| 2 | **Ehrlichen Prüfblock aus V5 übernehmen.** Beispielsweise „15 von 19 Fahrten eingeordnet · 4 offen · 1 Tachodifferenz · 1 dokumentierte Änderung“. Keine Aussage „Buch unverändert“, wenn eigentlich die Integrität des Protokolls gemeint ist. |
| 3 | **Export nach tatsächlichem Zustand benennen.** Vollständig: „PDF teilen“ und „CSV exportieren“. Unvollständig: „Vorläufiges PDF teilen“, mit sichtbarem Hinweis auf Inhalt und fehlende Fahrten im Dokument selbst. Keine Empfängerbezeichnung, die Abgabereife suggeriert. |

**A-Ziel: 5.** Direkter Export bleibt erhalten; keine unnötige Sperre für einen bewusst vorläufigen Bericht.

[E] Die Prüfsumme würde ich in die technischen Details und den Bericht selbst verschieben. Eine sichtbare Zeichenfolge ist kein verständlicher Vertrauensbeweis.

### 3.6 Mehr – **V2 · 4,00/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Einstellungen nach Funktion trennen.** „Vorschläge“, „Aufzeichnung“, „Erinnerungen“ und „Verwaltung“. Die ersten beiden Vorschlagsregeln beispielsweise „Dienstlich vorschlagen: werktags 7–18 Uhr“ und „Gespeicherte Orte für Vorschläge nutzen“. |
| 2 | **Datensicherung als zentrale Funktion behandeln.** Eigene volle Zeile „Datensicherung · zuletzt …“ beziehungsweise „Noch keine Sicherung“. Export und Wiederherstellung erreichbar machen. Die Aussage zur lokalen Speicherung erst nach technischer Prüfung endgültig formulieren. |
| 3 | **Abo und Schalter iOS-vertraut gestalten.** Native oder gleichwertig zugängliche Schalter statt kleiner dunkler Kästchen. „Abonnement verwalten“ mit tatsächlichem Status und lokalisiertem Preis; Kaufwiederherstellung auffindbar machen. Keine lose Gruppe unterschiedlich breiter Verwaltungs-Chips. |

**A-Ziel: 5.**

[G] Bei einem über den App Store vertriebenen Abonnement sollte die angezeigte Preisangabe aus den tatsächlichen Store-Produktdaten stammen. Eine im Entwurf fest eingetragene Zahl darf nicht zur dauerhaft fest verdrahteten Preisangabe werden. Das ist keine Aussage, dass der Screenshot bereits gegen eine konkrete App-Store-Regel verstößt.

### 3.7 Gesamtbild – **V2 · 3,60/5**

| Priorität | Konkrete Verbesserung |
|---|---|
| 1 | **Laufende Fahrt zu einem echten globalen Zustand machen.** Kompakte Statuszeile auf den relevanten Hauptseiten, mit Dauer, Strecke und klarer Beenden-Aktion. Keine zweite konkurrierende Aufnahmefunktion. |
| 2 | **Eingang auf eine Entscheidungshierarchie reduzieren.** Den Monatsbalken aus dem Eingang entfernen und in Fahrten/Bericht verlagern. Als Hauptaktion „4 Fahrten prüfen“, nicht „Alle 4 bestätigen“. Direkt zur ersten dringenden Fahrt aus S1-V4 führen. |
| 3 | **Ein einheitliches Bedienmodell definieren.** Überall dieselben Kategorien, Wischrichtungen, Fristformulierungen, Änderungszustände und Zurück-Aktionen. Die fünf Navigationsbereiche beibehalten; „Neu“ als Aktion klar von den vier Inhaltsbereichen unterscheiden. |

**A-Ziel: mindestens 4, voraussichtlich 5 für die Einordnungsaufgabe.**

#### Empfohlener zusammenhängender Ablauf

| Situation | Darstellung |
|---|---|
| App öffnen, offene Fahrten vorhanden | S7-V2 als reduzierter Rahmen mit S1-V4 als direktem Arbeitsbereich |
| Fahrt mit vollständigem Vorschlag | Einordnen mit einer Aktion |
| Fahrt mit fehlenden oder unsicheren Angaben | S2-V5 zur gezielten Prüfung |
| Manuelle Fahrt oder Tachostand | S3-V4 |
| Fahrten kontrollieren | S4-V2 |
| Monat auswerten und exportieren | S5-V2 mit ehrlicher Vorabprüfung |
| Regeln, Fahrzeug, Sicherung und Abo | S6-V2 |

**Übergreifender Einwand zur Sieben-Tage-Frist [G]:** Ich würde sie ohne belastbare länder- und anwendungsbezogene Prüfung nicht als allgemeine, einheitliche gesetzliche Frist für alle deutschen und österreichischen Nutzer darstellen. Wenn Wegbuch eine eigene Bearbeitungsfrist setzt, muss diese als solche verständlich sein. Außerdem muss geklärt werden, wie verspätete Einordnungen transparent dokumentiert werden.

---

## 4. Blindurteil: KI-Standard oder Design-Agentur?

[E] Dies ist eine visuelle Eindrucksbewertung, keine Feststellung über den tatsächlichen Urheber. Auch professionell gestaltete Apps dürfen Standardkomponenten verwenden. Entscheidend ist, ob die Kombination sichtbar aus dem konkreten Produktproblem abgeleitet ist.

### 4.1 Prüfung der typischen KI-Muster

**Legende:** ● deutlich vorhanden · ◐ teilweise beziehungsweise Tendenz · – nicht erkennbar · n. p. nicht prüfbar

| Typisches Muster | S1 V4 | S2 V5 | S3 V4 | S4 V2 | S5 V2 | S6 V2 | S7 V2 |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Gleich runde Karten mit weichem Schatten | – | – | – | – | – | – | – |
| 2×2-Kacheln mit Zahl und grauem Untertitel | – | – | – | – | – | – | – |
| Symbol im farbigen Kreis vor jeder Zeile | – | – | – | – | – | – | – |
| Begrüßungskopf | – | – | – | – | – | – | – |
| Fortschrittsring als Hauptelement | – | – | – | – | – | – | – |
| Verläufe oder Glas | – | – | – | – | – | – | – |
| Emoji | – | – | – | – | – | – | – |
| Funkel-Symbole | – | – | – | – | – | – | – |
| Systemschrift ohne Rangordnung | – | – | – | – | – | – | – |
| Überall Titel plus grauer Untertitel | – | ◐ | – | – | ◐ | ◐ | ◐ |
| Gleichförmige Abstände unabhängig vom Inhalt | ◐ | – | ◐ | – | – | – | – |
| Zentrierte Leerzustände | n. p. | n. p. | n. p. | n. p. | n. p. | n. p. | n. p. |
| Jede Seite nach derselben Schablone | – | – | – | – | – | – | ◐ |

Die große freie Fläche einiger Entwürfe ist kein gezeigter Leerzustand. Einen Zustand ohne Fahrten, ohne Fahrzeug oder ohne Bericht kann ich anhand der Bilder nicht beurteilen.

### 4.2 Blindurteil je Favorit

| Bildschirm | Urteil | Entscheidender Eindruck | Verbleibendes Risiko |
|---|---|---|---|
| **1 · V4** | **Agentur** | Eigenständige Entscheidungsoberfläche mit starkem typografischem Schwerpunkt | Drei gleich große Tasten und viel ungenutzter Raum wirken noch prototypisch |
| **2 · V5** | **Agentur** | Begründeter Vorschlag und bearbeitbarer Fahrtbeleg schaffen eine klare Produktsprache | Großzügige Leerstelle zwischen Beleg und Aktionen wirkt bei bestimmten Inhalten unfertig |
| **3 · V4** | **Agentur, knapp** | Startinstrument ist funktional hergeleitet und sofort verständlich | Riesiger Kreis plus zwei Kacheln könnte isoliert auch ein generiertes Fitness-App-Muster sein |
| **4 · V2** | **Agentur, deutlich** | Tachospalte, Kilometerkette, Schraffur und Korrekturhinweis ergeben eine eigene visuelle Grammatik | Zu kleine Nebeninformationen und Zählwerk als Dekoration |
| **5 · V2** | **Agentur** | Bericht als prüfbares Dokument statt generischem Statistik-Dashboard | Prüfsummenrahmen und Steuervergleich wirken wie künstlich hinzugefügte Vertrauens- und Verkaufsargumente |
| **6 · V2** | **Agentur, knapp** | Fahrzeugtafel und lesbare Vorschlagsregeln sind produktspezifisch | Lose Chips und selbst entworfene Schalter mindern den professionellen Eindruck |
| **7 · V2** | **Agentur** | Schild, Fristspalte, laufende Fahrt und Linienstruktur bilden eine erkennbare eigene Welt | Zu viele gleichzeitig demonstrierte Funktionen; Gefahr eines überladenen Konzeptbildes |

**Gesamturteil:** Die ausgewählten Entwürfe wirken überwiegend **individuell gestaltet, nicht vibe-coded**. Sie wirken allerdings noch nicht wie ein vollständig ausproduziertes, durch Nutzertests geschärftes Agenturprodukt.

Die wichtigsten Gegenbeispiele unter den nicht gewählten Varianten:

- **S6-V4:** typisches austauschbares Dashboard-Kachelmuster.
- **S7-V3:** große Kennzahl auf dunklem Kopf ohne ausreichend begründete Funktion.
- **S3-V3:** auffälliges Interaktionskonzept, dessen Originalität den Gebrauchswert überholt.
- **S2-V3:** drei gleichartige Auswahlflächen mit Titel, Beschreibung und Pfeil – leicht als generisches App-Gerüst reproduzierbar.

Was Wegbuch am stärksten vor dem KI-Standardeindruck schützt, sind **nicht** die eckigen Ecken oder die besondere Schrift allein. Es sind die spezifischen Darstellungsentscheidungen für Tachostände, Fristen, Fahrtvorschläge und Änderungen.

---

## 5. Schluss

Die Summen beziehen sich auf die **unveränderten Originalentwürfe**, nicht auf die vorgeschlagenen Verbesserungen.

| Bildschirm | Mein Platz 1 | Summe | Abstand sichtbar | Aufbau | KI-Standard/Agentur | Einwand mit Gewicht „hoch“ |
|---|---|---:|---:|---:|---|---|
| 1 Eingang | **V4** | **4,60** | 4/6 | 4/6 | Agentur | Nein – Dringlichkeit und Reihenfolge korrigieren |
| 2 Einordnen | **V5** | **4,25** | 5/6 | 4/6 | Agentur | Nein – sofern fehlende Angaben tatsächlich geprüft werden |
| 3 Plus-Menü | **V4** | **4,45** | 5/6 | 4/6 | Agentur, knapp | Nein – Priorisierung des Fahrtstarts validieren |
| 4 Fahrten | **V2** | **3,85** | 5/6 | 3/6 | Agentur, deutlich | **Ja – unklare Integritätsaussage und bequeme Privatzuordnung ungeklärter Kilometer** |
| 5 Bericht | **V2** | **3,90** | 4/6 | 6/6 | Agentur | **Ja – unbelegte Steuerwirkung, widersprüchlicher Prüfstatus, unvollständiger Finanzamt-Export** |
| 6 Mehr | **V2** | **4,00** | 5/6 | 3/6 | Agentur, knapp | **Ja – absolute Aussagen zu Speicherung und Sicherung technisch nicht belegt** |
| 7 Gesamtbild | **V2** | **3,60** | 4/6 | 3/6 | Agentur | **Ja – Sammelbestätigung ohne ausreichende Vorschlagskennzeichnung** |

**Gesamtentscheidung für Runde 2: V4 / V5 / V4 / V2 / V2 / V2 / V2.**

Alle Favoriten erfüllen die formale Abstandsvorgabe. Die vier hohen Einwände sind vor einer Freigabe zu beseitigen.

Ich würde ausdrücklich **nicht** überall V2 bauen, nur weil diese Variante jeweils am ausführlichsten gestaltet ist. Gerade bei den drei häufigsten direkten Bedienhandlungen sind die reduzierten Alternativen stärker.

---

## Zusätzlich: Grundstil – Bewertung der fünf Varianten aus stile.jpg

[S] Alle fünf Grundstile zeigen weitgehend denselben Aufbau. Dadurch ist dieser Vergleich für die visuelle Entscheidung besonders nützlich. Gleichzeitig erben alle fünf die Schwächen der Sammelbestätigung und der sehr kleinen Diagrammlegende.

[E] Die A–F-Bewertungen beziehen sich hier auf den tatsächlich abgebildeten Startentwurf im jeweiligen Stil. A und F berücksichtigen auch sichtbare Auswirkungen der Schriftwahl auf Umbrüche und abgeschnittene Inhalte.

### Bewertung

| Rang | Grundstil | A | B | C | D | E | F | Summe | Visueller Abstand zu V1 |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| **1** | **Straßenatlas** | **4** | **4** | **2** | **4** | **5** | **3** | **3,80** | Sehr hoch |
| **2** | **Wegweiser** | **4** | **3** | **2** | **4** | **5** | **3** | **3,60** | Mittel bis hoch |
| **3** | **Fahrzeugschein** | **3** | **4** | **2** | **4** | **4** | **2** | **3,25** | Hoch |
| **4** | **Kassenbuch** | **3** | **3** | **2** | **4** | **4** | **2** | **3,05** | Hoch |
| **5** | **Leitplanke** | **3** | **2** | **2** | **4** | **4** | **2** | **2,85** | Sehr hoch |

### Einzelurteil

| Grundstil | Was überzeugt | Was nicht überzeugt |
|---|---|---|
| **Wegweiser** | Sehr passende Verkehrsmetapher, kräftiges Schild, starke gelbe Frist, gute Platzökonomie, eigenständige Typografie | Blaue Grundwelt dem Vergleichsprodukt ähnlich; zu kleine Condensed-Beschriftungen; hohe Informationsdichte |
| **Kassenbuch** | Seriöser, buchhalterischer Charakter; markantes Schriftbild; deutliche Distanz zu einer typischen Mobilitäts-App | Wirkt stärker nach Rechnungswesen als nach schneller Fahrtenerfassung; breite Schrift führt sichtbar zu Abkürzungen |
| **Fahrzeugschein** | Ruhig, sachlich, gute Lesbarkeit wichtiger Inhalte, sehr glaubwürdige Dokumentenanmutung | Gedämpfte Farbwelt kann behördlich und schwer wirken; lange Ziele werden abgeschnitten; geringere Platzökonomie |
| **Leitplanke** | Sehr auffällige, unmittelbar verkehrsbezogene Farbwelt | Zu schmale, kleine Typografie; viele graue Flächen; orange Kopfzeile konkurriert mit wichtigen Fahrtdaten |
| **Straßenatlas** | Klarer Hell-Dunkel-Kontrast, eigenständige gelb-schwarze Identität, starke Trennung zwischen Marke und roter Frist, gut sichtbare Ziele | Rot kann zu alarmistisch werden; gelber Kopf beansprucht viel Aufmerksamkeit; Hauptaktion bricht bereits zweizeilig um |

### Lesbarkeit bei Sonne und kurzem Blick

[E] Meine Rangfolge für B allein:

1. **Straßenatlas / Fahrzeugschein**
2. **Wegweiser / Kassenbuch**
3. **Leitplanke**

Keiner erhält fünf Punkte. Die Diagrammlegenden, die kleinen Navigationsbeschriftungen und die Zusatzinformationen zu den Fahrten sind in allen fünf Entwürfen zu klein, um mich bei ungünstigem Licht zu überzeugen.

[S] Bei mehreren Varianten wird bereits der deutsche Beispielname „Ingolstadt, Brandl Metallbau“ abgeschnitten. Das ist ein konkretes Warnsignal für längere Ortsnamen und polnische Übersetzungen.

[G] Die Robustheit würde ich über dynamische Zeilenhöhen, skalierende Schriften, alternative Anordnungen für große Schriftgrößen und ausreichend große Bedienflächen lösen. Nicht durch noch stärkeres Zusammenstauchen der Schrift.

### Wirkt „Wegweiser“ wie Corporate-Blau?

**Ja, der Einwand ist teilweise berechtigt.**

Die Farbe `#1450A0` allein ist keine besondere Markenleistung. Ein sattes, seriöses Blau auf weißem oder hellgrauem Hintergrund findet sich in zahllosen Finanz-, Versicherungs-, Verwaltungs- und Mobilitätsprodukten. Auch die vorgelegte V1-Nachzeichnung arbeitet mit einer ähnlichen blauen Grundwirkung.

Allerdings muss man Farbe und vollständige Gestaltung auseinanderhalten:

| Bestandteil von Wegweiser | Urteil |
|---|---|
| Blau als alleinige Markenfarbe | Eher Corporate-Standard |
| Blau mit weißer Doppelkontur | Erkennbare Verkehrszeichenassoziation |
| Sofia Sans Extra Condensed in Überschriften | Eigenständig und passend |
| Gelbe Fristspalte | Sehr funktional und wiedererkennbar |
| Dunkle Aktionsfläche und Linienbuch | Deutlich weniger generisch |
| Gesamte Kombination | Eigenständiger als die Farbe vermuten lässt |

**Mein Urteil:** Wegweiser ist kein generisches Corporate-Design, aber es verwendet eine generische Corporate-Farbe. Seine Eigenständigkeit hängt stärker von Typografie, Konturen und Anordnung ab als die von Straßenatlas.

Das wird insbesondere dann riskant, wenn in der Umsetzung die Doppelkonturen, die charakteristische Typografie und die besonderen Buchzeilen zugunsten normaler iOS-Komponenten verschwinden. Dann bleibt möglicherweise hauptsächlich eine weitere blaue Fahrtenbuch-App übrig.

### Mein Platz-1-Grundstil: Straßenatlas

**Ich würde Straßenatlas in Runde 2 gegen einen überarbeiteten Wegweiser antreten lassen.** Wenn heute zwingend ein Stil gewählt werden muss, nehme ich Straßenatlas.

Dafür sprechen:

1. **Eigenständigkeit:** Die gelb-schwarze Grundwelt unterscheidet sich bereits auf den ersten Blick vom vorgelegten Marktführer.
2. **Lesbarkeit:** Die wichtigsten Ziele und Aktionen bleiben im Beispiel visuell gut auffindbar.
3. **Wiedererkennbarkeit:** Der Straßenbezug funktioniert ohne zusätzliche Autoillustrationen, Kartenbilder oder dekorative Symbole.
4. **Markenpotenzial:** Auch außerhalb des konkreten Bildschirms lässt sich daraus eine erkennbare Produktsprache für App-Symbol, Store-Screenshots und Kommunikation entwickeln.

Das bedeutet eine bewusste Abkehr von der bisherigen Regel „Umleitungsgelb nur für Fristen“. Bei Straßenatlas wäre Gelb Markenfarbe und Rot die sparsam eingesetzte Fristfarbe. Diese beiden Farbsysteme würde ich nicht vermischen.

Falls die bisherige Regel unverhandelbar ist, bleibt **Wegweiser die richtige Wahl innerhalb dieses Rahmens**.

### Abschließendes Designurteil

Die stärkste wirtschaftliche und gestalterische Positionierung von Wegbuch ist aus meiner Sicht weder „noch schneller automatisch erfasst“ noch „spart möglicherweise 2.140 €“.

Sie ist:

**Ein Fahrtenbuch, das mir verständlich zeigt, was noch offen ist, wo Kilometer fehlen und was nachträglich geändert wurde.**

Dafür liefern S1-V4, S4-V2 und S5-V2 bereits die richtigen gestalterischen Ansätze. Diese drei Bereiche würde ich zum Kern der Produktidentität machen. Die Steuerwerbung, die pauschale Sammelbestätigung und die dekorativen Sicherheitsversprechen würde ich konsequent zurücknehmen.
