# Soll-Konzept: Briefklar

Stand: 2026-11-28 (Runde 1) · Messlatte-Fassung: 1.1 · Punktzahl: 78 von 100 (genau 78,5, am Code gemessen, Testbriefe stehen aus) · **nicht nach Fassung 3.0 bewertet, gibt nichts frei** (siehe Abschnitt 0)

## Spitzenplan (30.12.2026)

**Hauptsache:** Brief fotografieren und sofort wissen, was bis wann zu tun ist.
**Signaturmoment:** Der Markerstrich läuft vom Fristsatz im eigenen Brieffoto um die Kurve und kommt als Datum wieder an (schon gebaut, 0,9 s, ruht bei „Bewegung reduzieren“).
**Gewolltes Gefühl:** ruhig und sicher.

| Seite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Start | der nächste Brief als Satz | Brief öffnen, ohne Briefe: fotografieren | Brief |
| Ergebnis/Brief | bis wann, was, von wem | ein Knopf passend zur Sache | erinnern, Daten, Kalender, Antwort |
| Briefe | offene nach Frist, erledigte | Brief öffnen | Brief |
| Hilfe | Was tun, wenn … und Beratung | Frage aufklappen | Beratungsstelle |
| Profil | Sprache, Land, Abo, Daten | Zeile wählen | Unterseite |

### Gefunden und behoben
- ✓ Fremder Kalender (Region Saudi-Arabien): Das Datum aus dem Brief wurde im Kalender des iPhones gelesen (`Letters.parseDay`). Jede Frist lag Jahrhunderte daneben.
- ✓ Gleiche Geräte: Fristen, Rechnung, Antwortbrief, Bezahlseite und beide Datumswähler zeigten islamische Daten, der Ankunftskalender islamische Tageszahlen.
- Tests: `Tests/KalenderTests.swift`.

### A-Regeln (Maßstab preisgekrönte Apps)
- K1 teilweise verletzt, **nicht behoben**: Echte Briefe werden sofort gespeichert (bewusst, nichts soll verloren gehen). Frist und Briefdatum sind änderbar, Absender, Betreff, Beträge und Nummern nicht (unsichere nur bestätigen).
- Alle anderen A-Regeln: im Quelltext kein Verstoß gefunden. K6 (App während der Auswertung beenden), T3, D3, D4 und D18 sind am Gerät noch nicht belegt.

### Mögliche Probleme
| Was | Vorbeugung | Prüfen |
|---|---|---|
| Frist falsch gelesen | Stelle wörtlich, „geschätzt“, „Datum stimmt“ | Testbriefe gegen die KI |
| Kein Netz, KI fällt aus | Meldung, nichts wird gezählt | Flugmodus beim Auswerten |
| Mitteilung abgelehnt | Seite sagt es offen | Erlaubnis ablehnen |
| Speicher voll | Ergebnis bleibt mit „Erneut versuchen“ | nur am Gerät |
| Rechtsberatung (Recht, Apple) | Hinweis unter jeder Erklärung, Beratungsstellen | vor dem Start rechtlich lesen lassen |

**Am Gerät prüfen:** Region Saudi-Arabien (Datum, Kalender, Mitteilung), größte Schrift, VoiceOver, Abbruch während der Auswertung.
**Nur Niels:** Sollen Absender, Beträge und Nummern von Hand änderbar werden (K1)? Name, Anschrift, E-Mail, rechtliche Prüfung.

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

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28)

**Vorlage-Apps:** Brief verstanden (ein Satz oben, Kurz/Genau, Betrugs-Check), Levamio und Amtwise (Frist mit Zitat und
Rechenweg, Schwärzen, zeigen was gesendet wird), Postklar (Angaben zum Kopieren, Rückfragen, Beispielbrief). Gegner im Alltag: ChatGPT.
**Hauptvorteil (Nr. 29):** Foto rein, in einem Satz wissen, was zu tun ist und bis wann, mit Frist, der man trauen kann.

| Übernommen von | Funktion oder Ablauf | Stand |
|---|---|---|
| Brief verstanden | Das Wichtigste in einem Satz ganz oben, „Wenn du nichts tust“, Kurz/Genau | gebaut (Runde 3) |
| Levamio, Amtwise | Frist mit wörtlicher Stelle, Rechenweg, Ankunftstag, Feiertage, Kalender | gebaut |
| Postklar | Betrag, IBAN, Aktenzeichen zum Antippen und Kopieren | gebaut |
| Brief verstanden | Betrugs-Hinweise (KI plus eigene IBAN-Prüfung), nie als Urteil | gebaut |
| Letterbe | Vorlesen | gebaut (Runde 3) |
| LetterGuard | Erklärung in der eigenen Sprache | gebaut (10 Sprachen) |
| Levamio | Antwort als druckbarer Brief mit Absender und Aktenzeichen, PDF | gebaut |
| DocuWhale | Ablage mit Fristenliste und dringendstem Brief oben | gebaut |
| Postklar | Rückfragen zum Brief zum Antippen | fehlt, Kernwunsch Textfrage |
| Amtwise | Name, Adresse, Nummern vor dem Senden abdecken, zeigen was gesendet wird | fehlt, Kernwunsch Schwärzen |
| Brief verstanden | PDF und Bildschirmfoto statt Kamera | fehlt, Kernwunsch Import |
| Postklar | Beispielbrief zum Ausprobieren | gebaut (Beispiel im Ablauf) |

**Abdeckung:** 8 von 11 Zeilen gebaut (73 %). Größte Lücken: Rückfragen zum Brief, Angaben vor dem Senden abdecken, PDF und Bildschirmfoto statt Kamera (alle drei warten auf den Kern).

**Weggelassene Nachteile:** Guthaben verfällt bei Fehler (KlarBrief), Anmeldung nötig (MeinAmt), Post auf fremden Rechnern
(E-Mail-Weiterleitung), geratene Frist als sicher, frei erfundene Antwortbriefe, Wochenabo.
**Eigenes obendrauf:** geprüfte Antwort-Bausteine, Beratungsstellen mit Stand, Frist auf dem Gerät gerechnet.

## 0. Fassung 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

Alle Punktzahlen unten sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei. Code-Stand dieser Fassung:
Zweig `claude/project-thread-sdktc6` nach Runde 1 (Frist auf dem Gerät).

### Freigabetest
- **Erkennbar:** Absender, Betreff, Datum des Schreibens, Beträge, Aktenzeichen, wörtliche Fristsätze, Rechtsbehelfsbelehrung.
  **Nicht erkennbar:** wann der Brief wirklich ankam (Zustellung), ob schon bezahlt oder widersprochen wurde, Rückseiten
  und fehlende Seiten, ob das Schreiben echt ist.
- **Schluss:** Die App darf erklären, was der Brief will, die Frist-Regel **wörtlich zitieren** und das Fristende **auf dem
  Gerät** aus Ankunftstag und Zeitraum rechnen. Sie darf **nie** ein Fristende als sicher zeigen, wenn der Ankunftstag
  nur angenommen ist, und keine Rechtsberatung („Sie müssen nicht zahlen“) geben.
- **Sperrfehler:** (1) Fristende zu spät angezeigt (Nutzer verpasst Frist). (2) „Keine Frist“, obwohl der Brief eine
  hat. (3) Mahnung oder Bescheid als harmlos eingestuft. (4) Betrag oder Aktenzeichen falsch übernommen, ohne Hinweis.
- **Zielwert:** auf dem verdeckten Freigabesatz (mindestens 20 Briefe, Antworten von Menschen festgelegt) 100 % der
  Fristen gefunden oder als „nicht sicher, bitte Brief prüfen“ gemeldet, 0 zu späte Fristenden, mindestens 90 %
  richtige Art des Briefs. „Nicht beurteilbar“ bei unlesbarer Seite zählt als richtig.

### Anspruch und stärkste Alternative
**Anspruch:** Wer einen Brief von Amt, Kasse oder Inkasso nicht versteht, weiß nach einem Foto, was verlangt wird und
bis wann, mit **auf dem Gerät gerechneter** Frist und zitierter Fundstelle, und kann eine passende Antwort als Brief
ausdrucken, ohne mehr Fristfehler als beim eigenen Lesen.
**Stärkste Alternative:** ChatGPT mit Foto (gratis, aber Frist geraten, kein Ankunftstag, kein Brief zum Ausdrucken),
dazu kostenlose Musterbriefe (Verbraucherzentrale) und Beratungsstellen. Bei Nicht-Muttersprachlern: Bekannte, die übersetzen.

### Bedarfsblatt (Annahmen, bis echte Zahlen da sind)
| Frage | Annahme | Prüfen durch |
|---|---|---|
| Wer zahlt wofür? | Menschen mit wenig Deutsch, Ältere, Überforderte; für Sicherheit bei Fristen und eine fertige Antwort | Test-Umfrage, nach Freigabe von Niels |
| Wie oft? | 1 bis 4 wichtige Briefe im Monat, in Stoßzeiten mehr | Nutzungszahlen in TestFlight |
| Heutige Alternative und Kosten | Beratungsstelle (gratis, Wartezeit), Anwalt (ab ca. 50 € Erstberatung), Bekannte | Preise der Beratung, Stand 11/2026 |
| Bezahlform | Abo Monat 5,99 € oder Jahr 34,99 €; Einzelkauf pro Brief als Alternative prüfen | Vergleich nach erstem Test |
| Zurückstellen, wenn | Fristen-Zielwert nach 3 Runden nicht erreicht, oder kaum Zahlungsbereitschaft | Entscheidung Niels |

### Tabellen
| Tabelle | Quelle | Nutzungsrecht | Geltung | Stand | Ablauf |
|---|---|---|---|---|---|
| Zugangsvermutung (`Deadlines.swift`) | DE: § 41 Abs. 2 VwVfG, § 122 Abs. 2 AO (4. Tag seit 2025); AT/CH: 3 Tage als vorsichtige Annahme | Gesetzestext, frei | DE belastbar, AT/CH nur Annahme mit Hinweis | 11/2026 | 11/2027 |
| Fristende an Wochenende und Feiertag (`Deadlines.swift`, `Holidays`) | § 193 BGB, § 31 Abs. 3 VwVfG, AT § 33 AVG, CH Art. 78 OR; Feiertage der Länder | Gesetzestext, frei | DE, AT, CH; nur landesweite Feiertage (CH nur 1. August), regionale nicht, damit nie ein zu spätes Ende erscheint | 11/2026 | 11/2027 |
| Beratungsstellen (`Letters.swift`) | Webseiten der Stellen | nur Name und Link | DE, AT, CH | 11/2026 | 05/2027 |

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
| P2 | Frist als Datum mit Kalender-Eintrag und Erinnerung; bei unklarer Frist „bitte im Brief prüfen“ und die Stelle zeigen | Frist groß, Knopf „In den Kalender“, Erinnerung, Zitat der Stelle aus dem Brief | erfüllt (Runde 1). Frist groß mit Countdown und Erinnerung, Knopf „In den Kalender“ (`CalendarSheet`, ohne Kalender-Zugriff), die Stelle aus dem Brief wörtlich (`deadline.quote`) |
| P3 | Antwortentwurf in richtiger Briefform (Absender, Aktenzeichen, Betreff) zum Kopieren, Drucken oder als PDF | Knopf erzeugt ein druckbares Blatt | erfüllt (Runde 1). „Als Brief schreiben (PDF)“: Absender einmal eintragen, Empfänger, Ort und Datum, Betreff mit Zeichen, Text bearbeitbar, PDF teilen oder drucken (`WriterViews.swift`, `Reply.swift`) |
| P4 | Mehrseitige Briefe | Bis zu vier Seiten in einer Auswertung | erfüllt. `Recipe.swift` (`extraShots`) |
| P5 | Rückfragen zum Brief | Nach dem Ergebnis eine Frage stellen und eine Antwort bekommen | offen. Nur ein freies Feld vor dem Foto |
| P6 | Erster Brief gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zur Erklärung | erfüllt. 3 Gratis-Briefe, direkt zur Kamera (`Recipe.swift`); „kein Brief erkannt“ zählt nicht |
| P7 | „Keine Rechtsberatung“ und Beratungsstellen, wenn es ernst wird | Hinweis unter jeder Erklärung; bei Gericht, Kündigung, hohen Beträgen erscheinen passende Stellen | erfüllt. `legal.note`, `AdviceCenters` in `Letters.swift`, Foto `Briefklar-5-hilfe.jpg` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Datenschutz-Versprechen vor dem ersten Foto in einem Satz, dazu Schwärzen von Name, Adresse und Nummern vor dem Senden | Satz vor der Kamera; Schwärzen-Werkzeug | teilweise. Satz in der Begrüßung (Foto `Briefklar-1-begruessung.jpg`). Kein Schwärzen, keine ausdrückliche Zustimmung |
| V2 | Brief-Ablage auf dem Gerät mit Fristenliste über alle Briefe | Start zeigt den dringendsten Brief, Liste nach Frist sortiert | erfüllt. Fotos `Briefklar-3-start.jpg`, `Briefklar-4-briefe.jpg` |
| V3 | Geprüfte Textbausteine je Brieftyp (Widerspruch, Fristverlängerung, Ratenzahlung, Unterlagen nachreichen) | Die Antwort kommt aus festen, geprüften Vorlagen in der App; die KI füllt nur die Lücken | erfüllt (Runde 1). Feste Vorlagen in der App: Widerspruch, Fristverlängerung, Ratenzahlung, Unterlagen nachreichen; eingesetzt werden nur Briefdatum, Zeichen, Betrag (`ReplyTemplates`, Test). KI-Entwurf bleibt als eine Wahl |
| V4 | Erklärung in der eigenen Sprache | Sprachwahl im Fragebogen und im Profil | erfüllt. Foto `Briefklar-1-sprache.jpg`, 10 Sprachen in `Letters.swift` |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Als Rechtsberatung auftreten, Erfolgsaussichten nennen | Texte und KI-Anweisung | erfüllt. KI-Anweisung verbietet es, Hinweis in Ergebnis, Profil, Hilfe |
| F2 | Eine Frist sicher nennen, die die KI nur geraten hat | Testbrief mit „innerhalb eines Monats“: Frist klar als geschätzt, Rechnung nachvollziehbar, Nutzer bestätigt das Zugangsdatum | erfüllt (Runde 1). Die KI liefert nur Zeitraum, Beginn und Zitat; die App fragt „Wann kam der Brief an?“ und rechnet nach fester Regel (4 Tage DE, Wochenende → Montag, Stand 11/2026) mit sichtbarer Rechnung (`Deadlines.swift`, Tests) |
| F3 | Briefe auf Servern speichern | Proxy und Anbieter speichern nichts | erfüllt (laut Code). `store: false` in `proxy/src/providers/openai.ts`, Ablage nur auf dem Gerät |
| F4 | Harte Schranke vor dem ersten erklärten Brief | Rundgang | erfüllt. Siehe P6 |
| F5 | Wochenabo; Angst als Verkaufsargument | Bezahlseite ohne Wochenpreis, sachliche Überschrift | erfüllt (Runde 1). Wochenabo entfernt, Überschrift sachlich „Briefklar Premium“ |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **24,8** (26 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **17,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **36,25** (16 Punkte, je 2,5; erfüllt 14, teilweise 1, offen 1)
- **Summe: 78,5.** Grundniveau 70 erreicht, Einreichen ab 85. Nur am Code gemessen.
- Offene Pflichtpunkte: P5 offen (braucht den Text-Modus im Kern).

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A20, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten direkt zur Kamera (`entry: .straightToScan`), 3 Gratis-Briefe; Bezahlseite erst danach (`ScanFlow.swift`) |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Zeitleiste „Tag 7: Abo startet“, Schließen oben links, Wiederherstellen. Kein Abbuchungstag als Datum. Auf dem Foto `Briefklar-7-bezahlseite.jpg` sind keine Preise zu sehen (Abos im Simulator nicht geladen) |
| A4 ⛔ Preis ehrlich | teilweise | Wochenabo entfernt (Runde 1). Offen im Kern: Jahreszeile „nur … pro Woche“ ohne Testphase |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ nur bei aktivem Abo, keine Erklärung (Foto `Briefklar-6-profil.jpg`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Nur „Frist ist geschätzt“. Keine Stufe „sicher / unsicher“ für Absender, Beträge, Frist |
| A8 Begründung je Aussage | erfüllt | Rechnung der Frist steht sichtbar da (z. B. „Angekommen 24. Nov. + 1 Monat = 24. Dez.“), dazu die zitierte Stelle |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Wird gespeichert, wenn man „In meine Briefe übernehmen“ tippt. Stabilität nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Das sieht nicht nach einem Brief aus“ mit Tipp, zählt nicht. Unscharfe oder halbe Seiten nicht geprüft |
| A11 Ergänzen und korrigieren | erfüllt | Ankunftstag eingeben, Frist ändern, Antwort im Brief-Editor bearbeiten, Notizen |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Frist rechnet das Gerät; ohne Frist kein „Meist reicht es, den Brief aufzuheben“ mehr. Fallen-Briefe noch nicht geprüft |
| A13 Quelle und Stand | erfüllt | Fristregel mit Stand 11/2026 und Hinweis auf Feiertage; Beratungsstellen mit „geprüft: 11/2026“ |
| A14 Konkreter nächster Schritt | erfüllt | Frist als Datum, Betrag, Fahrplan mit Schritten (Fotos 3 und 4-ergebnis) |
| A15 Verlauf und Erinnerung | erfüllt | Ablage offen/erledigt, Erinnerungen vor der Frist |
| A16 Mehr als ChatGPT | erfüllt | Frist auf dem Gerät gerechnet, feste Vorlagen, Brief als PDF, Kalender, Erinnerungen, Beratungsstellen: das kann ChatGPT so nicht |
| A17 Datenschutz-Satz, Export frei | teilweise | Satz in der Begrüßung. Antwort lässt sich frei teilen; die Ablage selbst lässt sich nicht exportieren |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm. Bei Briefen mit Steuer- und Gesundheitsdaten besonders wichtig. Datenschutzseite nennt den Dienst (`docs/briefklar/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen (Sprache, Land), beide gehen in die Auswertung |
| A19 ⛔ Technik sauber | teilweise | Hell, dunkel, DE und EN vorhanden. Kein Stufe-1-Bericht, große Schrift ungeprüft. Sichtbar: Titel abgeschnitten („Einladung zum Ter…“, „Nebenkostenabrec…“, Fotos 3 und 4-briefe); Text läuft unter den Knopf (Foto 4-ergebnis) |
| A20 ⛔ Eigenständig, Schutz | teilweise | Eigener Nutzen klar, Hinweise vorhanden. Aber Briefklar fehlt in `docs/VARIANTEN.md`, und die Prüfung zum Rechtsdienstleistungsgesetz ist laut `APP.md` noch offen |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 Foto, deutsches Fachwissen und fertiges Schriftstück | erfüllt | Foto, Fristregeln und fertiger Brief als PDF |
| B6.2 Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ | erfüllt | Fristregel fest in der App mit Stand, Rechnung sichtbar, „Datum stimmt“ zum Bestätigen |
| B6.3 Fristen auf dem Gerät rechnen | erfüllt | `DeadlineRules.end` rechnet Zeitraum und Wochenende auf dem Gerät |
| B6.4 Tägliche Gratis-Auswertungen statt harter Schranke | teilweise | 3 Gratis-Briefe insgesamt, danach Schranke |

## 7. Nächste Runde: die wirksamsten Änderungen

In der App:
1. Testbriefe (Stufe 2): Steuerbescheid mit „ein Monat nach Bekanntgabe“, Rechnung mit festem Datum, Mahnung, Brief ohne Frist, Brief aus AT. Prüfen, ob `basis`, Zeitraum und Zitat stimmen (F2, A9, A12).
2. Rückfragen zum Brief, sobald der Kern Text ohne Foto kann (P5).
3. Sicherheitsstufe je Angabe (Absender, Betrag, Frist) und Feiertage je Land in der Fristregel (A7, B6.2).
4. Ablage als Ganzes exportieren (A17); Bildschirmfotos und Rundgang mit Ankunftstag, Brief-Editor, große Schrift (A19).

Wunsch an den Kern (gemeldet):
5. Schwärzen-Werkzeug (V1), Text-Rückfrage (P5). Weiter offen: Zustimmung vor dem ersten Foto, Abbuchungstag als Datum, „so kündigst du“, Preis früh (A2, A3, A6, A21).

Für Niels (rechtlich, vor dem Einreichen): Vorlagen und Fristregel einmal kurz prüfen lassen (Rechtsdienstleistungsgesetz, A20).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 57,9 | Erste Messung, noch nichts geändert |
| 1 | 2026-11-28 | 78,5 | Frist auf dem Gerät gerechnet mit Ankunftstag und sichtbarer Rechnung, zitierte Stelle, Kalender-Eintrag, Antwort als Brief-PDF mit festen Vorlagen, vorsichtiger Text ohne Frist, Stand der Beratungsstellen, kein Wochenabo |
| 2 | 2026-11-28 | nicht nach 3.0 bewertet | Landesweite Feiertage in der Frist (DE, AT, CH), Warnzeichen für gefälschte Briefe mit IBAN-Prüfung auf dem Gerät, Messlatte-3.0-Abschnitte. Bau und Tests grün am Stand `191341c` (CI-Lauf 46178424965) |
| 3 | 2026-11-30 | – | Nach Urteil Briefklar 1 (Claude statt Astra): Frist bleibt offen („voraussichtlich“, grau, gestrichelt) bis „Datum stimmt“, in Ergebnis, Start, Liste, Kalender und Mitteilung (Test, Nr. 37); Zahlung und Einspruch als getrennte Fristen mit eigener Stelle und Rechnung; ohne wörtliche Stelle „Frist im Brief nicht gefunden“ statt Zahl (Test, Nr. 38); der eine Satz ganz oben; Rechenweg „… = 27. Dez. 2026. Das fiel auf Sonntag, deshalb gilt Montag, 28. Dez. 2026.“; Beispieldaten auf allen Bildschirmen gleich; unsicher gelesene Beträge und Nummern „bitte am Brief prüfen“, erst nach „Stimmt“ kopierbar; Begrüßung mit erfundenem Beispielbrief (beispielbrief.py) und einem Datenschutz-Satz; Stempelviolett und Frist als Aktenstempel; unter der Frist „In den Kalender“ und „Antwort vorbereiten“; Start ohne Zähler, „4 Schritte offen“; Belege für Schwärzen mit Vorschau „So geht es hinaus“ und Nachfragen mit drei Vorschlägen; Kamera-Text ohne „Foto bleibt auf deinem iPhone“. KI-Anweisung: weitere Fristen, keine umschriebene Stelle, unsicher gelesene Werte markieren. |
| 4 | 2026-12-22 | – | Funktionsprüfung und Umbau: Fristsatz per Texterkennung im Foto markiert, Linie zum Datum auf dem Abriss; Erinnerungen erst nach dem Ja und nie in der Vergangenheit; keine Frist mehr aus einem geratenen KI-Datum; unklare Fristen heißen „Frist unklar“; echte Briefe sofort gespeichert, Rückfragen und Entwürfe bleiben; PDFs öffnen; 8 Sprachen; ruhige Listen statt Kästen. Belege in `Tests/UmbauTests.swift`. Offen: Testbriefe gegen die KI, Gerät. |
| 5 | 2026-12-24 | – | Eigene Handschrift: Blatt mit angestrichenem Satz und gelochtem Abriss auf jeder Seite, Lochung statt Linien, Schrift Overpass, Start mit dem Satz aus dem Brief, ruhige Bezahlseite, neues App-Symbol. Fristen: geschätztes Datum bleibt stehen, Zeitraum wird im Satz gegengeprüft, förmliche Zustellung, Karfreitag und 24.12. in Österreich, Termine mit Uhrzeit. Löschen entfernt auch gezeigte Mitteilungen und die Sprachwahl. Sprache wechselt überall sofort. Belege in `Tests/Runde5Tests.swift`. Noch nicht gebaut. Offen: Testbriefe gegen die KI, Gerät. |
