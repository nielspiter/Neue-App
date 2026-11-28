# Soll-Konzept: Briefklar

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 58 von 100 (genau 57,9)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 50,7 von 100** (bisher: 58) · Teil A 21,9 (23 von 42) · Teil B 7,5 (3 von 8) · Eigenes Soll 21,2 (17 von 32)

Nicht voll erfüllte Sperrpunkte: A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Schwerste falsche Datenschutz-Aussage der ganzen Familie: „Alles bleibt auf deinem iPhone“ steht auf der Bezahlseite (Foto) und in der Begrüßung. Behördenbriefe enthalten Name, Anschrift, Steuer- und Gesundheitsdaten und gehen an die KI. A17 offen.
2. Die Frist ist das Herz der App, wird aber nicht auf dem Gerät berechnet (B6.3 offen). Gut im Foto: „Die Frist ist geschätzt“.
3. Bezahlseite ohne Preis; Wochenabo angelegt; drei eigene Soll-Punkte offen (P5, V3, F5).


Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Briefklar“. Dieser Abschnitt ist dünn:
Nutzerbewertungen zu Brief-Erklär-Apps konnten nicht geöffnet werden, er stützt sich auf Presseberichte.
Geprüft wurde nur am Code und an den neun Bildschirmfotos `docs/screenshots/Briefklar-*.jpg`. Es gab noch keinen
Rundgang im Simulator (Stufe 1) und keine Testbriefe gegen die KI (Stufe 2). Was nur so zu prüfen wäre, ist höchstens
„teilweise“.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von fünfzehn Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Briefklar.md`.
Kennzahl N5 heute: 6 von 10 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.
Abschnitt 2 unten ist überholt.

- **Neu aus dem Vergleich:** Seit Frühjahr 2026 gibt es im deutschen Store mindestens fünfzehn Apps mit unserer
  Idee (Brief verstanden, Postklar, Amtwise, Levamio, Dokko und andere), alle winzig (höchstens 11 Bewertungen).
  Eigene Sprache, Schwärzen und Fristen-Ablage bieten andere schon an: **Soll V1, V2 und V4 sind jetzt Pflicht,
  kein Vorsprung mehr.** Namen „KlarBrief“, „Postklar“, „KlarBlick“ liegen nah an unserem: Namensprüfung nötig.
- **Übernehmen (Muss):** Angaben vor dem Senden abdecken und zeigen, was gesendet wird; Frist mit Zitat, Rechenweg
  und Frage nach dem Ankunftstag; Antwort als druckbares Blatt; Rückfragen zum Antippen.
- **Übernehmen (Kür):** ein Satz ganz oben („Du musst bis … etwas tun“) und Schalter „Kurz / Genau“; Betrag, IBAN,
  Aktenzeichen zum Kopieren; Betrugs-Check mit fester Warnzeichen-Liste; Beispielbrief; PDF und Bildschirmfoto;
  Vorlesen.
- **Vorsprung, den keiner hat:** geprüfte Textbausteine (Soll V3, jetzt wichtigster Baustein); Beratungsstellen,
  wenn es ernst wird; Frist, der man trauen kann.
- **Weglassen:** Brief per Post verschicken, Weiterleitungs-Adresse, Formular-Hilfe, mehrere Preisstufen, Wochenabo,
  Angst-Überschrift auf der Bezahlseite.

## 1. Für wen und wofür (ein Satz)

Für Menschen in Deutschland und Österreich, die Post vom Amt, von der Versicherung oder vom Vermieter stresst
(besonders wer noch Deutsch lernt oder schwer liest): Brief fotografieren, verstehen, die Frist sicher im Blick
haben und eine fertige Antwort bekommen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| ChatGPT, Claude, Gemini direkt | Erklärt jeden Brief, entwirft Antworten, ist oft schon da und bezahlt | Kein Fristenkalender, keine Erinnerung, keine Briefform; Ergebnis hängt von der Frage ab; Unsicherheit beim Datenschutz |
| Totoy (vorläufig: nur Presse, weder Preis noch Bewertungen gefunden) | Foto vom Dokument, einfache Erklärung in 18 Sprachen, Rückfragen im Chat | Schwerpunkt Übersetzen; Fristen und Antwortbrief in den Berichten nicht erwähnt |
| Brief-Schreib-Apps wie Lazy Mail, EasyLetter (vorläufig: nur Suchtreffer) | Antwortbrief in Normform, teils Postversand | Erklären den eingehenden Brief nicht |

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Feste Ergebnis-Karte: wer schreibt, was wollen sie, was muss ich tun, bis wann, was passiert sonst | Ergebnis zeigt diese fünf Dinge immer in gleicher Reihenfolge | erfüllt. `LetterResultView.swift`, Foto `Briefklar-4-ergebnis.jpg` |
| P2 | Frist als Datum mit Kalender-Eintrag und Erinnerung; bei unklarer Frist „bitte im Brief prüfen“ und die Stelle zeigen | Frist groß, Knopf „In den Kalender“, Erinnerung, Zitat der Stelle aus dem Brief | teilweise. Datum groß, Countdown, Erinnerung 3 Tage vorher und am Tag (`Letters.swift`), Hinweis „geschätzt“, Frist änderbar. Es fehlen Kalender-Eintrag und die zitierte Stelle |
| P3 | Antwortentwurf in richtiger Briefform (Absender, Aktenzeichen, Betreff) zum Kopieren, Drucken oder als PDF | Knopf erzeugt ein druckbares Blatt | teilweise. Text mit Betreff und Platzhaltern zum Kopieren und Teilen (`LetterParts.swift` Zeilen 240 bis 248). Keine Briefform, kein PDF, kein Drucken, kein Bearbeiten in der App |
| P4 | Mehrseitige Briefe | Bis zu vier Seiten in einer Auswertung | erfüllt. `Recipe.swift` (`extraShots`) |
| P5 | Rückfragen zum Brief | Nach dem Ergebnis eine Frage stellen und eine Antwort bekommen | offen. Nur ein freies Feld vor dem Foto |
| P6 | Erster Brief gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zur Erklärung | erfüllt. 3 Gratis-Briefe, direkt zur Kamera (`Recipe.swift`); „kein Brief erkannt“ zählt nicht |
| P7 | „Keine Rechtsberatung“ und Beratungsstellen, wenn es ernst wird | Hinweis unter jeder Erklärung; bei Gericht, Kündigung, hohen Beträgen erscheinen passende Stellen | erfüllt. `legal.note`, `AdviceCenters` in `Letters.swift`, Foto `Briefklar-5-hilfe.jpg` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Datenschutz-Versprechen vor dem ersten Foto in einem Satz, dazu Schwärzen von Name, Adresse und Nummern vor dem Senden | Satz vor der Kamera; Schwärzen-Werkzeug | teilweise. Satz in der Begrüßung (Foto `Briefklar-1-begruessung.jpg`). Kein Schwärzen, keine ausdrückliche Zustimmung |
| V2 | Brief-Ablage auf dem Gerät mit Fristenliste über alle Briefe | Start zeigt den dringendsten Brief, Liste nach Frist sortiert | erfüllt. Fotos `Briefklar-3-start.jpg`, `Briefklar-4-briefe.jpg` |
| V3 | Geprüfte Textbausteine je Brieftyp (Widerspruch, Fristverlängerung, Ratenzahlung, Unterlagen nachreichen) | Die Antwort kommt aus festen, geprüften Vorlagen in der App; die KI füllt nur die Lücken | offen. Die ganze Antwort schreibt die KI (`proxy/src/recipes/letter.ts`) |
| V4 | Erklärung in der eigenen Sprache | Sprachwahl im Fragebogen und im Profil | erfüllt. Foto `Briefklar-1-sprache.jpg`, 10 Sprachen in `Letters.swift` |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Als Rechtsberatung auftreten, Erfolgsaussichten nennen | Texte und KI-Anweisung | erfüllt. KI-Anweisung verbietet es, Hinweis in Ergebnis, Profil, Hilfe |
| F2 | Eine Frist sicher nennen, die die KI nur geraten hat | Testbrief mit „innerhalb eines Monats“: Frist klar als geschätzt, Rechnung nachvollziehbar, Nutzer bestätigt das Zugangsdatum | teilweise. „Geschätzt“ wird markiert. Aber die KI rechnet das Datum selbst aus, und ob es als geschätzt gilt, entscheidet auch die KI. Der Text „Keine Frist gefunden. Meist reicht es, den Brief aufzuheben“ kann falsch beruhigen |
| F3 | Briefe auf Servern speichern | Proxy und Anbieter speichern nichts | erfüllt (laut Code). `store: false` in `proxy/src/providers/openai.ts`, Ablage nur auf dem Gerät |
| F4 | Harte Schranke vor dem ersten erklärten Brief | Rundgang | erfüllt. Siehe P6 |
| F5 | Wochenabo; Angst als Verkaufsargument | Bezahlseite ohne Wochenpreis, sachliche Überschrift | offen. Wochenabo ist eingerichtet (`briefklar.premium.weekly`); Überschrift „Keine Angst mehr vor dem Briefkasten“ |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **22,9** (24 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **7,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **27,5** (16 Punkte, je 2,5; erfüllt 9, teilweise 4, offen 3)
- **Summe: 57,9.** Ziel Grundniveau 70, Einreichen ab 85.
- Offene Pflichtpunkte: P5 offen; P2, P3 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A20, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten direkt zur Kamera (`entry: .straightToScan`), 3 Gratis-Briefe; Bezahlseite erst danach (`ScanFlow.swift`) |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Zeitleiste „Tag 7: Abo startet“, Schließen oben links, Wiederherstellen. Kein Abbuchungstag als Datum. Auf dem Foto `Briefklar-7-bezahlseite.jpg` sind keine Preise zu sehen (Abos im Simulator nicht geladen) |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo vorausgewählt, kein zweites Angebot. Aber Wochenabo wird angeboten, und ohne Testphase zeigt die Jahreszeile „nur … pro Woche“. Am Foto nicht prüfbar |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ nur bei aktivem Abo, keine Erklärung (Foto `Briefklar-6-profil.jpg`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Nur „Frist ist geschätzt“. Keine Stufe „sicher / unsicher“ für Absender, Beträge, Frist |
| A8 Begründung je Aussage | teilweise | Die wichtigsten Punkte nennen Gründe; wie die Frist berechnet wurde, steht auf dem Foto nicht |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Wird gespeichert, wenn man „In meine Briefe übernehmen“ tippt. Stabilität nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Das sieht nicht nach einem Brief aus“ mit Tipp, zählt nicht. Unscharfe oder halbe Seiten nicht geprüft |
| A11 Ergänzen und korrigieren | teilweise | Frist änderbar, Notizen, Datum vom Umschlag vor dem Foto. Kein Neu-Auswerten, Antwort nicht bearbeitbar |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Gute Hinweise. Aber die Frist rechnet die KI (siehe F2), und „Keine Frist gefunden. Meist reicht es, den Brief aufzuheben“ macht aus „nichts gefunden“ fast ein „sicher“. Fallen-Briefe nicht geprüft |
| A13 Quelle und Stand | teilweise | „Geschätzt“ ist gekennzeichnet. Beratungsstellen ohne Stand in der App; Fristregel ohne Quelle |
| A14 Konkreter nächster Schritt | erfüllt | Frist als Datum, Betrag, Fahrplan mit Schritten (Fotos 3 und 4-ergebnis) |
| A15 Verlauf und Erinnerung | erfüllt | Ablage offen/erledigt, Erinnerungen vor der Frist |
| A16 Mehr als ChatGPT | teilweise | Fristenliste, Countdown, Erinnerungen, feste Beratungsstellen laufen ohne KI. Aber Frist und Antwort kommen ganz von der KI, kein fertiges Dokument als PDF |
| A17 Datenschutz-Satz, Export frei | teilweise | Satz in der Begrüßung. Antwort lässt sich frei teilen; die Ablage selbst lässt sich nicht exportieren |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm. Bei Briefen mit Steuer- und Gesundheitsdaten besonders wichtig. Datenschutzseite nennt den Dienst (`docs/briefklar/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen (Sprache, Land), beide gehen in die Auswertung |
| A19 ⛔ Technik sauber | teilweise | Hell, dunkel, DE und EN vorhanden. Kein Stufe-1-Bericht, große Schrift ungeprüft. Sichtbar: Titel abgeschnitten („Einladung zum Ter…“, „Nebenkostenabrec…“, Fotos 3 und 4-briefe); Text läuft unter den Knopf (Foto 4-ergebnis) |
| A20 ⛔ Eigenständig, Schutz | teilweise | Eigener Nutzen klar, Hinweise vorhanden. Aber Briefklar fehlt in `docs/VARIANTEN.md`, und die Prüfung zum Rechtsdienstleistungsgesetz ist laut `APP.md` noch offen |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 Foto, deutsches Fachwissen und fertiges Schriftstück | teilweise | Antwortentwurf vorhanden, aber nur als KI-Text ohne Briefform; Fachwissen fest nur bei den Beratungsstellen |
| B6.2 Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ | teilweise | „Prüfe das Datum“ steht da. Die Fristregel (4 Tage Zugang, dann der Zeitraum) steht nur in der KI-Anweisung, ohne Stand |
| B6.3 Fristen auf dem Gerät rechnen | offen | Die KI rechnet das Fristdatum; das Gerät zählt nur die Tage bis dahin |
| B6.4 Tägliche Gratis-Auswertungen statt harter Schranke | teilweise | 3 Gratis-Briefe insgesamt, danach Schranke |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Frist auf dem Gerät rechnen: Die KI liefert nur Briefdatum, Zeitraum und die wörtliche Stelle; die App fragt „Wann kam der Brief an?“ und rechnet nach fester Regel mit Stand. Text bei „keine Frist“ vorsichtiger (B6.3, F2, A12, A7, A8, P2).
2. Antwort als richtiger Brief: feste, geprüfte Bausteine je Anlass, Absender einmal eintragen, in der App bearbeiten, als PDF teilen oder drucken (P3, V3, A16, B6.1).
3. Kalender-Eintrag für die Frist und Rückfragen zum Brief (P2, P5).
4. Abgeschnittene Titel beheben, Eintrag in `docs/VARIANTEN.md`, Stand der Beratungsstellen anzeigen (A19, A20, A13).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes und Schwärzen-Werkzeug in der Kamera (A21, V1). Außerdem: kein Wochenabo, Abbuchungstag als Datum, „so kündigst du“ im Profil, Preis schon in der Begrüßung (A2, A3, A4, A6, F5).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 57,9 | Erste Messung, noch nichts geändert |
