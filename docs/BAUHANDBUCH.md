# Bauhandbuch: so wird jede App gebaut

Fassung 0.2 vom 4.12.2026 · geführt vom Strang „Apps zum Branchenführer optimieren“.

Auftrag des Inhabers (4.12.2026, dauerhaft): Jeder Schritt, der von ihm kommt, und jedes Ergebnis aus Anwendung, Test
oder Vergleich, bei dem sich eine Lösung als überlegen durchsetzt, kommt laufend in dieses Handbuch. Es deckt jede Art
von App ab, unterscheidet nach App-Art und ist in der Abfolge der Schritte wie in der Breite je App-Art genau.

Das Handbuch ist die Einstiegsseite. Einzelheiten stehen in den verlinkten Regelwerken und werden hier nicht
wiederholt. Bei Widerspruch gilt: Wort des Inhabers, dann `docs/MESSLATTE.md`, dann dieses Handbuch, dann der Rest.

Kennzeichen an jedem Punkt: **fest** (an einer App gemessen oder vom Inhaber entschieden), **vorläufig** (Annahme, noch
nicht bewiesen), **offen** (wartet auf Entscheidung oder Messung). Zahlen stehen nur mit Quelle.

---

## Teil A: Pflege des Handbuchs

### A1 Eintragsregel (gilt für jeden Strang, jede Runde)

In derselben Runde, in der es geschieht, wird eingetragen:

1. **Entscheidung des Inhabers**, die mehr als eine App betrifft: in Teil E (Regeln) oder in den betroffenen Schritt,
   mit Datum.
2. **Überlegener Befund**: Zwei oder mehr Wege wurden verglichen (Modelle, Werkzeuge, Abläufe, Gestaltungen) und einer
   ist nach Messung besser. Eintrag ins Register (Teil D) mit: Datum, was verglichen wurde, Ergebnis in Zahlen, Quelle
   (Datei oder Lauf), was dadurch ersetzt wird, für welche App-Arten es gilt.
3. **Fehler, der eine Runde oder Geld gekostet hat**: als Falle in den betroffenen Schritt („Fallen“).

Wer einträgt: App-Stränge melden den Befund mit Quelle an den führenden Strang, der ihn einträgt (ein Schreiber, damit
nichts überschrieben wird). Ein Befund ohne Quelle wird als **vorläufig** eingetragen oder gar nicht.

### A2 Wann das Handbuch als Ganzes überarbeitet wird

- nach jeder App, die „bereit zum Einreichen“ erreicht (Dauern je Schritt nachtragen, vorläufig zu fest oder streichen)
- nach Apples erster Prüfung jeder App (Teil C, Schritte 9 bis 11)
- nach den ersten Umsätzen (Schritte nach Wirkung auf Kauf und Bindung neu gewichten)
- Erwartung: nach drei Apps brauchbar, nach zehn ausgereift

### A3 Lesereihenfolge für einen neuen Strang oder einen zweiten Zugang

1. `CLAUDE.md` 2. diese Seite 3. `docs/LEHREN.md` 4. `docs/SCHLEIFE.md`, `docs/MESSLATTE.md`
5. `docs/design/PREMIUM_LEITFADEN.md`, `docs/design/VORBILDER.md` 6. `docs/NEUE_APP_HINZUFUEGEN.md`,
`docs/VARIANTEN.md`, `docs/PORTFOLIO.md` 7. `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`

Alles, was eine App braucht, steht im Repo. Das Gedächtnis eines Projekts ist Abkürzung, nie einzige Quelle.

---

## Teil B: App-Arten

Vor Schritt 1 wird die Art bestimmt. Eine App kann zwei Arten haben (zum Beispiel V und U).

| Art | Wann | Beispiele | Was anders läuft |
|---|---|---|---|
| **V** nach Vorbild | Es gibt einen Marktführer, dessen Umfang der Maßstab ist. | GainPlate (MacroFactor, Cal AI), Zutatenklar (Yuka, TagHalal), Fangbuch (Fishbrain) | Schritt 2 ist der Kern: Funktions- und Menükarte des Vorbilds. Darstellung, Namen und Abläufe eigenständig. |
| **U** Überschneidung | Eine eigene App derselben Familie ist schon gebaut. | Fundwert und Kartenwert (Familie Wiederwert), Bauchgefühl (Familie Zutatenklar) | Bausteine der Träger-App übernehmen, Schritte 4 bis 6 kürzer. Pflicht: eigener Nutzen und eigene Aufbau-Variante, sonst Apple 4.3. |
| **N** neu, anderer Kern-Typ | Die Kernleistung ist nicht „Foto rein, Einschätzung raus“. | Fahrtenbuch (Standort, Fahrt-Erkennung), Jagd-Karte (Karten), Getrennte Eltern (Teilen) | Zusätzliche Schritte 3a (Konzeptfragen) und 5a (Kern erweitern). Oft Fach- oder Rechtsprüfung und fremde Daten. Mehr Zeit des Inhabers. |
| **L** Länder-Start | Bewährte App in neuem Land mit eigener Sprache und örtlichen Daten. | noch keine | Nur Schritte 1 (Land), 4, 9, 10, 11, 12. Apple sieht dieselbe App. |

Aufwand je Art (Schätzung aus dem Portfolio-Plan vom 3.12., an GainPlate geeicht, noch an keiner zweiten App gemessen,
**vorläufig**): Art V oder U etwa 15 bis 20 Agenten-Tage, mit schmalem ersten Stand etwa 9; Art N etwa 26 bis 35.

---

## Teil C: Die Schritte

Schritte 1 bis 4 brauchen keinen Bau-Rechner und laufen für mehrere Apps gleichzeitig. Ab Schritt 5 gilt: nur so viele
Apps im Bau, wie Bau-Rechner und Kontingent ohne Stopp tragen.

### Schritt 1: Nische prüfen

- **Auslöser:** Idee aus `docs/NACHSCHUB.md`, dem Branchenreport oder vom Inhaber.
- **Tun:** Markt und Lücke je Land, vorhandene Angebote (auch Web und Android), Kosten für Daten, Rechte und Anpassung,
  Risiko bei Apple, grobe Kosten je Nutzer.
- **Ergebnis:** Eintrag in `docs/PORTFOLIO.md` mit Art (V, U, N, L), Träger-Familie, Urteil.
- **Abnahme:** Ja oder Nein des Inhabers im Durchlauf.
- **fest** Ranglisten-Unterschiede zu den USA sind nur ein Prüfanlass, kein Umsatzbeweis. Dollar-Prognosen werden nicht
  für die Auswahl benutzt (Gegenprüfung `docs/qualitaet/gegenlesen/branchenreport-methode-1.md`, 3.12.).
- **fest** Für die eigene App rückwärts rechnen: Wie viele Zahler braucht das Umsatzziel beim geplanten Preis, wie
  viele Neukunden im Monat bei erwarteter Kündigung?
- **Fallen:** Gratis-Angebot übersehen, das fast alles abdeckt (Jagd-Karte: Waidly, 4.12.). Regel des Inhabers
  verletzt, ohne es zu merken (Getrennte Eltern: Teilen geht nicht mit „nur lokal“).
- **Art N:** zusätzlich prüfen, ob Fachregeln oder Pflichten gelten (Fahrtenbuch: Finanzamt).

### Schritt 2: Konkurrenz erfassen

- **Tun:** Marktführer und zwei Mitbewerber aus öffentlichen Quellen: Store-Seite, Hilfeseiten, Bewertungen,
  Videos mit Mitschrift. Daraus Funktionskarte, Menükarte, Preise, Ärgernisse der Nutzer. Dann Abgleich: Was fehlt
  öffentlich? Nur das kommt auf die Filmliste für den Inhaber.
- **Ergebnis:** `/mnt/project-files/konkurrenz-erfassen/apps/<nr>-<app>.md`, Filmliste, `docs/branche/funktionen/<App>.md`.
- **fest** Ein vollständiges Video des Marktführers bringt mehr als jede Textrecherche (GainPlate, MacroFactor).
- **vorläufig** Öffentliche Quellen decken die Funktionen fast ganz, die Bildschirme etwa zur Hälfte; der Inhaber
  filmt nur die Lücken, etwa 5 statt 20 Minuten (Gegenprobe MacroFactor; an weiteren Apps noch zu bestätigen).
- **fest** Fremde Bildschirmfotos nur verschlüsselt im Repo und nicht an neue Anbieter. An Modell-Anbieter gehen nur
  öffentliche Videos, nie Aufnahmen des Inhabers.
- **Art U:** nur die Unterschiede zur Träger-App erfassen. **Art N:** jede Seite und jeden Ablauf, mehr Filmzeit.

### Schritt 3: Soll-Konzept

- **Tun:** nach `docs/SOLL_VORLAGE.md`: Zweck in einem Satz, Konkurrenz, Pflicht-Funktionen, drei eigene Akzente,
  Vermeiden-Liste, Datenblatt (was das Gerät verlässt), Menü-Aufbau nach dem Kaskaden-Prinzip (Messlatte Nr. 41).
- **Ergebnis:** `Apps/<Name>/SOLL.md`, gegengelesen vom zweiten Modell (`docs/qualitaet/gegenlesen/`).
- **fest** Maßstab ist der volle Umfang des Marktführers plus die besten Einzelideen plus eine eigene Alleinstellung.
- **offen** Schmaler erster Stand (Kernfunktion in Marktführer-Qualität, Rest als Update alle zwei Wochen) für alle
  Apps außer dem Kalorienzähler: liegt dem Inhaber im Durchlauf 6 vor. Bis zur Antwort so planen, dass die Kernfunktion
  zuerst einreichfähig wird, und den Rest getrennt halten.
- **fest** Pizza-Regel und Niels-Maßstab: Kernleistung verlässlich, der Wert liegt im Drumherum.
- **Art N, Schritt 3a Konzeptfragen:** Zielgruppe, passt ein Abo, geht „nur lokal“, welche Pflichtregeln. Als Karten
  mit Empfehlung in den Durchlauf.

### Schritt 4: Bezahlmodell und Tagesgrenze

- **fest** Wer nicht zahlt, verursacht nach dem Test keine KI-Kosten. Gratis bleibt nur, was nichts kostet.
- **fest** Tagesgrenze so, dass auch ein Vielnutzer im Jahresabo kein Minus macht: Kosten je Auswertung mal Grenze mal
  30 gegen den Netto-Erlös des Jahresabos je Monat (GainPlate: Test 5, Abo 8 Fotos am Tag).
- **fest** Wege ohne KI (Strichcode, Suche, Verlauf, eintippen) sind der größte Kostenhebel und der schnellste Weg für
  den Nutzer. Jede App braucht ihre Entsprechung.
- **fest** Ein Weg ohne KI, in dem der Nutzer tippt, braucht zwei Dinge: Der Entwurf bleibt beim Wegwischen erhalten,
  und ein Doppeltipp löst nichts doppelt aus. Sonst fallen Sperrpunkte 6 und 8 des Design-Leitfadens durch
  (Zutatenklar, „Zutaten eintippen“, 0b40b9ca).
- **vorläufig** Preis etwa 10 % unter dem wichtigsten Mitbewerber, Test 7 oder 14 Tage (`docs/PREISE.md`).
- **Abnahme:** Preis und Grenze bestätigt der Inhaber im Durchlauf.
- **Art N:** prüfen, ob ein Abo überhaupt passt (Einmalkauf, Saison, Paket).

### Schritt 5: Bauen

- **Tun:** nach `docs/NEUE_APP_HINZUFUEGEN.md`: Kern übernehmen (`CoreRoot`, `CoreServices`), Rezept und KI-Anweisung,
  app-eigene Seiten, eigene Aufbau-Variante nach `docs/VARIANTEN.md`, Texte DE und EN über `T()`.
- **fest** App-Stränge ändern den Kern nicht. Wünsche gehen gesammelt an den Strang, der den Kern führt, und werden
  einmal je Woche eingespielt. Kern nie zurücksetzen, nur den Sammelzweig einmischen.
- **fest** Bauen und Bildschirmfotos sind getrennte Läufe. `scripts/aktive_apps.txt` auf dem eigenen Zweig nennt nur
  die eigene App. Reine Text-Stände mit `[skip ci]`. Höchstens drei echte Bau-Läufe am Tag je Neben-App.
- **fest** Jede Tabelle mit Zahlen wird von einem Werkzeug aus einer benannten Quelldatei erzeugt (Quelle, Kennnummer,
  Datenstand je Zeile), nie getippt. Bis dahin bleibt die Funktion hinter einem Schalter aus. Jeder Agent wird bei der
  Rückgabe gefragt: „Welche Zahlen stammen nicht aus einer Datei?“ (GainPlate, 3.12.)
- **fest** Stammt eine Angabe aus keiner Quelle (eingetippt, die KI hat nichts gesagt), heißt die Grundlage „Herkunft
  unbekannt“, nie „laut KI vermutet“. Sonst behauptet die App eine Vermutung, die es nicht gab (Messlatte Nr. 38,
  Zutatenklar 0b40b9ca).
- **fest** Gleichbleibender Teil der KI-Anweisung wortgleich nach vorne, Wechselndes hinter das Bild (Zwischenspeicher).
- **fest** Jede Aktion nennt ihr Ziel, bestätigt mit dem konkreten Ergebnis und bietet den nächsten Schritt an.
- **fest** Schutz nach Wirkung, nicht nach Namen. Schutz-Ansichten filtern auch Vorschau, Widget, Export, Sicherung.
- **Fallen:** Name eines Geheimnisses in einer Anleitung weicht vom Namen im Ablauf ab (4.12.: `GEMINI_API_KEY` statt
  `GOOGLE_API_KEY`). Vor jeder Anleitung gegen die Workflow-Datei prüfen.
- **Fallen:** Der Schalter für Bildschirmfotos in der Commit-Nachricht filtert nach dem Anfang des Bild-Namens, nicht
  nach der App: „[fotos]“ oder „[fotos:6-,9-]“, nie „[fotos:<App-Name>]“; sonst passt kein Bild und ein Mac-Lauf ist
  verloren (Zutatenklar, 676da739). Ein Bau wird nur mit einer echten Änderung angestoßen; Leer-Commits und das
  Starten von Hand lehnt die Sicherheitsprüfung ab (3.12.). In Swift gilt bei `case ",", ";" where x:` das `where` nur
  für das letzte Muster.
- **Art U:** Bausteine der Träger-App wiederverwenden; was zwei Apps brauchen, gehört in den Kern.
- **Art N, Schritt 5a Kern erweitern:** neue Bausteine (Standort, Karte, Teilen) so in den Kern, dass spätere Apps sie
  mitnutzen. Vorher beim Kern-Strang anmelden.

### Schritt 6: Design

- **Tun:** `docs/design/PREMIUM_LEITFADEN.md`, Abnahme mit den 30 Fragen (Schwelle 26 Ja), eigener Farbakzent, eigener
  Aufbau, ein Signatur-Moment, Bewegungsregeln B-1 bis B-10.
- **fest** Jedes Rezept setzt von Anfang an `theme.system = .premium`, `surface: .filled`, Systemschrift, und benutzt
  nur `textRole` statt `theme.font`. Ohne das fällt die Abnahme durch: Zutatenklar am Code 10 Ja, 14 Nein, 6 offen
  (`docs/qualitaet/zutatenklar-leitfaden-30-fragen.md`, Zweig 0mjr95; 91 Stellen mit `theme.font`).
- **fest** Akzent- und Stufenfarben als Text je Ansicht (hell, dunkel) getrennt wählen; `onAccent` im Dunkeln dunkel,
  wenn der Akzent dort hell ist (Zutatenklar vorher etwa 2,7:1 und 2,9:1).
- **fest** Ruhig, Systemschrift, Farbe nur mit Bedeutung. Mittelweg aus drei bis fünf Vorbildern, nichts wirkt kopiert.
- **fest** Abgenommen wird an lückenlosen Bildfolgen echter Aufgaben mit demselben Datenbestand, nicht an einer
  Navigationskarte auf Papier.
- **fest** Nie erfundene Nutzerzahlen, Bewertungen oder Auszeichnungen (Messlatte Nr. 39).

### Schritt 7: KI-Messung

- **fest** Messen nur an Fällen mit bekannter Wahrheit. Drei getrennte Sätze: Einstellen, Wertung, verdeckt. An Wertung
  und verdeckt wird nie nachgestellt. Mindestens dreifach wiederholen.
- **fest** Vor jedem Modell-Test erst ein Aufruf je Modell und daraus die Kosten hochrechnen. Mehr als 1 Cent je Foto:
  Modell fliegt raus. Leere Antworten nie wiederholen, Kosten nie schätzen, sondern ablesen.
- **fest** Eine Messung zählt nur über den Weg, den die App später nimmt (Vermittler oder direkt).
- **fest** Schwachstellen liegen an den Rändern. Was kein Modell kann, bekommt in der App einen klaren Hinweis und einen
  schnellen Weg zur eigenen Eingabe, keine Rechen-Korrektur.
- **fest** Bezahlte Tests nur nach Gesamtplan mit festem Ende (GainPlate 15 €, weitere Apps 3 bis 5 €), Buch in
  `docs/RUNDEN.md`. An kostenlose Anbieter gehen nie Fotos echter Nutzer.
- **Art N ohne Foto-KI:** stattdessen Alltags-Test der Kernfunktion (eine echte Fahrt, die Karte draußen).

### Schritt 8: Prüfer und Gegenlesen

- **fest** Unabhängiger Prüfer legt Kriterien vor der Messung fest und friert sie ein. Nur sein Urteil zählt für die
  Freigabe. Ein zweites KI-Modell liest Konzepte und Bildschirmfotos gegen (`docs/qualitaet/gegenlesen/anfrage.txt`).
- **fest** Der verdeckte Fotosatz geht nie an App-Stränge.

### Schritt 9: Store-Auftritt

- **Tun:** `Apps/<Name>/STORE.md`: Texte DE und EN in Apples Grenzen, Bildschirmfotos, Datenschutz-Etikett,
  Altersfreigabe, Datenschutz- und Hilfeseite unter `docs/<app>/`.
- **fest** Die Datenschutzseite wird vor jedem Einreichen Satz für Satz gegen den Code geprüft, mit Datei und Zeile vom
  Bau-Strang (4.12.: Seite sagte „schreibt nichts in Health“, die App schrieb längst).
- **fest** Bildschirmfotos erst nach der endgültigen Namenswahl. Namen vor der Wahl im Store und auf Verwechslung
  prüfen (3.12.: Nutriscope verworfen).
- **offen** Angaben des Anbieters (Anschrift, Kontakt), EU-Händlerstatus: einmal für alle Apps durch den Inhaber.

### Schritt 10: Test am iPhone

- **fest** Was nur am echten Gerät prüfbar ist (Kauf, Widget, Kamera, Tiefensensor), früh als Schritt für den Inhaber
  einplanen. Prüfliste mitgeben. TestFlight und Proxy-Veröffentlichung je App nur mit seinem Ja.
- **vorläufig** Der Inhaber prüft jede Testfassung binnen 48 Stunden (Filmwoche, Durchlauf 6).

### Schritt 11: Freigabe und Einreichen

- **fest** Punktzahl und Freigabe sind getrennt. Eingereicht wird nur nach der Freigaberegel der Messlatte (Fassung 3.1
  Nr. 11) und mit dem Ja des Inhabers, je App (`docs/EINREICHEN.md`).
- **fest** Höchstens zwei Einreichungen je Woche, damit Apple keine Serie ähnlicher Apps sieht.
- **fest** Vor dem Einreichen Modellwahl mit Zahlen an den Inhaber. Kein Modellwechsel im Betrieb außer nach seiner
  Regel (mindestens gleich genau und höchstens halb so teuer, danach berichten).

### Schritt 12: Start und Pflege

- **vorläufig** Zahlen, Bewertungen und Abstürze beobachten, Updates im festen Takt (`docs/PRODUKTIONSSTRASSE.md`).
  Noch keine App ist gestartet; dieser Schritt wird nach dem ersten Start geschrieben.

---

## Teil D: Register der Befunde

Jede Zeile: was verglichen wurde, was sich durchgesetzt hat, Quelle. Neue Zeilen oben.

| Datum | Vergleich | Ergebnis | Gilt für | Quelle | Stand |
|---|---|---|---|---|---|
| 2026-12-04 | Durchlauf mit Listen gegen Karten mit allem in der Karte | Karten mit Kurzgrund, Link, Klick-Anleitung, Erledigungen im selben Durchlauf, Geld ohne Vorauswahl | alle | Vorgabe des Inhabers 4.12. | fest |
| 2026-12-03 | Nährwerte von Agenten getippt gegen erzeugt aus amtlicher Datenbank | erzeugt aus USDA mit Kennnummer je Zeile; getippte Werte wichen bei 10 von 28 Einträgen um mehr als 10 % ab | alle Apps mit Zahlentabellen | `/mnt/project-files/gainplate/quellen-pruefung-zahlen.md`, Bau-Strang 3.12. | fest |
| 2026-12-03 | Auswahl neuer Apps nach Dollar-Prognose gegen Ranglisten mit Stresstest | Ranglisten mit Stresstest; Prognosen nicht für die Auswahl | Schritt 1 | `docs/qualitaet/gegenlesen/branchenreport-methode-1.md` | fest |
| 2026-12-03 | Bau und Bildschirmfotos in einem Lauf gegen getrennt | getrennt: Bau 5 bis 18 Minuten statt 40 bis 55 | alle | Laufzeiten rszyxa 2. und 3.12. | fest |
| 2026-12-02 | Teures Modell (Astra) gegen Standard (Terra) für die Foto-Schätzung | Astra nicht genauer und etwa sechsmal so teuer; Terra bleibt | Foto-Apps | Modellvergleich 1.12., `gainplate/g15-fassung-c-lauf1.md` | fest |
| 2026-12-02 | Sieben Modelle auf denselben 20 Tellern | kein Modell schätzt kleine Portionen sauber; günstiges Google-Modell bei Kalorien gleich, bei Eiweiß schlechter | Foto-Apps mit Mengen | `docs/LEHREN.md` | fest |
| 2026-12-02 | Spanne gegen eine Zahl mit „ca.“ am Ergebnis | eine Zahl mit „ca.“ und Hinweis; Lebensmittel und Gramm berichtigbar | Schätz-Apps | Entscheidung des Inhabers 2.12. | fest |
| 2026-12-01 | Text-Recherche gegen vollständiges Video des Marktführers | Video, ergänzt um öffentliche Quellen | Art V | Auswertung MacroFactor | fest |
| offen | Google-Modell direkt für kleine Portionen | Lauf wartet auf den Schlüssel des Inhabers | Foto-Apps | Ablauf `ki-testfotos.yml` | offen |
| offen | Tiefensensor ab Werk an oder aus | wartet auf Messung am Gerät | iPhone Pro | Testmodus Tiefe | offen |
| offen | Bau auf eigenem Mac gegen GitHub-Rechner | vorbereitet, wartet auf das Ja des Inhabers | alle | `scripts/mac-bauer/` | offen |

---

## Teil E: Regeln, die für jede App gelten

- Nutzerdaten nur auf dem iPhone. Übertragen wird nur, was im Datenblatt der App steht. Ausnahmen entscheidet nur der
  Inhaber.
- Ehrliche Bezahlseite, kein Genauigkeits-Versprechen, keine gekauften oder erfundenen Bewertungen.
- Jede App hat eigenen Nutzen und eigene Aufbau-Variante (Apple 4.3). Keine zweite fast gleiche App unter anderem Namen.
- Geld, Verträge, Recht, Geheimnisse und das Einreichen bleiben beim Inhaber. Schlüssel trägt nur er bei GitHub ein,
  nie in den Chat, nie ins Repo.
- Fragen und Erledigungen für den Inhaber laufen gebündelt über den Durchlauf: je Karte Kurzgrund, Empfehlung, Link zur
  genauen Seite, Klick-Anleitung. Höchstens ein neuer Durchlauf am Tag; nach einer Abgabe kommt Neues in den nächsten.
  Nach der Frist gilt die Empfehlung, außer bei Geld, Recht und Sicherheit.
- Kosten als Gesamtsumme bis zur Marktreife mit festem Ende oder je Nutzer und Monat, nie „je Test“.
- Zeit und Kosten zuerst messen: je Runde den größten Zeitfresser beseitigen (`docs/SCHLEIFE.md`).
- Modelle: stärkstes Modell für Kern, KI-Anweisungen, Urteile und Gewinner-Politur; günstigeres für Alltag und Menge.
  Was andere KIs gleich gut können (Videos ansehen, Sammeln, Vorsortieren), wird abgegeben; geführt und geprüft wird
  hier.

## Teil F: Was der Inhaber je App tut

Auftakt (Vorlage, Name, Preis, Länder), gezielt filmen nach Filmliste, Richtung ankreuzen, Testfassung am iPhone prüfen,
Rechtliches und Preise bestätigen, Ja zum Einreichen und zum Veröffentlichen. Art N zusätzlich: Konzeptfragen, Fach-
oder Rechtsprüfung, Konto und Vertrag bei Daten-Anbietern, Test im Alltag. Zeiten stehen im Portfolio-Plan des
Projekts (Schätzung); gemessene Zeiten werden hier nachgetragen, sobald drei Apps durch sind.

## Stand

| Datum | Anlass | Änderung |
|---|---|---|
| 2026-12-04 | Meldung Zutatenklar | Schritte 4, 5, 6: Weg ohne KI, „Herkunft unbekannt“, Rezept-Voreinstellungen fürs Design, drei Fallen |
| 2026-12-04 | Dauer-Vorgabe des Inhabers | Fassung 0.2: Eintragsregel, App-Arten, Schritte im Detail, Register der Befunde |
| 2026-12-04 | GainPlate im Bau | Fassung 0.1 aus `docs/LEHREN.md`, `docs/SCHLEIFE.md` und dem Portfolio-Plan |
