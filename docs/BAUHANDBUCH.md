# Bauhandbuch: so wird jede App gebaut

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Fassung 0.4 vom 4.12.2026 · geführt vom Strang „Apps zum Branchenführer optimieren“.

Auftrag des Inhabers (4.12.2026, dauerhaft): Jeder Schritt, der von ihm kommt, und jedes Ergebnis aus Anwendung, Test
oder Vergleich, bei dem sich eine Lösung als überlegen durchsetzt, kommt laufend in dieses Handbuch. Es deckt jede Art
von App ab, unterscheidet nach App-Art und ist in der Abfolge der Schritte wie in der Breite je App-Art genau.

Das Handbuch ist die Einstiegsseite. Einzelheiten stehen in den verlinkten Regelwerken und werden hier nicht
wiederholt. Wer neu ist (auch Zugang 2): zuerst `docs/ERSTER_TAG.md` (Start-Zweig, Fallen, Form der Fragen).

**Rangfolge bei Widerspruch (4.12.2026):** 1. Wort des Inhabers im Moment. 2. Datierte Einträge in Teil E dieses
Handbuchs; ein neuerer Eintrag geht einem älteren vor. 3. `docs/MESSLATTE.md`. 4. Alle übrigen Dateien. Ein Eintrag
„Von: Projekt“ in Teil E geht der Messlatte nur vor, wenn er datiert und neuer als die betroffene Messlatten-Stelle ist;
sonst gilt die Messlatte. Gleiche Regel in Teil E „Vorrang bei Widersprüchen“.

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

Für einen zweiten Zugang gilt die ausführlichere Reihenfolge in `docs/UEBERGABE.md` Abschnitt 4. Jede Sitzung beider
Zugänge liest davor `koordination/SOLL.md` und `koordination/STATUS.md` (nur auf `cznay1`).

1. `CLAUDE.md` 2. diese Seite 3. `docs/ERFAHRUNG.md` (A4) 4. `docs/LEHREN.md` 5. `docs/SCHLEIFE.md`,
`docs/MESSLATTE.md` 6. `docs/design/PREMIUM_LEITFADEN.md`, `docs/design/VORBILDER.md` 7. `docs/NEUE_APP_HINZUFUEGEN.md`,
`docs/VARIANTEN.md`, `docs/PORTFOLIO.md` 8. `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`

Alles, was eine App braucht, steht im Repo. Das Gedächtnis eines Projekts ist Abkürzung, nie einzige Quelle.

### A4 Erfahrungswissen

Alles, was bisher nur in Gesprächen und im Projektgedächtnis stand (Wünsche des Inhabers mit Datum, Lehren aus Fehlern,
Begründungen, Zahlen), steht in `docs/ERFAHRUNG.md` (Teil G). Pflicht-Lektüre direkt nach diesem Handbuch. Neue Lehren
und Vorgaben trägt der führende Strang dort oder hier noch am selben Tag ein.

### A5 Zweiter Zugang (Inhaber, 4.12.2026)

Kommt ein zweites Abo dazu, übernimmt es die Erfahrung über das Repo, so gut wie ohne Qualitätsverlust. Einstieg,
Arbeitsteilung, Absprache über `docs/abstimmung/` und die Kontrollfragen der Probe-Übergabe stehen in
`docs/UEBERGABE.md`. Folge für jeden Strang schon heute: Jede Regel und jeder Befund muss so im Repo stehen, dass ein
Strang ohne Gedächtnis danach richtig handelt.

---

## Teil B: App-Arten

Vor Schritt 1 wird die Art bestimmt. Eine App kann zwei Arten haben (zum Beispiel V und U).

| Art | Wann | Beispiele | Was anders läuft |
|---|---|---|---|
| **V** nach Vorbild | Es gibt einen Marktführer, dessen Umfang der Maßstab ist. | GainPlate (Leitbild Cal AI), Zutatenklar (Yuka, TagHalal), Fangbuch (Fishbrain) | Schritt 2 ist der Kern: Bildschirm-Inventar des Leitbilds (Teil E, Leitbild-Methode). Abläufe nah am Leitbild; Darstellung und Namen eigenständig (Liste „nie ähnlich“). |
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
- **Fallen:** Gratis-Angebot übersehen, das fast alles abdeckt (Jagd-Karte: Waidly, 4.12.). Auch große Plattformen
  bauen die Kernleistung gratis ein: Kleinanzeigen hat eine eigene Gratis-KI angekündigt (Foto zu Wert, Preis und
  Inserat; `docs/branche/wiederwert-marktrunde-2026-12.md`). Die Alleinstellung muss dann im Drumherum liegen
  (mehrere Plattformen zugleich, Stapel, Einnahmen). Regel des Inhabers
  verletzt, ohne es zu merken (Getrennte Eltern: Teilen geht nicht mit „nur lokal“).
- **Art N:** zusätzlich prüfen, ob Fachregeln oder Pflichten gelten (Fahrtenbuch: Finanzamt).

### Schritt 2: Konkurrenz erfassen

- **Tun:** Marktführer und zwei Mitbewerber aus öffentlichen Quellen: Store-Seite, Hilfeseiten, Bewertungen,
  Videos mit Mitschrift. Daraus Funktionskarte, Menükarte, Preise, Ärgernisse der Nutzer. Dann Abgleich: Was fehlt
  öffentlich? Nur das kommt auf die Filmliste für den Inhaber.
- **Ergebnis:** Erfassung und Filmliste unter `docs/branche/` (für beide Zugänge lesbar), Funktionskarte in
  `docs/branche/funktionen/<App>.md`. Ältere Erfassungen liegen noch unter `/mnt/project-files/konkurrenz-erfassen/`
  (nur Arbeitsablage des ersten Zugangs) und werden bei Bedarf übertragen.
- **fest** Ein vollständiges Video des Marktführers bringt mehr als jede Textrecherche (GainPlate, MacroFactor).
- **vorläufig** Öffentliche Quellen decken die Funktionen fast ganz, die Bildschirme etwa zur Hälfte; der Inhaber
  filmt nur die Lücken, etwa 5 statt 20 Minuten (Gegenprobe MacroFactor; an weiteren Apps noch zu bestätigen).
- **fest** Fremde Bildschirmfotos nur verschlüsselt im Repo und nicht an neue Anbieter. Für Bildschirmaufnahmen des
  Inhabers gilt allein die Regel „Bildschirmaufnahmen des Inhabers“ in Teil E: ungeschwärzte Aufnahmen nie an einen
  Anbieter, überdeckte und verschlüsselte Bildfolgen dürfen an das Prüfmodell.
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
  30 gegen den Netto-Erlös des Jahresabos je Monat (GainPlate: Test 5, Abo 8 Fotos am Tag). Netto-Erlös heißt: Preis
  ohne Umsatzsteuer und ohne Apples Anteil. Beispiel Jahresabo 44,99 €: etwa 32 € bei 15 % Apple-Anteil, etwa 26,50 €
  bei 30 % (Rechnung Fahrtenbuch, 4.12.). Gerechnet wird mit 30 %, solange das Programm für kleine Anbieter nicht
  bestätigt ist.
- **fest** Wege ohne KI (Strichcode, Suche, Verlauf, eintippen) sind der größte Kostenhebel und der schnellste Weg für
  den Nutzer. Jede App braucht ihre Entsprechung.
- **fest** Ein Weg ohne KI, in dem der Nutzer tippt, braucht zwei Dinge: Der Entwurf bleibt beim Wegwischen erhalten,
  und ein Doppeltipp löst nichts doppelt aus. Sonst fallen Sperrpunkte 6 und 8 des Design-Leitfadens durch
  (Zutatenklar, „Zutaten eintippen“, 0b40b9ca).
- **fest** Preis-Apps (Wiederverkauf, Fundstücke, Karten): grobe Spanne als „Orientierung“ plus Link zu echten
  verkauften Artikeln, den Einzelpreis setzt der Nutzer selbst, und nur selbst gesetzte Preise zählen in Summen
  (Inhaber 29.11., Messlatte Nr. 38; Wiederwert `Selling.swift`). Bewusst anders als bei Kalorien („eine Zahl mit
  ca.“): Beim Preis entscheidet der Nutzer.
- **vorläufig** Art N ohne starke Foto-KI: Ein kleiner Foto-Aufruf (Fahrtenbuch: Tacho) hält die Tagesgrenze klein.
  Annahme höchstens 0,64 Cent je Foto aus `gainplate/kosten-je-foto.md`, am Tacho-Rezept noch nicht gemessen;
  Vorschlag 2 Fotos am Tag im Abo, 1 im Test (Fahrtenbuch, 4.12.).
- **vorläufig** Eine faire Grenze je App lässt sich ohne Änderung am Kern zählen, über den Rückruf `countsAsScan` von
  `ScanFlowView` (Fundwert `Sources/FairUse.swift`, noch ohne Messung). Lücke, auf die jede App prüfen muss: Auch
  „Neu einschätzen“ und Nachfragen zum Stück lösen KI-Aufrufe aus und müssen mitgezählt werden; geprüft wurde bisher
  nur `canScan`.
- **fest** Preis nach der Preis-Regel (Teil E): Jahr und Monat bis zu 10 % unter dem Marktführer. Test 7 Tage,
  Kalorienzähler 14 Tage (Vorrang-Tabelle, Teil E).
- **Abnahme:** Den Preis wählt der Strang selbst nach der Preis-Regel; der Inhaber sieht ihn im Durchlauf als Zeile
  „Schon erledigt“ und kann widersprechen. Die Tagesgrenze ist Geld je Nutzer: Sie steht mit Rechnung im Durchlauf.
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
- **fest** Was im Ergebnis nie fehlen darf, erzwingt der Code nach der KI, nicht nur die KI-Anweisung. Wiederwert:
  Artikelart immer im Titel und fester Echtheits-Hinweis bei oft gefälschten Marken haben beide Sperrfehler der
  verdeckten Freigabeläufe 1 und 2 behoben (`proxy/src/recipes/resale.ts`, 67 Tests).
- **fest** Eine bezahlte Auswertung geht nie verloren: Schließen fragt „ablegen oder verwerfen“, der Wechsel in den
  Hintergrund legt von selbst ab, danach gibt es „Rückgängig“ (Wiederwert `ResultFlow.swift`).
- **fest** Abläufe mit mehreren Teilen („ein Teil pro Foto“): fester Knopf legt ab, jeder Stand trägt Wort und Symbol,
  ein offener Stand bleibt offen, bis der Nutzer ihn bestätigt (Messlatte Nr. 37, Bildfolgen 10 bis 15 auf e4wcma).
- **fest** Foto-Lauf erst nach grüner Bau-Prüfung als eigener Commit, mit gezielter Auswahl „[fotos:xy]“. Danach
  prüfen, dass der Job „Fotos“ wirklich lief und ein Commit „Bildschirmfotos aktualisiert“ kam; der Lauf kann grün
  sein, ohne ein Bild gemacht zu haben (55f52c75, 7aaccb13; behoben hebc7k 7a0f1e1f).
- **fest** Vor jedem TestFlight-Hochladen auch einen optimierten Bau (Release) prüfen, nicht nur den Testlauf (Debug):
  Swift 6.3.3 stürzte nur in Release ab („verification error … OwnershipModelEliminator“, Wiederwert
  `SellPlanView.stepBack`, Animations-Abschluss mit Änderung am SwiftData-Teil; Build 124 gescheitert trotz grünem
  WW-0061; gelöst in e4wcma c2f306b9, Build 126). Gemeinsame Läufe bauen darum zusätzlich Release. Hilfsfunktionen, die
  einen Abschluss mit SwiftData-Änderungen in `withAnimation` geben, bekommen `@MainActor @inline(never)`.
- **fest** Tests nie mit der echten Uhrzeit (`Date()`), immer fester Zeitpunkt und feste Zeitzone: GainPlate-Kopf
  dd3a09ca wurde um 00:03 UTC rot, weil „heute 12:00“ kurz nach Mitternacht in der Zukunft lag.
- **fest** Datei-übergreifende Prüftests (z. B. GainPlate D237, D276, D283) stehen in jedem Paket; nach Übernahme
  mehrerer PRs zuerst den Kopf-Lauf abwarten (rszyxa 6.12. zweimal rot, obwohl jeder PR für sich grün war).
- **fest** Bauen mit mehreren Helfern: jeder in eigener Arbeitskopie, aus dem Repo-Ordner gestartet, Commit ohne Push,
  einer mischt zusammen. In gemeinsamen Dateien (Texte, Bildliste, Daten-Seite) bekommt jedes Paket einen eigenen
  markierten Block; Konflikte lösen mit „beide Seiten behalten“. Neun Pakete liefen so in etwa 1,5 Tagen.
- **fest** Schalter „erst nach Abgleich“ oder „geprüfte Quelle“ schaltet nie der Bau-Strang selbst ein, sondern erst,
  wenn die Bedingung des Prüfers erfüllt ist (dc2185c1 an, 5509f045 wieder aus).
- **fest** Sichtbarer App-Name per Befehl tauschbar halten (Vorlage `Apps/GainPlate/tools/anzeigename.py`).
- **Fallen:** Name eines Geheimnisses in einer Anleitung weicht vom Namen im Ablauf ab (4.12.: `GEMINI_API_KEY` statt
  `GOOGLE_API_KEY`). Vor jeder Anleitung gegen die Workflow-Datei prüfen.
- **Fallen:** Der Schalter für Bildschirmfotos in der Commit-Nachricht filtert nach dem Anfang des Bild-Namens, nicht
  nach der App: „[fotos]“ oder „[fotos:6-,9-]“, nie „[fotos:<App-Name>]“; sonst passt kein Bild und ein Mac-Lauf ist
  verloren (Zutatenklar, 676da739). Ein Bau wird nur mit einer echten Änderung angestoßen; Leer-Commits und das
  Starten von Hand lehnt die Sicherheitsprüfung ab (3.12.). In Swift gilt bei `case ",", ";" where x:` das `where` nur
  für das letzte Muster.
- **Fallen:** Mac-Rechner. GitHub bricht wartende Mac-Jobs nach 15 Minuten ab, wenn alle Plätze belegt sind (Lauf
  47189759259; kostete vier Foto-Runden zu je 15 bis 27 Minuten, der Neustart fehlgeschlagener Jobs eine Stunde).
  Workflow-Dateien kommen immer vom gestarteten Zweig: vor jedem Lauf hebc7k einmischen, sonst fehlt der Vorrang für
  die Haupt-App (3.12. abends). Nie von Hand über „workflow_dispatch“ bauen, das baut alle Apps; ein Push baut nur
  Geändertes. Ein Push während der eigenen Prüfung bricht sie ab; Text-Stände bündeln und mit `[skip ci]` schicken.
  Seit 9.12.2026 (Zugang 1): Bei knappen Macs fliegt auch ein Mac-Job, der allein wartet, nach 15 Minuten heraus
  (Lauf 48344373312); 13:30–16:22 UTC brachen sechs Mac-Jobs so ab. Regel bei Engpass: Mac-Läufe strikt nacheinander,
  nur auf Go des Koordinators, Wiederwert zuerst; Foto-Teile, die fehlen, einzeln nachholen (`nur_teile`, `vorlauf`).
  Der zweite Versuch im Foto-Lauf greift seit PR 581/582 auch, wenn das Bau-Ergebnis „abandoned“ statt „cancelled“
  heißt. Vor jedem Mac-Lauf neue Tests ohne Mac auf Übersetzungsfallen durchsehen (Eigenschaft `name` oder `run` in
  einer XCTestCase-Klasse verdeckt XCTestCase; kostete am 9.12. einen ganzen Mac-Platz).
  Ein „[fotos]“-Commit mit nur Text-Änderungen startet keine Fotos.
  Seit 10.12.2026 (Vorgabe des Inhabers, Wortlaut in `docs/LEHREN.md`): kein Mac-Lauf ohne benannten Zweck. Ein Lauf
  hat genau einen Zweck, eine neue Testversion für den Inhaber: Fertiges sammeln, ein Lauf, Testversion; höchstens ein
  Reparaturlauf, falls rot; jeder weitere nur mit seinem Ja. Zu jedem Lauf bekommt er zwei Sätze: wofür, was er
  gebracht hat. Vor jedem Lauf Pflicht ohne Mac: `koordination/zugang1/kernimport.py <ref> <App>` (fehlender
  `import PhotoCore`) und `koordination/zugang1/quellwaechter.py <ref> <App>` (Tests, die nur Quelltext lesen); Start
  erst bei 0 Treffern. Kennzahl: Läufe, die durch eigene Fehler rot wurden; Ziel 0 (10.12.: 3 von 17 bei Wiederwert,
  28 Mac-Läufe mit zusammen etwa 636 Minuten an einem Tag). Ende der Arbeit je App: die Wunschliste des Inhabers aus
  seinen Videos; ein Punkt ist fertig, wenn er ihn auf dem iPhone gesehen und gutgeheißen hat. Keine selbst
  abgeleiteten Pakete, Papiere oder mehrfachen Prüfrunden darüber hinaus.
- **Fallen:** Ein einzelnes leeres Bildschirmfoto erst gezielt wiederholen, nicht den Code umbauen (59d5793b). Bei
  einem roten Test erst prüfen, ob die Erwartung stimmt: Ein Helfer schrieb einen falschen Test, der Code war richtig
  (277e07b1, behoben ffe246a1). Plausibilitäts-Grenzen aus echten Daten ableiten, nicht schätzen (Schmalz hat 902 kcal
  je 100 g, die Grenze 900 machte ca8dac94 rot).
- **Fallen:** Geschätzte Werte rutschen in Nebenansichten als feste Zahl durch, obwohl die Hauptansichten sauber
  sind (Fangbuch 4.12.: Liste „Zuletzt“ zeigte Art und Länge ohne „ca.“, die Kachel „längster heute“ rechnete mit
  geschätzten Längen; Messlatte Nr. 37). Abhilfe: in allen Ansichten nach den rohen Feldern suchen und nur die
  Anzeige-Hilfen zulassen (dort `displayLength`, `displaySpecies` statt `lengthCm`, `species`).
- **Art U:** Bausteine der Träger-App wiederverwenden; was zwei Apps brauchen, gehört in den Kern.
- **Art N, Schritt 5a Kern erweitern:** neue Bausteine (Standort, Karte, Teilen) so in den Kern, dass spätere Apps sie
  mitnutzen. Vorher beim Kern-Strang anmelden.

### Schritt 6: Design

- **Tun:** `docs/design/PREMIUM_LEITFADEN.md`, Abnahme mit den 30 Fragen (Schwelle 26 Ja), eigener Farbakzent, eigener
  Aufbau, ein Signatur-Moment, Bewegungsregeln B-1 bis B-10.
- **fest** Jedes Rezept setzt von Anfang an `theme.system = .premium` und benutzt nur `textRole` statt `theme.font`.
  Fläche (`surface`) und Schrift kommen aus der eigenen Zeile in `docs/VARIANTEN.md`; Systemschrift nur, wo die Zeile
  keine andere zuteilt (Vorrang-Tabelle, Teil E). Ohne das fällt die Abnahme durch: Zutatenklar am Code 10 Ja, 14 Nein, 6 offen
  (`docs/qualitaet/zutatenklar-leitfaden-30-fragen.md`, Zweig 0mjr95; 91 Stellen mit `theme.font`).
- **fest** Akzent- und Stufenfarben als Text je Ansicht (hell, dunkel) getrennt wählen; `onAccent` im Dunkeln dunkel,
  wenn der Akzent dort hell ist (Zutatenklar vorher etwa 2,7:1 und 2,9:1).
- **fest** Kontrast messen statt schätzen, Schwelle 4,5:1. Auf heller Karte fallen durch: Systemgrau 3,3 bis 3,4:1,
  Grün 2,2:1, Rot 3,6:1, Weiß auf aufgehelltem Akzent 3,1:1. Eigene Textfarben lösen es
  (`docs/qualitaet/wiederwert-kontrast.py`, 84765a74). Vermutlich ist jede App betroffen.
- **fest** Bei den größten Schriften Zahlen-Kacheln untereinander setzen; nebeneinander trennen sie Wörter mitten im
  Wort (Wiederwert c61c83a2).
- **fest** Ruhig, Systemschrift, Farbe nur mit Bedeutung. Mittelweg aus drei bis fünf Vorbildern, nichts wirkt kopiert.
  *Überholt für Apps mit Leitbild (4.12. abends, Teil E):* Abläufe nah am einen Leitbild, Aussehen eigen nach der Liste „nie ähnlich“.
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
- **fest** Bezahlte Tests nur mit Zweck und Kosten vorher in `docs/RUNDEN.md` (Teil E „Geltende Entscheidungen“:
  kein Monatsbetrag; Wiederwert und Zutatenklar zusammen bis 10 €). An kostenlose Anbieter gehen nie Fotos echter
  Nutzer. *Überholt 4.12.:* „GainPlate 15 €, weitere Apps 3 bis 5 €“ (Vorrang-Tabelle, Zeile „Geld für Tests“).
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
  prüfen (3.12.: Nutriscope verworfen; eine Websuche plus Store-Seite fand zwei Apps gleicher Art und die Nähe zur
  Marke Nutri-Score, Dauer etwa 5 Minuten).
- **offen** Angaben des Anbieters (Anschrift, Kontakt), EU-Händlerstatus: einmal für alle Apps durch den Inhaber.

### Schritt 10: Test am iPhone

- **fest** Was nur am echten Gerät prüfbar ist (Kauf, Widget, Kamera, Tiefensensor), früh als Schritt für den Inhaber
  einplanen. Prüfliste mitgeben.
- **fest** TestFlight (Inhaber, Durchlauf 4, 2.12.2026 18:37 UTC): Jeder Strang lädt seine Test-Fassung von selbst zu
  TestFlight hoch, höchstens einmal am Tag je App. Einreichen bei Apple bleibt nur mit dem Ja des Inhabers je App.
  Die Veröffentlichung des Proxys macht nur der erste Zugang vom Sammelzweig (`docs/ERFAHRUNG.md` G3).
- **vorläufig** Der Inhaber prüft jede Testfassung binnen 48 Stunden, etwa 20 Minuten am iPhone. Eine „Filmwoche“ hat er am 4.12.2026 abgelehnt; Filmen nur als kurze Liste, nachdem öffentliche Videos ausgewertet sind (auch mit dem Google-Modell); für Aufnahmen des Inhabers gilt Teil E „Bildschirmaufnahmen des Inhabers“.

### Schritt 11: Freigabe und Einreichen

- **fest** Punktzahl und Freigabe sind getrennt. Eingereicht wird nur nach der Freigaberegel der Messlatte (Fassung 3.1
  Nr. 11) und mit dem Ja des Inhabers, je App (`docs/EINREICHEN.md`).
- **vorläufig** Höchstens 1 neue App je Woche und höchstens 1 Foto-KI-App je Monat; ähnliche Apps mindestens 3 Wochen auseinander (Plan 6.5, 4.12.2026; vorher „zwei je Woche“). Wie das zu den Terminen der drei Fokus-Apps und von Fangbuch passt, wird bei der großen Überplanung am 7.12.2026 entschieden (Teil E, Vorrang-Tabelle, Zeile „Neue Apps und Takt“).
- **fest** Bei der ersten Ablehnung nach Apple-Regel 4.3: Stopp aller Einreichungen.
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
| 2026-12-04 | Neun Bau-Pakete nacheinander gegen 3 bis 5 Helfer gleichzeitig | gleichzeitig: etwa 1,5 Tage statt geplanter 10,5 Arbeitstage; je Paket 1 bis 3 Stunden Bau plus 20 bis 40 Minuten Zusammenmischen und Prüfung | alle | GainPlate-Strang, Pakete P1 bis P9, 3.12. | fest |
| 2026-12-04 | Pflicht-Angaben nur über die KI-Anweisung gegen Sicherheitsnetz im Code danach | Sicherheitsnetz im Code: beide Sperrfehler der verdeckten Läufe 1 und 2 behoben | alle Foto-Apps | Wiederwert `proxy/src/recipes/resale.ts`, 67 Tests | fest |
| 2026-12-04 | Dateien aus Linux-Läufen: gesperrter Download gegen Ausgabe im Protokoll | gepackt und als Text zwischen BEGIN- und END-Zeilen ins Protokoll, von dort auslesen (465 Lebensmittel, 63 Zutaten, 40 Vorschläge) | alle Stränge ohne Download-Zugriff | Lauf 47184051124, `tools/usda-basic-foods.workflow.yml.example` | fest |
| 2026-12-04 | Bildschirmaufnahme des Inhabers über iMovie verkleinert gegen Original | Original; der iMovie-Export (540p) machte 1.255 Bilder 500×282 im Querformat, oben und unten abgeschnitten, Schrift unlesbar. Regel: Teil E „Bildschirmaufnahmen des Inhabers“ | alle Apps mit Aufnahmen | `docs/ERFAHRUNG.md` G5 (4.12.) | fest |
| 2026-12-04 | Gemessene Laufzeiten | Bau mit Tests 4 bis 18 Minuten (meist 12 bis 16); Bildschirmfotos gezielt 15 bis 17, voller Satz 16 bis 27 Minuten (gilt vor der älteren Messung „10 bis 12“ vom 2.12. in `docs/ERFAHRUNG.md` G3) | Zeitplanung jeder App | Läufe rszyxa 2. bis 4.12. | fest |
| 2026-12-04 | Systemfarben als Text gegen eigene Textfarben | eigene Textfarben; Systemgrau, Grün und Rot liegen auf heller Karte unter 4,5:1 | alle | `docs/qualitaet/wiederwert-kontrast.py`, 84765a74 | fest |
| 2026-12-04 | Eine Vorauswahl gegen zwei unabhängige (Claude und Astra) | zwei: Astra wählte bei 8 von 18 Karten anders, vor allem bei Geld und Zusatz-Funktionen (vorsichtiger) | Durchlauf, alle Apps | `docs/qualitaet/gegenlesen/frage-durchlauf-6.md`, Vorgabe des Inhabers 4.12. | fest |
| 2026-12-04 | Durchlauf mit Listen gegen Karten mit allem in der Karte | Karten mit Kurzgrund, Link, Klick-Anleitung, Erledigungen im selben Durchlauf, Geld ohne Vorauswahl | alle | Vorgabe des Inhabers 4.12. | fest |
| 2026-12-03 | Nährwerte von Agenten getippt gegen erzeugt aus amtlicher Datenbank | erzeugt aus USDA mit Kennnummer je Zeile; getippte Werte wichen bei 10 von 28 Einträgen um mehr als 10 % ab | alle Apps mit Zahlentabellen | `/mnt/project-files/gainplate/quellen-pruefung-zahlen.md`, Bau-Strang 3.12. | fest |
| 2026-12-03 | Auswahl neuer Apps nach Dollar-Prognose gegen Ranglisten mit Stresstest | Ranglisten mit Stresstest; Prognosen nicht für die Auswahl | Schritt 1 | `docs/qualitaet/gegenlesen/branchenreport-methode-1.md` | fest |
| 2026-12-03 | Bau und Bildschirmfotos in einem Lauf gegen getrennt | getrennt: Bau 5 bis 18 Minuten statt 40 bis 55 | alle | Laufzeiten rszyxa 2. und 3.12. | fest |
| 2026-12-02 | Teures Modell (Astra) gegen Standard (Terra) für die Foto-Schätzung | Astra nicht genauer und etwa sechsmal so teuer; Terra bleibt | Foto-Apps | Modellvergleich 1.12., `gainplate/g15-fassung-c-lauf1.md` | fest |
| 2026-12-02 | Sieben Modelle auf denselben 20 Tellern | kein Modell schätzt kleine Portionen sauber; günstiges Google-Modell bei Kalorien gleich, bei Eiweiß schlechter | Foto-Apps mit Mengen | `docs/LEHREN.md` | fest |
| 2026-12-02 | Spanne gegen eine Zahl mit „ca.“ am Ergebnis | eine Zahl mit „ca.“ und Hinweis; Lebensmittel und Gramm berichtigbar | nur GainPlate (Kalorien, Messlatte Nr. 38a); alle anderen Apps: Teil E „Zahl bei unsicherer Schätzung“ | Entscheidung des Inhabers 2.12. | fest |
| 2026-12-01 | Text-Recherche gegen vollständiges Video des Marktführers | Video, ergänzt um öffentliche Quellen | Art V | Auswertung MacroFactor | fest |
| offen | Google-Modell direkt für kleine Portionen | Lauf wartet auf den Schlüssel des Inhabers | Foto-Apps | Ablauf `ki-testfotos.yml` | offen |
| offen | Tiefensensor ab Werk an oder aus | wartet auf Messung am Gerät | iPhone Pro | Testmodus Tiefe | offen |
| 2026-12-04 | Bau auf eigenem Mac als Dienst (Mac-Bauer) gegen GitHub-Rechner | Mac-Bauer bleibt aus, solange das Repo öffentlich ist; der Mac des Inhabers baut nur bei Bedarf über die Gerätesitzung (Probe-Bau GainPlate 50 s) | alle | Teil E „Mac des Inhabers“ und „Verwaltung macht Claude selbst“; Skripte nur auf Zweig `4szrjx` (`scripts/mac-bauer/`) | fest |

---

## Teil E: Regeln, die für jede App gelten

### Vorrang bei Widersprüchen (nach der Probe-Übergabe vom 4.12.2026)

Rangfolge (4.12.2026, gilt für alle Dateien): 1. Wort des Inhabers im Moment. 2. Datierte Einträge in diesem Teil E;
ein neuerer geht einem älteren vor. 3. `docs/MESSLATTE.md`. 4. Alle übrigen Dateien (`SCHLEIFE`, `PORTFOLIO`,
`VARIANTEN`, `ERFAHRUNG`, `LEHREN`, `UEBERGABE` und andere). Ein Eintrag „Von: Projekt“ geht der Messlatte nur vor,
wenn er datiert und neuer als die betroffene Messlatten-Stelle ist; sonst gilt die Messlatte. Bekannte Fälle:

| Thema | Es gilt | Überholt |
|---|---|---|
| KI-Kosten je zahlendem Kunden | Regel „KI-Kosten und Modellwahl“ unten: Ziel 5 % der Einnahmen im Durchschnitt der Zahler, bis 7 % geduldet; ein neuer Modelltest erst über 7 % oder bei einem deutlich günstigeren neuen Modell | einzelne Stellen mit nur „5 %“, „5 bis 7 %“ oder „Test ab 5 %“ |
| Geld für Tests | Kein Monatsbetrag für Mess-Läufe; je Lauf vorher Zweck und Kosten in `docs/RUNDEN.md`. Der Deckel von 50 € im Monat gilt für das ganze OpenAI-Konto (Gegenlesen und Mess-Läufe mit OpenAI-Modellen zusammen); er ist eine Obergrenze, kein Budget | „50 € alle Zwecke zusammen“ (Messlatte Nr. 19, Schleife), „3 bis 5 € je App“ (Schritt 7) |
| Heikle Funktionen | Im Zweifel startet die App ohne die Funktion | „bauen, hinter Schalter, nicht bewerben“ (älterer Absatz unten) |
| Testdauer | 7 Tage als Regel; Kalorienzähler 14 Tage (Entscheidung des Inhabers 30.11.) | „7 oder 14 Tage“ ohne Zuordnung |
| Design-Voreinstellung | Ruhige Grundhaltung für alle (`theme.system = .premium`; Systemschrift nur, wo `docs/VARIANTEN.md` keine andere zuteilt); die Zuteilung in `docs/VARIANTEN.md` bestimmt, worin sich die App sichtbar unterscheidet, und geht bei Fläche und Schrift vor | Schritt 6, soweit er `surface` und Schrift für alle gleich festlegt |
| Einreichen | Freigaberegel der Messlatte Fassung 3.1 Nr. 11 und Ja des Inhabers | „ab 85 Punkten“ in der Schleife |
| Basis-Zweig | Neue Apps starten vom Sammelzweig `hebc7k`; Regelwerke liegen auf `cznay1` (siehe `docs/UEBERGABE.md` Abschnitt 0, `docs/ERSTER_TAG.md`) | „Basis-Zweig `t4magn`“: am 4.12. auf beiden Zweigen berichtigt (Sammelzweig Commit 1f066794) |
| Standard-Zweig | Seit 4.12.2026 17:57 UTC ist `hebc7k` der Standard-Zweig bei GitHub (auf Wunsch des Inhabers über seinen Chrome umgestellt, per `gh api` geprüft) | „Standard-Zweig zeigt einen alten Stand vom 27.11.“, „stellt nur der Inhaber um“ (`docs/ERFAHRUNG.md` G2) |
| TestFlight | Jeder Strang lädt von selbst hoch, höchstens einmal am Tag je App (Inhaber, Durchlauf 4, 2.12.); Einreichen nur mit Ja | „TestFlight nur mit seinem Ja“ (Schritt 10 alt), „TestFlight starten“ ohne Takt (`docs/NEUE_APP_HINZUFUEGEN.md` alt) |
| Neue Apps und Takt | Stand 4.12.: Fokus bis 31.12. auf GainPlate, Wiederwert, Zutatenklar. Neue Apps erst nach dem Plan der großen Überplanung am 7.12.2026. Bis 7.12. gilt die Zieh-Regel (`docs/NACHSCHUB.md`, `docs/PRODUKTIONSSTRASSE.md`): keine neue App. Der Einreich-Takt (Schritt 11) und der Termin von Fangbuch werden am 7.12. entschieden | „viel mehr Apps viel schneller“ (`docs/ERFAHRUNG.md` G1) als Erlaubnis für neue Apps vor dem 7.12. |
| App-Vorrang | Seit 7.12.2026 11:35 UTC (Inhaber, im Chat mit Zugang 2: „Versuche Wiederwert jetzt so schnell wie möglich fertig zu kriegen. Das hat noch vor GainPlate Priorität. Punkt.“): Wiederwert vor GainPlate. Pakete, Prüfungen und CI-Vorrang zuerst für Wiederwert; laufende GainPlate-Pakete laufen weiter, aber danach. Gültige Liste: `docs/PORTFOLIO.md` | „Wiederwert pausiert bis ca. 9.12.“, CI-Job „Vorrang GainPlate abwarten“ |
| Entscheidungen des Inhabers und Vorlauf | Seit 7.12.2026 abends: jede Entscheidung, die Niels in einer der zwei Türen (Zugang 1 „Steuerung“, Zugang 2 „Apps · Alle · Teil 4“) sagt, steht sofort in `koordination/STATUS.md` Abschnitt „Entscheidungen Niels“; jede Runde liest das zuerst. Handgriffe und Entscheidungen von Niels 1–3 Wochen vorher ankündigen. Last nach Kontingent: Reststand im Lebenszeichen, der Zugang mit mehr Rest baut | Entscheidungen nur im Chat des jeweiligen Zugangs |
| Einmischen und Zurückhalten | Seit 8.12.2026: Wer nach einem App-Sammelzweig einmischt, prüft vorher Pflicht die Zurückhalte-Liste in `koordination/STATUS.md` (Abschnitt „Zusammenführen ohne Warten“). Stränge tragen dort ein, was liegen bleiben muss (z. B. offene Frage an Niels). Anlass: PR 306 rutschte 7.12. durch. Seit 8.12. zusätzlich: Einmischen per Squash immer mit „[skip ci]“ im Titel (der PR-Lauf hat den Stand geprüft); wartende Läufe ohne Mac mit `force-cancel` beenden (Anlass: 9 doppelte Mac-Läufe 09–15 UTC, Wiederwert-Prüfläufe warteten über 1 Std., LEHREN 8.12.) | Zurückhalten nur per Nachricht an einen Strang |
| Hochladen auf den Sammelzweig | Zugang 2 lädt nie direkt auf den Sammelzweig. Weg B: Zugang 2 schlägt die Belegung eines Pakets in `docs/abstimmung/an-ersten-zugang.md` vor, Zugang 1 trägt sie in `Apps/<Name>/AUFGABEN.md` ein | „Paket belegen, indem die Zeile auf dem Sammelzweig geändert wird“ (UEBERGABE Weg B alt) |
| Mac-Bauer | Bleibt aus; der Mac des Inhabers baut nur bei Bedarf über die Gerätesitzung | „wartet auf das Ja des Inhabers“ (Teil D alt, `docs/ERFAHRUNG.md` G3) |
| Modellvergleiche je App | „Schluss mit Modellvergleichen“ unten (4.12.): keine Vergleiche je App; die bezahlten Messungen Wiederwert und Zutatenklar (bis 10 €) dienen der Qualität, nicht der Modellwahl | Messlatte Nr. 25 „je App wird gemessen, mit welchem Modell“, soweit sie einen eigenen Vergleich je App verlangt |
| Kaufart | Abo Jahr und Monat, 7 Tage Test (Kalorienzähler 14), kein Wochenabo; Einmalkauf oder Paket: offen, entscheidet der Inhaber (Messlatte Nr. 23) | „kein Einmalkauf“ als feste Regel (`docs/ERFAHRUNG.md` G2) |
| Tagesbericht | Einmal abends, 19 Uhr Wien, höchstens 5 Zeilen (`docs/ERFAHRUNG.md` G1) | „morgens und abends“ (`docs/SCHLEIFE.md`, Produktionsstraße) |
| Preise | Der Strang wählt den Preis selbst nach der Preis-Regel; der Inhaber sieht ihn als „Schon erledigt“ mit Einspruch | „Preis und Grenze bestätigt der Inhaber“ (Schritt 4 alt), „Karte beim Inhaber“ (4.12.) |
| Zahl bei unsicherer Schätzung | Regel „Zahl bei unsicherer Schätzung“ unten (drei Fälle) | Register-Zeile 2.12., soweit sie „Schätz-Apps“ allgemein nannte; Messlatte A7 und Fehlerliste „eine einzelne Zahl“, soweit sie die Kalorien in GainPlate betreffen (dort gilt Nr. 38a) |
| Bildschirmaufnahmen des Inhabers | Regel „Bildschirmaufnahmen des Inhabers“ unten | „nie Aufnahmen des Inhabers an Modell-Anbieter“ (Schritt 2 alt) |
| Stand des Kontingents | Claude kann ihn nicht ablesen (5.12.); Schätzung melden, die Zahl nennt der Inhaber auf Nachfrage einmal je Woche (`koordination/SOLL.md` „Auslastung der Wochenlimits“) | „Konto 1 liest ihn selbst ab“ (4.12.); Bremse bei 50 % und 80 % (Kontingent-Regel Punkt 3, überholt durch den Kontingent-Ausgleich 5.12.) |
| Ablage von Ergebnissen | Was eine App braucht, liegt im Repo (Konkurrenz-Erfassung unter `docs/branche/`) | Verweise auf `/mnt/project-files/…` in Schritt 2 und in `docs/RUNDEN.md` (nur Arbeitsablage des ersten Projekts) |
| Aktive Apps | `docs/PORTFOLIO.md`, Tabelle „Alle Apps heute“ (Vorrang GainPlate, Pilot der ersten Einreichung Wiederwert) | Kopf vom 28.11., `scripts/aktive_apps.txt` als Aussage über das Portfolio (die Datei steuert nur die CI); „alle 30 Apps“ (`docs/EINREICHEN.md`, `docs/KONZEPT.md`) und „danach Rotstift und GainPlate“ (`docs/SCHLEIFE.md`, 28.11.) |
| Methode je App | Leitbild-Methode (Teil E, „Geltende Entscheidungen“, 4.12. abends): ein Leitbild, Bildschirm-Inventar, „jetzt / später / nie“ | für Apps mit Leitbild: Messlatte Nr. 34 Punkte 1 und 2 und das Vorlagen-Blatt, Nr. 42 „Mittelweg aus mehreren“, Schritt 6 „Mittelweg aus drei bis fünf Vorbildern“, `docs/SCHLEIFE.md` „Oberste Priorität“, Spalte „Vorlage-Apps“ in `docs/PORTFOLIO.md` |

Begriffe (Stränge, Modellnamen, Zweig-Kürzel): `docs/UEBERGABE.md`, Abschnitt „Begriffe“.

### Geltende Entscheidungen (jede Runde zuerst lesen)

Kurze Liste der jüngsten Entscheidungen für alle Apps, neueste oben. Einzelheiten stehen weiter unten in diesem Teil.
Einträge mit Einspruchsfrist hat das Projekt selbst entschieden; der Inhaber kann bis dahin widersprechen.

| Datum | Entscheidung | Von | Einspruch bis |
|---|---|---|---|
| 5.12.2026 | **Soll-Konzept Zwei-Zugang-Betrieb** (20:10 UTC): `koordination/SOLL.md` auf `cznay1` gilt für beide Zugänge und ergänzt die bisherigen Abmachungen (bei Widerspruch gilt die Abmachung, bis der Inhaber entscheidet). Arbeit als Paketdateien in `koordination/aufgaben/offen/` (Klasse R Haiku, S Sonnet, M Opus, X Fable), mindestens 10 offen; Lebenszeichen in `koordination/lebenszeichen/`; Paketprüfung immer durch den anderen Zugang, nur Zugang 1 führt zusammen; Punktzahl und Freigabe bleiben beim Prüfer von Zugang 1 (`docs/UEBERGABE.md` Abschnitt 5 Nr. 3). | Inhaber | – |
| 5.12.2026 | **Auffangnetz und Kontingent-Ausgleich** (19:06 UTC): Wächter auf `hebc7k` alle 5 Min weckt stehende Sitzungen über Bot-Kommentar in Weckruf-PR (6/7), Puls-Zweige `claude/puls-z1/-z2`. Beide Abos gleichmäßig bis zum Zurücksetzen aufbrauchen (Konto 1 Mi 11:00, Konto 2 Sa 09:00 Wien); fast leeres Konto macht nur Eigenes, Rest als Aufträge ans andere. Wortlaut: `docs/UEBERGABE.md` „Dauerbetrieb ohne Inhaber“. | Inhaber | – |
| 5.12.2026 | **Dauerbetrieb ohne Inhaber** (16:25 UTC): Der Inhaber ist nicht Teil des Betriebs, überwacht und bestätigt nichts. Jeder Strang und Zugang 2 weckt sich nach jeder Runde selbst (`send_later` 1 bzw. 2 Min), füllt seinen Vorrat selbst (dann Wiederwert, dann Zutatenklar vorziehen); Kontrolle allein bei Claude. Meldungen an ihn nur Information, nie Wartegrund; nur Geld, Recht, Geheimnisse, Einreichen, Handeln in seinem Namen warten. Wortlaut: `docs/UEBERGABE.md` Abschnitt „Dauerbetrieb ohne Inhaber“. | Inhaber | – |
| 4.12.2026 | **Leitbild-Methode** (abends): Jede App hat genau ein Leitbild, den Marktführer ihrer Kernleistung in Deutschland (GainPlate: Cal AI; die übrigen stehen in `Apps/<Name>/SOLL.md`). Vorarbeit je App: Bildschirm-Inventar des Leitbilds aus öffentlichen Quellen (jeder Bildschirm mit Zweck, Elementen und Weg dorthin, Hauptablauf vom ersten Start bis zum Ergebnis, Bezahlseite mit Preisen und Datum), daneben die Spalte „<App> heute“, je Bildschirm der Bauplan „jetzt / später / nie“ und die Liste „nie ähnlich“ (Farben, Bilder, Texte, Symbole, Namen des Leitbilds). Übernommen werden Funktionen und Abläufe, nie Aussehen oder Wortlaut (Messlatte, Abschnitt „Punktzahl“). Für Apps mit Leitbild ersetzt das die Methode „beste Vorlage“ (Messlatte Nr. 34: zwei bis drei Vorlagen, Summe der Vorteile) und das Vorlagen-Blatt. Quelle: `docs/PORTFOLIO.md` „Alle Apps heute“, Auftrag A-2026-12-05-5 in `docs/abstimmung/auftraege.md`. Ein Zweitbild ist nur für einen abgegrenzten Teilablauf erlaubt, den das Leitbild nicht abdeckt (Beispiel: Wiederwert, Vinted für das Einstellen von Kleidung); es steht mit eigenen Zeilen im Inventar und bekommt ebenfalls eine Liste „nie ähnlich“. (Variante A, 6.12.2026) | Inhaber | – |
| 4.12.2026 | Rechtsform: Start mit Einzelgewerbe (Anmeldung ab 16./17.12.), erste Tests beobachten, bei höherer Nachfrage zügig auf eine UG umbauen. Vorschlag des Projekts für die Schwelle: zwei Monate hintereinander über 500 € Einnahmen aller Apps. Verkäufer im Store ist bis dahin der Name des Inhabers. | Inhaber | – |
| 4.12.2026 | Die Grenze „KI-Kosten: Ziel 5 %, bis 7 % geduldet“ gilt für den Durchschnitt der zahlenden Kunden; ein neuer Modelltest erst über 7 % oder bei einem deutlich günstigeren neuen Modell. Monatsgrenzen bleiben als Notbremse, bis 12.12. nicht ändern. | Projekt | 11.12. |
| 4.12.2026 | Modellwahl: zwei Aufgabentypen („Menge schätzen“, „Erkennen und Einordnen“), je ein Modell und eine Reserve, geschlossen am 12.12. Keine eigenen Modellvergleiche je App. | Inhaber | – |
| 4.12.2026 | Preise: bis zu 10 % unter dem Marktführer. Kalorienzähler 31,99/8,99 €, Wiederwert 39,99/7,99 €. Für Zutatenklar, Fundwert, Fangbuch, Fahrtenbuch wählt der Strang den Preis selbst nach der Preis-Regel (statt Karte beim Inhaber); der Inhaber sieht ihn als „Schon erledigt“ und kann widersprechen. | Inhaber (Regel), Projekt (Zahlen) | 11.12. |
| 4.12.2026 | Rechtstexte: nur Standard (Apples Nutzungsbedingungen, Datenschutz und Impressum je App an die echten Datenflüsse angepasst). Ein Abo bei einem Rechtstext-Dienst nur, wenn nötig, kurz vor Veröffentlichung. Keine Anwälte als Standard. Fremde Texte nicht kopieren. | Inhaber | – |
| 4.12.2026 | Heikle Funktionen ohne Fachprüfung bleiben aus (Kalorienzähler: Abnehmen aus). | Inhaber | – |
| 4.12.2026 | Bezahlte Messungen: Wiederwert und Zutatenklar zusammen bis 10 €, nur wo es die Qualität verbessert; vorher Zweck und Kosten in `docs/RUNDEN.md`. | Inhaber | – |
| 4.12.2026 | Autonomie: Leicht Umkehrbares entscheidet jeder Strang selbst (eigene Empfehlung plus Astra), mit Grund und Einspruchsfrist. | Inhaber | – |

- **Autonomie-Regel (Inhaber, 4.12.2026 10:37 UTC, dauerhaft):** Der Inhaber soll nicht der Engpass sein; etwa 95 %
  erledigt und entscheidet das Projekt selbst. Jeder Strang entscheidet selbst, was sich später leicht ändern lässt
  (Vorlieben, Namen, Preise, Reihenfolgen, Umfang einer ersten Fassung): mit der eigenen Empfehlung und Astra als
  Gegenstimme (Ausnahme: Zugang 2 entscheidet ohne Gegenstimme, `docs/UEBERGABE.md` Abschnitt 3). Wählen beide gleich, gilt es. Wählen sie verschieden, gilt die günstigere und leichter umkehrbare
  Möglichkeit, außer der Inhaber hat sich zu dem Punkt schon geäußert, dann gilt sein Wunsch. Jede solche
  Entscheidung steht mit Grund und Einspruchsfrist im Durchlauf (Teil „Habe ich entschieden“) und im Wochenbericht;
  die Arbeit läuft sofort weiter. Beim Inhaber bleiben: Geld, Verträge und Rechtliches, Geheimnisse, alles in seinem
  Namen, das Einreichen bei Apple, Ausnahmen von seinen eigenen Regeln, und Entscheidungen, bei denen eine schlechte
  Wahl dauerhaft viel Geld kostet. Zusätzlich zeigt der Durchlauf laufend, wo seine Mithilfe Tempo oder Gewinn
  bringt (auswählen, bewerten, filmen, etwas anfassen, das nur ein Mensch kann), vor allem vor einem Engpass.

- **Rechtstexte und Prüfungen ohne Anwalt als Standard (Inhaber, 4.12.2026 10:59 und 11:01 UTC):** Keine Kanzlei
  und kein Steuerberater als fester Schritt. Jede App startet mit dem Umfang und den Aussagen, die keine teure Prüfung
  brauchen. Nutzungsbedingungen: Apples Standard für alle Apps. Datenschutzerklärung und Impressum: Standard-Texte aus
  einem seriösen Generator oder Abo, je App an die echten Datenflüsse aus dem Datenblatt angepasst. Ein Abo kostet
  Geld und braucht das Ja des Inhabers (Karte im Durchlauf). Texte anderer Apps werden nicht kopiert: Sie gehören
  anderen und beschreiben fremde Datenflüsse; fremde Texte dienen nur als Liste, welche Punkte vorkommen müssen.
  Heikle Funktionen ohne Fachprüfung: Es gilt die Regel „Heikle Funktionen ohne Fachprüfung“ weiter unten (11:48 UTC):
  Im Zweifel startet die App ohne die Funktion. Die frühere Fassung von 11:01 UTC („gebaut, wählbar, nicht beworben,
  hinter einem Schalter“) gilt nicht mehr. Das Projekt gibt keine Rechtsberatung. Jeder
  Steckbrief (`APP.md`) nennt in ein bis zwei Sätzen, welches Restrisiko ohne Prüfung bleibt und welche Aussage
  deshalb nicht gemacht wird. Stand 4.12.: Kalorienzähler: Abnehmen bleibt aus (Entscheidung des Inhabers 11:48 UTC, siehe unten), Start mit
  Aufbauen, Halten, Körperumbau. Fahrtenbuch: keine Aussage „vom Finanzamt anerkannt“; offen bleibt, ob jede Regel der
  Finanzverwaltung getroffen ist. Zutatenklar: keine Aussage „zertifiziert“ oder „garantiert halal“; Fehler im
  Lexikon bleiben möglich. Fangbuch: Schonzeiten und Mindestmaße nur als unverbindliche Angabe mit Quelle.
  Wiederwert und Fundwert: Preise nur als grobe Orientierung, geringes Restrisiko.
- Nutzerdaten nur auf dem iPhone. Übertragen wird nur, was im Datenblatt der App steht. Ausnahmen entscheidet nur der
  Inhaber.
- Ehrliche Bezahlseite, kein Genauigkeits-Versprechen, keine gekauften oder erfundenen Bewertungen.
- Jede App hat eigenen Nutzen und eigene Aufbau-Variante (Apple 4.3). Keine zweite fast gleiche App unter anderem Namen.
- Geld, Verträge, Recht, Geheimnisse und das Einreichen bleiben beim Inhaber. Schlüssel trägt nur er bei GitHub ein,
  nie in den Chat, nie ins Repo.
- Seit 5.12.2026 (Dauerbetrieb, „Geltende Entscheidungen“) ist jede Karte nur Information: Keine Arbeit wartet auf
  eine Antwort, außer dem einzelnen Schritt mit Geld, Recht, Geheimnissen, Einreichen oder Handeln in seinem Namen.
  Fragen und Erledigungen für den Inhaber laufen gebündelt über den Durchlauf. Der Durchlauf hat drei Teile
  (Inhaber 4.12. 10:37 UTC): „Nur du“ (was nur er tun oder entscheiden kann), „Deine Hilfe bringt Gewinn“ (wo seine
  Mithilfe Tempo oder Gewinn bringt) und „Habe ich entschieden“ bzw. „Schon erledigt“ (je eine Zeile mit Grund und
  Einspruchsfrist). Je Karte Kurzgrund, Empfehlung, Link zur genauen Seite, Klick-Anleitung. Seit 4.12. trägt jede Entscheidungs-Karte zwei unabhängige Vorauswahlen: die
  eigene Empfehlung und die eines zweiten starken Modells (Astra) mit Grund, alle Karten eines Durchlaufs in einem
  einzigen Aufruf (Lauf 31: 18 Karten, 0,17 $). Jede Karte sagt, ob sie nebenbei geht oder Zeit braucht. „Hält den
  Plan auf“ steht nur dort, wo ohne den Inhaber wirklich ein Termin kippt (Geld, Recht, Schlüssel, Angaben bei Apple),
  mit Grund und Frist; ein Name oder Preis, der sich später ändern lässt, ist nicht kritisch. Ergeben sich
  Alternativen erst später, werden sie nachgetragen. Erledigungen gleicher Art werden zu einem Block gebündelt
  (lieber eine halbe Stunde filmen für mehrere Apps als mehrmals fünf Minuten). Jede Karte hat genau ein Feld für eigene
  Antwort, Ergänzung oder Frage, mit Mikrofon-Symbol, Bildschirmfoto und „Senden“; die Antwort kommt sofort in der
  Karte, so oft wie nötig, und die Unterhaltung wird im Projekt gelesen (Vorgabe 4.12.: kein eigener Hilfe-Bereich,
  keine Option „Ich brauche Hilfe“). Klick-Anleitungen nennen Knöpfe auf Deutsch und Englisch, weil Seiten beim
  Inhaber oft deutsch erscheinen (4.12.: „API-Schlüssel erstellen“ statt „Create API key“). Nach jeder Abgabe werden die Antworten ausgewertet, nicht wieder gezeigt (Inhaber, 4.12.2026 12:08 bis 12:11 UTC): Gelöstes verschwindet; aus einer Frage oder Ergänzung des Inhabers wird nur dann eine neue Karte, wenn nach dem Einarbeiten etwas offen bleibt oder die Deutung unsicher ist; alte Fragen und alte Kommentare erscheinen nie wieder. So wird die Liste Runde für Runde kürzer, bis sie leer ist. Eine gespeicherte Karte verschwindet sofort.
  Nach der Frist gilt die Empfehlung, außer bei Geld, Recht und Sicherheit.
- Kosten als Gesamtsumme bis zur Marktreife mit festem Ende oder je Nutzer und Monat, nie „je Test“.
- **Preis-Regel (Inhaber, 4.12.2026 11:56 UTC):** Jede Preis-Vorauswahl richtet sich nur nach den Branchenpreisen:
  Preise des Marktführers und seines Umfelds im deutschen Store sammeln (mit Datum), dann Jahr und Monat bis zu 10 %
  unter dem Marktführer ansetzen. Marktführer ist der größte direkte Mitbewerber mit derselben Kernleistung. Die Karte
  nennt Marktführer, dessen Preise und das Umfeld. Den Preis wählt der Strang selbst nach dieser Regel; weicht Astra
  ab, weil ein anderer Vergleich näher liegt, gilt die Autonomie-Regel. Der Inhaber sieht den Preis nur als Zeile
  „Schon erledigt“ mit Grund und kann widersprechen (Lauf 35: einig bei Kalorienzähler 31,99/8,99 € und Wiederwert
  39,99/7,99 €; uneinig bei Zutatenklar, Fundwert, Fangbuch, Fahrtenbuch). Kein Preis mehr mit der Begründung „kleine
  Aufgabe, kleiner Preis“.
- Rechtstexte, Nachtrag (Inhaber, 4.12.2026 11:50 UTC): Was Standard ist, wird übernommen. Ein Abo nur, wenn eine App
  ohne weitere Texte nicht fertig wird, und dann erst kurz vor der Veröffentlichung.
- **KI-Kosten und Modellwahl (Inhaber, 4.12.2026 11:12 bis 11:37 UTC):** Kein Monatsbetrag für Tests. Welche KI und
  welches Modell eine App nutzt, wird einmal durch wenige gezielte Tests an ein bis zwei Apps festgelegt und auf
  ähnliche Apps übertragen; nachgeprüft wird in Abständen, nicht je App neu. Günstige und kostenlose Modelle zuerst.
  Bei gleicher oder fast gleicher Güte gilt das billigere; mehr Geld nur bei sichtbar besserer Erkennung.
  **KI-Kosten je zahlendem Kunden (eine Regel für dieses Handbuch):** Ziel 5 % der Einnahmen im Durchschnitt der
  zahlenden Kunden, bis 7 % geduldet (11:57 UTC). Ein neuer Modelltest kommt erst, wenn der Durchschnitt über 7 %
  steigt oder ein neues Modell deutlich günstiger ist. Testkunden werden über
  Fotozahl und Testdauer begrenzt. Jeder Vorschlag an den Inhaber, der Geld kostet, sagt zuerst: Was bringt es, geht
  es billiger, geht es anders.
- **Schluss mit Modellvergleichen (Inhaber, 4.12.2026 12:01 UTC):** Die Modellwahl für die Fotoerkennung wird an ein
  bis zwei Apps einmal entschieden und dann übernommen. Zwei Aufgabentypen: „Menge schätzen“ (Kalorienzähler) und
  „Erkennen und Einordnen“ (Wiederwert; gilt auch für Fundwert, Fangbuch, Zutatenklar). Je Typ ein Modell und eine
  Reserve; geschlossen am 12.12.2026. Neu getestet wird nur, wenn eine App ihre Qualitätsprüfung nicht besteht oder
  wenn die Kostenregel oben es auslöst (Durchschnitt über 7 % oder ein deutlich günstigeres neues Modell). Jeder Test, der dem Inhaber gemeldet wird, nennt in einem
  Satz, wozu er dient und was sich für den Nutzer ändert. Google darf als zusätzlicher Arbeiter mitlaufen
  (Auswerten, Testen, Zuarbeit).
- Heikle Funktionen ohne Fachprüfung (Inhaber, 4.12.2026 11:48 UTC): Er will kein Risiko von Strafen. Abnehmen im
  Kalorienzähler bleibt ausgeschaltet, bis jemand vom Fach es angesehen hat. Für andere Apps heißt das: Im Zweifel
  startet die App ohne die heikle Funktion, statt sie unbeworben mitzuliefern.
- Zeit und Kosten zuerst messen: je Runde den größten Zeitfresser beseitigen (`docs/SCHLEIFE.md`).
- Modelle: stärkstes Modell für Kern, KI-Anweisungen, Urteile und Gewinner-Politur; günstigeres für Alltag und Menge.
  Was andere KIs gleich gut können (Videos ansehen, Sammeln, Vorsortieren), wird abgegeben; geführt und geprüft wird
  hier.

### Befunde und Regeln vom 4.12.2026 (Quelle: `docs/RUNDEN.md`)

- Die billigste Stufe (Gemini Flash-Lite) reicht nur für leichte Erkennung. Bei „Ist das Kleidung und welche?“ fiel sie durch (4 von 20 nicht erkannt, Streuung bis 73 %, Lauf 47330053924).
- Vorschau-Modelle nie als Hauptmodell: Gemini 3 Flash (Vorschau) wies 105 von 120 Anfragen mit „Dienst überlastet“ ab (Lauf 47330662361). Nur mit fester Reserve einsetzen.
- **Bildschirmaufnahmen des Inhabers (eine Regel; Schritt 2 und Teil D verweisen hierher):** Das Original liegt in
  seinem Drive (Freigabe „Jeder mit dem Link“, weil nur die CI es herunterladen darf), nie über iMovie verkleinert
  (der Export macht Querformat, schneidet oben und unten ab, die Schrift wird unlesbar; Teil D, 4.12.). Zerlegt wird
  es in der CI in Einzelbilder (Auftrag verschlüsselt in `qa/video/auftrag.enc`, Ablauf `.github/workflows/video-bilder.yml`).
  An das Prüfmodell (Astra) dürfen nur Bildfolgen gehen, die verschlüsselt sind und deren persönliche Angaben überdeckt
  sind (App-Umschalter, Fotomediathek, Konto-Seite, Nutzername; `docs/ERFAHRUNG.md` G3). Ungeschwärzte Aufnahmen und
  persönliche Angaben gehen nie an einen Anbieter und nie ins öffentliche Repo. Der Verbrauch hängt an der Zahl der
  Bildschirme, nicht an der Dateigröße. Der Drive-Link steht nicht im öffentlichen Repo; der zweite Zugang zerlegt
  nichts selbst (`docs/UEBERGABE.md` Abschnitt 3).
- **Zahl bei unsicherer Schätzung (Messlatte Nr. 38 und 38a; Teil D verweist hierher).** Drei Fälle:
  1. Kalorien in GainPlate (nur dort, Nr. 38a): eine gerundete Zahl mit „ca.“ und sichtbarem Hinweis am Ergebnis,
     keine Spanne, keine Sicherheitsstufe; Summen mit unbestätigten Foto-Schätzungen tragen „ca.“; Menge berichtigbar.
  2. Preise (Wiederverkauf, Fundstücke, Karten; Schritt 4, Inhaber 29.11.): grobe Spanne als „Orientierung“ plus Link
     zu echten verkauften Artikeln; der Nutzer setzt den Preis selbst, nur selbst gesetzte Preise zählen in Summen.
  3. Alle anderen geschätzten Zahlen (Nr. 38): in Worten, als grobe Klasse oder als ehrlich breite Spanne mit „etwa“
     und der Herkunft daneben; eine Spanne zählt nur, wenn ihre Breite gemessen ist oder als Annahme dasteht. Ohne
     Quelle heißt die Grundlage „Herkunft unbekannt“ (Schritt 5). Das gilt auch in Nebenansichten (Falle Fangbuch).
- Anleitungen für den Inhaber: jeder Schritt mit antippbarem Link zur genauen Zielseite und Minutenangabe; nie nur den Namen einer Seite nennen (Inhaber 4.12.).
- Durchlauf: nur zeigen, was der Inhaber noch selbst tun oder entscheiden muss; alles Abgeleitete als Zeile unter „Schon erledigt“ (Inhaber 4.12. 12:34 UTC).
- Anleitungen für den Inhaber, vollständige Form (er ist Einsteiger und verliert sonst Zeit mit Suchen): zuerst der
  Startpunkt als direkter Link und woran er erkennt, dass er richtig ist (Überschrift, ausgewählter Reiter); bei jedem
  Klick die Stelle auf dem Bildschirm (oben, unten, links, rechts, in welcher Leiste, Farbe und Form des Knopfes, was
  daneben steht); sagen, ob gescrollt werden muss; nach jedem Klick, was er danach sieht; Beschriftungen wörtlich,
  deutsch und englisch; dazusagen, ob iPhone oder Mac gemeint ist; am Ende eine Erfolgskontrolle („Geschafft, wenn
  …“) und was er tut, wenn etwas anders aussieht (Bildschirmfoto schicken). Minuten je Schritt. Wer eine Oberfläche
  nicht sicher kennt, sagt das und rät nicht. Schlüssel und Passwörter trägt nur er selbst auf der Zielseite ein.
- **Entscheidungen an den Inhaber nie als nackte Chat-Karte (Inhaber 4.12.2026 13:34 UTC, „ein für alle Mal“).** Jede
  Entscheidung kommt als Karte im Fragebogen mit: worum es geht, in einfachen Worten ohne Fachwörter (statt „Repo“ und
  „Zweig“: „Bauplan bei GitHub“, „Arbeitskopie“); warum sie jetzt ansteht; Vor- und Nachteile; Empfehlung; eigenes
  Kommentarfeld (Text, Diktat, Bildschirmfoto). Ohne das kann er nicht entscheiden. Gilt für jeden Strang und jeden
  Zugang; andere Stränge geben ihre Frage an den führenden Strang, statt selbst eine Karte in den Chat zu stellen.
- Erledigungs-Karten brauchen immer die Wahl „Noch offen, bleibt stehen“. Ein „Erledigt“ des Inhabers wird
  nachgeprüft, wo das möglich ist (4.12.: Video stand trotz „Erledigt“ noch auf privat).
- Die Aufgabenliste des Inhabers ist vollständig: auch spätere Aufgaben mit Datum und alle Tempo-Hebel, bei denen er
  entscheidet. Reihenfolge: zuerst, was am meisten Tempo bei den geringsten Kosten bringt (Inhaber 4.12. 13:18 UTC).
  Jedes Häkchen hat ein eigenes Antwortfeld.
- **Fertigungsstraße und tägliche Überplanung (Inhaber 4.12.2026 13:55 UTC, dauerhaft).** Claude ist „Chefoptimierer“
  einer Fertigungsstraße für Apps: beste Qualität, effizient, vernünftige Kosten, möglichst wenig Zeit des Inhabers.
  Der führende Strang prüft täglich kurz (18:37 Wien, vor dem Tagesbericht: größter Zeitfresser des Tages und eine
  Gegenmaßnahme) und überplant alle drei Tage groß (ab 7.12.2026) mit diesen fünf Punkten; die Marktliste erneuert der
  Branchenreport-Strang wöchentlich am Sonntag:
  1. **Synergien:** Welche gleiche Arbeit fällt bei mehreren Apps an (Übersetzungen, Store-Texte, Rechtstexte,
     Prüfläufe, Klick-Anleitungen, Formulare des Inhabers)? Einmal machen und übertragen, Aufgaben des Inhabers zu
     einem Termin bündeln.
  2. **Effizienz:** größter Zeitfresser des Tages (Wartezeit auf Bau-Rechner, doppelte Arbeit zwischen Strängen,
     Rückfragen an den Inhaber) und eine Gegenmaßnahme.
  3. **Arbeitsschritte fortschreiben:** Was Tests und Runden gelehrt haben, geht noch am selben Tag in Teil C
     (Schritte) oder Teil D (Befunde), damit jede nächste App und jeder zweite Zugang es fertig vorfindet.
  4. **Kosten:** gleich gute, günstigere Verfahren und Modelle suchen (nur mit Messung, Regeln in Schritt 7;
     bezahlte Läufe nur mit Anlass). Verbrauch des Abos als Schätzung melden.
  5. **Zusammenspiel:** Was hat den Inhaber heute Zeit gekostet, was davon kann Claude übernehmen oder vereinfachen?
  Ergebnis: höchstens eine Zeile „Optimierung heute“ plus eine Zeile Verbrauch im Tagesbericht; Änderungen am Plan
  gehen an den Plan-Strang, neue Regeln ins Handbuch. Umkehrbares entscheidet Claude selbst (mit Grund und
  Einspruchsfrist), Geld, Recht, Geheimnisse und Einreichen bleiben beim Inhaber. Der Takt wird selbst überprüft:
  bringen drei Tage in Folge nichts Neues, wird auf alle zwei bis drei Tage gestreckt, und das steht im Bericht.
  Verbrauch: Claude kann den Stand nicht ablesen (5.12., `koordination/STATUS.md` „Wochenlimits“); gemeldet wird
  eine Schätzung, als solche gekennzeichnet. Die echte Zahl nennt der Inhaber auf Nachfrage, gebündelt einmal je
  Woche (`koordination/SOLL.md` „Auslastung der Wochenlimits“).
- **Mac des Inhabers als zusätzlicher Bau- und Testrechner (Inhaber 4.12.2026 14:08 UTC, gemeldet vom Koordinator,
  Umsetzung: Übersicht-Strang).** Ist sein Mac an, wird er zusätzlich zum Bauen und Testen genutzt: nur bei Bedarf und
  nur über den freigegebenen Ordner. Kein dauerhafter Bau-Läufer, solange der Bauplan bei GitHub öffentlich ist.
  Ist der Mac aus, gilt der Rückfall auf die GitHub-Rechner. Bei GitHub wird nichts Kostenpflichtiges eingeschaltet;
  das Budget für Bau-Minuten soll 0 $ mit Stopp sein (stellt nur der Inhaber ein).
  Wachbleiben (Inhaber 4.12.2026 18:44 UTC): Der Inhaber stellt einmal ein, dass der Mac am Netzteil nicht in den
  Ruhezustand geht, und lässt ihn am Ladekabel und aufgeklappt. Jede Bau- oder Test-Runde über die Gerätesitzung startet
  zusätzlich selbst `caffeinate -i` für die Dauer der Runde (ohne Admin-Rechte, kein dauerhafter Dienst) und beendet es danach.
  Gebaut wird nie im iCloud-Ordner, sondern in `~/Claude/neue-app` (flacher Klon des Sammelzweigs), Zwischenstände in `~/Claude/dd`.
  Nie zwei Bauten gleichzeitig (beide Zugänge nutzen denselben Ordner): Statusdatei `~/Claude/bau-status.txt` wird
  überschrieben, nie gelöscht (Löschen ist auf dem Mac gesperrt). Vor dem Bau lesen; steht „belegt <Zugang> <UTC-Zeit>“,
  jünger als 30 Minuten, und läuft laut `pgrep xcodebuild` ein Bau, warten. Sonst „belegt …“ schreiben, bauen, danach
  „frei <UTC-Zeit>“ schreiben. Das alte Verzeichnis `~/Claude/bau.lock` ist bedeutungslos. Die Gerätesitzung danach beenden.
  Stand 4.12.2026 (Probe-Bau GainPlate: 50 s, fehlerfrei): macOS 27.2.1, Xcode 27.2, Simulatoren iOS 27.2, XcodeGen
  unter `~/Claude/bin/xcodegen/bin/xcodegen` (nicht im PATH), am Netzteil schläft der Mac nie (pmset sleep 0), im Akku
  nach 1 Minute; Stromsparmodus am Netzteil an. Freier Speicher 190 GB.
  Anleitungen für den Inhaber nur mit Klicks, ohne Tastenkürzel.
- **Kontingent- und Modell-Regel (Inhaber 4.12.2026 14:16 UTC; Anlass: 50 % des Wochenkontingents nach 2 Tagen, weil
  Stränge dauerhaft auf dem teuersten Modell liefen).** Zusatznutzung ist kein Ausweg. Das zweite Abo (gebucht 4.12.2026 17:06 UTC, eigenes Konto, `docs/UEBERGABE.md`) hat ein eigenes Kontingent; die Bremse gilt je Konto.
  1. Modell (Claude wählt selbst, Inhaber 4.12. 14:17 UTC): laufende Pflege Opus 5.5; Mengenarbeit (Suchen,
     Abgleichen, Texte übertragen, Übersetzen, Prüfläufe) an Helfer mit Sonnet 5.5. Fable 5.2 nur, wo ein Fehler
     lange nachwirkt: großer Mehr-App-Plan, Konzept einer neuen App, Freigabe-Prüfung vor dem Einreichen,
     Apple-Ablehnung. Dann als eigener kurzer Strang mit klarer Frage, der nach dem Ergebnis endet; die Umsetzung
     macht wieder Opus. Jeder Strang prüft sein Modell zu Beginn jeder Runde und stellt selbst zurück.
  2. Sparen (*überholt 5.12.: „automatische Runden so selten wie möglich“*; Takt nach `koordination/STATUS.md`
     „Wachsein“, Teil E „Dauerbetrieb ohne Inhaber“): fertige Stränge ruhen; keine Doppelarbeit (ein Strang je
     Aufgabe); kurze Antworten; große Dateien nicht ohne Grund neu lesen; keine Bilder in Menge sichten, wenn eine
     Stichprobe reicht.
  3. Bremse *(überholt 5.12.2026 durch den Kontingent-Ausgleich, „Geltende Entscheidungen“ oben)*: Beide Konten
     werden gleichmäßig bis zum jeweiligen Zurücksetzen aufgebraucht, durch mehr Arbeit, nicht durch teurere Modelle.
     Ist ein Konto fast leer, macht es nur noch, was nur es kann; alles andere geht als Paket an das andere Konto.
     Den Verbrauch kann Claude nicht ablesen (`koordination/STATUS.md` „Wochenlimits“); Anzeichen „Grenze erreicht“
     sind Sitzungen, die mit Limit-Fehler enden. Die Zahl nennt der Inhaber auf Nachfrage, gebündelt einmal je Woche
     (`koordination/SOLL.md` „Auslastung der Wochenlimits“). Nennt der Inhaber eine Zahl, gilt sie sofort für alle
     Stränge. Früher: Bremse bei 50 % vor der Wochenmitte und bei 80 %, Ablesen im Chrome-Profil „Apps“.
- **Prüfschleifen bündeln (Inhaber 4.12.2026 17:00 UTC, Hebel 4 zur kürzeren Bauzeit).** Kleine Zwischenprüfungen
  nach jedem Teilschritt entfallen; geprüft wird gebündelt an festen Punkten: einmal nach dem Bau eines ganzen
  Pakets (Bau grün, Bildschirmfotos, Texte DE und EN) und gründlich am Ende vor der Test-Fassung (Messlatte,
  Prüfer-Strang). Astra-Prüfungen bleiben nur an den wichtigen Stellen (Konzept, Freigabe). Die Qualität darf nicht
  sinken: Ein Fehler, der erst in der Endprüfung auffällt und mehr als einen Tag kostet, kommt in Teil D, und die
  betroffene Zwischenprüfung wird wieder eingeführt.
- **Verwaltung macht Claude selbst am Rechner des Inhabers (Inhaber 4.12.2026 17:53 bis 17:54 UTC, dauerhaft).**
  Einstellungen bei GitHub und ähnlichen Diensten, Konten einrichten, Formulare und andere Verwaltung erledigt Claude
  selbst über Claude in Chrome bzw. die Bildschirmsteuerung seines Macs, nicht als Anleitung für ihn („echter
  Zeitfresser“). Was die Arbeitsumgebung über die Schnittstelle sperrt (z. B. Repo-Einstellungen), geht über seinen
  angemeldeten Browser. Tabu: private Fotos, Dokumente und Daten. Passwörter sieht und tippt Claude nie; er bleibt
  angemeldet, Chrome oder die Passwörter-App füllen aus; Touch ID, Handy-Codes, Geld und neue Konten bleiben bei ihm.
  Im Fragebogen steht nur noch, was wirklich nur er kann.
  Ort (4.12. 17:59 UTC): kein eigener Mac-Benutzer, weil der Inhaber Claude auch privat nutzt und die
  Bildschirmsteuerung nur im Benutzer geht, der gerade vorne ist. Stattdessen ein Chrome-Profil „Apps“ in seinem
  normalen Mac-Benutzer, mit der Claude-Erweiterung (Konto 1) und allen Arbeits-Anmeldungen (GitHub, Apple Developer
  und App Store Connect, Google, OpenAI, OpenRouter, Cloudflare, Firmen-Postfach). Claude arbeitet nur in diesem
  Profil; privates Chrome und privates Claude bleiben unberührt. Konto 2 nur in Firefox.
  Ab 4.12. 18:02 UTC (Inhaber): Alle Browser-Arbeit läuft nur im Profil „Apps“. Jeder Strang prüft bei jeder Aufgabe
  des Inhabers zuerst, ob Claude sie dort selbst erledigen kann, und nimmt sie dann aus Fragebogen und Plan. Beim
  Inhaber bleiben nur Passwort, Handy-Code/Touch ID, Geld, Verträge, Behörden und sein Ja zum Einreichen; bei jeder
  verbleibenden Karte steht, was Claude davon übernimmt. Bauen: Sein Mac baut mit, wenn er an ist, aber nur bei
  Bedarf über die Gerätesitzung (freigegebener Ordner, Bau auf Anstoß eines Strangs). Kein dauerhafter Dienst und kein
  GitHub-Läufer, solange das Repo öffentlich ist (Regel 14:08 UTC: sonst könnte fremder Code auf seinem Mac laufen);
  der Mac-Bauer bleibt aus, der Mac baut nur bei Bedarf über die Gerätesitzung (die Skripte `scripts/mac-bauer/`
  liegen nur auf Zweig `claude/project-thread-4szrjx`). Sonst GitHub-Macs; verteilt wird nach „was ist zuerst fertig“.
  Gebündelt (Inhaber 4.12. 17:56 UTC): nie wegen Kleinigkeiten um Fingerabdruck oder Anmeldung bitten. Er bleibt in
  Chrome angemeldet. Abgelaufene Anmeldungen und Schritte mit Touch ID sammelt Claude und zeigt sie höchstens einmal je
  Woche (oder bei echtem Bedarf) als eine Karte „Anmelde-Runde“ im Fragebogen, mit Liste der Seiten und je Seite der
  Stelle, an der er bestätigt. Passwörter ohne Fingerabdruck ausfüllen lassen wird nicht eingerichtet (Sicherheit).
  Erstes Beispiel 4.12. 17:57 UTC: Standard-Zweig auf `hebc7k` umgestellt und GitHub-Budget geprüft (alles schon 0 $
  mit Sperre), beides über seinen Chrome, nachgeprüft mit `gh api`.
- **Anleitungen stehen vollständig in der Karte selbst (Inhaber 4.12.2026 17:53 UTC).** Nie auf ein anderes Dokument
  verweisen („siehe Plan 5.2“): Er landete dort und wusste nicht, was zu tun ist. Jede Karte enthält Startpunkt,
  genaue Stelle je Klick, Minuten je Schritt und Erfolgskontrolle (Form oben, Skill „genaue-klick-anleitung“).


## Teil F: Was der Inhaber je App tut

Auftakt (Vorlage, Name, Länder), gezielt filmen nach Filmliste, Richtung ankreuzen, Testfassung am iPhone prüfen,
Rechtliches bestätigen, bei Preisen nur Einspruch, wenn er will (der Strang wählt sie nach der Preis-Regel), Ja zum Einreichen und zum Veröffentlichen. Art N zusätzlich: Konzeptfragen, Fach-
oder Rechtsprüfung, Konto und Vertrag bei Daten-Anbietern, Test im Alltag. Zeiten stehen im Portfolio-Plan des
Projekts (Schätzung); gemessene Zeiten werden hier nachgetragen, sobald drei Apps durch sind.

## Stand

| Datum | Anlass | Änderung |
|---|---|---|
| 2026-12-08 | PR 306 trotz Zurückhaltens eingemischt | Teil E: Zeile Einmischen und Zurückhalten (Pflichtprüfung) |
| 2026-12-08 | Doppelte Mac-Läufe beim Einmischen (9 an einem Tag) | Teil E: Einmischen mit [skip ci], force-cancel |
| 2026-12-07 | Entscheidung des Inhabers 11:35 UTC | Teil E Vorrang-Tabelle: Zeile App-Vorrang (Wiederwert vor GainPlate, GainPlate läuft weiter), Zeile Entscheidungen des Inhabers und Vorlauf |
| 2026-12-04 | Schlussprüfung durch Zugang 2 (Schätzung 75 %) und Probe 3 (17 von 18) | Fassung 0.4: Rangfolge im Kopf und in Teil E; Vorrang-Tabelle um Standard-Zweig, TestFlight, Neue Apps und Takt, Hochladen auf den Sammelzweig, Mac-Bauer, Modellvergleiche, Kaufart, Tagesbericht ergänzt; Schritte 7, 10, 11 angeglichen; Kontingent für Zugang 2; neue Seite `docs/ERSTER_TAG.md` |
| 2026-12-04 | Probe-Übergabe 2 (14,5 von 18) | Fassung 0.3: eine Regel je für KI-Kosten, Bildschirmaufnahmen, Zahl bei unsicherer Schätzung; Preis wählt der Strang; Kontingent liest Konto 1 selbst ab; Durchlauf in drei Teilen im Regeltext; Lesereihenfolge mit `ERFAHRUNG.md`; Teil D und Schritte 2, 4, 6, 10 angeglichen |
| 2026-12-04 | Vorgabe des Inhabers 10:37 UTC | Teil E: Autonomie-Regel; Durchlauf in drei Teilen (nur du, deine Hilfe bringt Gewinn, habe ich entschieden) |
| 2026-12-04 | Rückmeldung des Inhabers 10:13 und 10:23 UTC | Teil E: ein Feld je Karte mit Sofort-Antwort, Knopfnamen zweisprachig |
| 2026-12-04 | Vorgabe des Inhabers 10:08 UTC | Teil E: zwei Vorauswahlen je Karte, „nebenbei“ oder „braucht Zeit“, echte kritische Punkte, Bündeln gleicher Erledigungen |
| 2026-12-04 | Meldung Fundwert | Schritt 4: faire Grenze ohne Kernänderung zählen, Lücke bei Nachfragen |
| 2026-12-04 | Meldung Fangbuch | Schritt 5: Falle „Schätzwert als feste Zahl in Nebenansichten“ |
| 2026-12-04 | Meldungen Wiederwert, GainPlate, Fahrtenbuch | Schritte 1, 4, 5, 6, 9: Netto-Erlös klargestellt, Preis als Orientierung, Sicherheitsnetz im Code, Auswertung geht nie verloren, Kontrast-Zahlen, Fallen bei Mac-Rechnern, Fotos und Helfern; fünf neue Zeilen im Register |
| 2026-12-04 | Meldung Zutatenklar | Schritte 4, 5, 6: Weg ohne KI, „Herkunft unbekannt“, Rezept-Voreinstellungen fürs Design, drei Fallen |
| 2026-12-04 | Dauer-Vorgabe des Inhabers | Fassung 0.2: Eintragsregel, App-Arten, Schritte im Detail, Register der Befunde |
| 2026-12-04 | GainPlate im Bau | Fassung 0.1 aus `docs/LEHREN.md`, `docs/SCHLEIFE.md` und dem Portfolio-Plan |
