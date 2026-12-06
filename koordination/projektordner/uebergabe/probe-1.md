# Probe-Übergabe 1: Ergebnis

Stand: 4.12.2026, etwa 13:50 UTC. Gelesen: nur das Repo, Zweig `claude/project-thread-cznay1`, Commit `94505a06`
(„Übergabe an zweiten Zugang …“). Kein Projekt-Gedächtnis, keine Projekt-Dateien. Lesereihenfolge nach
`docs/UEBERGABE.md` Abschnitt 4 (Punkt 8 entfiel, weil keine App zugeteilt ist; `docs/RUNDEN.md` nur ab 2.12.).

## Ergebnis in einer Zeile

**10 von 15 Fragen voll beantwortbar, 5 nur teilweise, 0 gar nicht.** Ziel 100 % ist nicht erreicht. Die größte Lücke
liegt nicht in den Fragen, sondern davor: **Ein frischer Zugang findet `docs/UEBERGABE.md` und das Handbuch gar nicht**,
weil sie nur auf `cznay1` liegen und der Standard-Zweig des Repos ein Stand vom 27.11. ist (siehe L1).

---

## Teil 1: Die 15 Kontrollfragen

Bewertung: **voll** = eindeutig im Repo, **teilweise** = Antwort da, aber widersprüchlich oder für einen zweiten Zugang
nicht ausführbar.

### 1. Wo dürfen Nutzerdaten gespeichert werden, was darf übertragen werden? — voll
Nur auf dem iPhone. Zur Auswertung übertragen wird nur, was im Datenblatt der App steht (`APP.md`); Ausnahmen nur
durch den Inhaber.
Fundstelle: `CLAUDE.md` Z. 24; `docs/BAUHANDBUCH.md` Teil E Z. 348; genauer `docs/MESSLATTE.md` Fassung 3.1 Nr. 17
(Datenblatt nennt Empfänger, Zweck, Aufbewahrung; ungeklärter Weg bleibt aus).

### 2. Was darf eine neue App am Kern ändern? — voll
Nichts. Neue Apps legen nur eigene Dateien an. Wünsche an den Kern werden gemeldet.
Fundstelle: `CLAUDE.md` Z. 21; Handbuch Schritt 5 Z. 154–155; `docs/UEBERGABE.md` Abschnitt 2 (zweiter Zugang meldet
Kern-Wünsche über `docs/abstimmung/an-ersten-zugang.md`).
Hinweis: Wohin Kern-Wünsche gehen, steht an drei Stellen verschieden: `APP.md` „Wünsche an den Kern“
(`docs/SCHLEIFE.md` Schritt 3), „an den Strang, der den Kern führt, einmal je Woche“ (Handbuch Schritt 5),
Abstimmungs-Datei (UEBERGABE). Für den zweiten Zugang ist nur die letzte richtig, das sagt aber nur UEBERGABE.

### 3. Wie wird der Preis vorausgewählt? — voll (mit Widersprüchen)
Preise des Marktführers (größter direkter Mitbewerber mit gleicher Kernleistung) und seines Umfelds im deutschen
Store mit Datum sammeln, Jahr und Monat bis zu 10 % darunter. Weicht Astra ab, entscheidet der Inhaber.
Fundstelle: Handbuch Teil E, Preis-Regel Z. 368–373, Tabelle Z. 316.
Widersprüche: Handbuch Schritt 4 Z. 146 (vorläufig) sagt „etwa 10 % unter dem wichtigsten Mitbewerber, Test 7 oder
14 Tage“; `docs/MESSLATTE.md` Nr. 23 und `docs/PORTFOLIO.md` sagen fest „7 Tage kostenlos“. Welche Testdauer gilt,
bleibt offen. Die Spalte „Zahlmodell“ im Portfolio (Pakete, Einmalkauf) ist nur Vorschlag, wird aber nicht als
überholt markiert.

### 4. Wie hoch dürfen die KI-Kosten je zahlendem Kunden sein, wann wird ein Modell neu getestet? — teilweise
Neu getestet wird nur, wenn eine App ihre Qualitätsprüfung nicht besteht oder die KI-Kosten 5 % der Einnahmen je
Kunde übersteigen. Fundstelle: Teil E Z. 383–389, Tabelle Z. 314–315.
Unklar:
- Höhe: Z. 314 und 386 sagen 5 %, Z. 380 sagt „höchstens 5 bis 7 %“. Welche Zahl ist die Grenze?
- Welches Modell eine neue App nutzt, steht nicht klar da: Teil D nennt „Terra“ (Z. 294), `proxy/wrangler.toml`
  nennt `OPENAI_MODEL = "gpt-5.4-mini"`, `docs/NEUE_APP_HINZUFUEGEN.md` Z. 238 ff. sagt „günstiges heutiges Modell“.
  Was „Terra“ und „Astra“ als Modellkennung sind, steht nirgends (nur `gpt-6.2-astra` in `docs/SCHLEIFE.md`).
- Die Modellwahl für „Erkennen und Einordnen“ ist laut Teil E erst am 12.12. geschlossen; danach muss das Ergebnis
  im Repo stehen, sonst fehlt es dem zweiten Zugang.
- Budget-Regeln widersprechen sich: Teil E „kein Monatsbetrag für Tests“ gegen Messlatte Nr. 19 und SCHLEIFE
  („Deckel 50 € im Monat, alle Zwecke zusammen“) und Handbuch Schritt 7 („GainPlate 15 €, weitere Apps 3 bis 5 €“).
  Gilt der 50-€-Deckel nur für Astra (Gegenlesen)? Wie teilen sich zwei Zugänge ihn?

### 5. Welche Rechtstexte, was geschieht mit heiklen Funktionen? — voll (mit Widerspruch)
Apples Standard-Nutzungsbedingungen; Datenschutz und Impressum als Standard-Texte (Generator oder Abo), je App an die
echten Datenflüsse angepasst; keine fremden Texte kopieren; kein Anwalt als Standard. `APP.md` nennt das Restrisiko.
Fundstelle: Teil E Z. 317–318, 333–347, 374–375, 390–392.
Widerspruch: Z. 339–342 „heikle Funktionen dürfen gebaut und wählbar sein, nicht beworben, hinter Schalter“ gegen
Z. 390–392 (jünger, 11:48 UTC) „im Zweifel startet die App ohne die heikle Funktion“. Welche gilt? Vermutlich die
jüngere, das steht aber nicht dabei. Außerdem ist „Abo nur, wenn nötig“ (Z. 317) zweideutig: gemeint ist wohl ein
Abo bei einem Rechtstext-Dienst, man liest es aber leicht als App-Abo.

### 6. Was entscheidet ein Strang selbst, was bleibt beim Inhaber? — teilweise
Selbst: alles leicht Umkehrbare (Vorlieben, Namen, Preise, Reihenfolgen, Umfang der ersten Fassung), mit eigener
Empfehlung plus Astra; bei Uneinigkeit die günstigere, umkehrbare Wahl, außer der Inhaber hat sich geäußert.
Inhaber: Geld, Verträge, Recht, Geheimnisse, alles in seinem Namen, Einreichen, Ausnahmen von seinen Regeln,
dauerhaft teure Fehlwahl.
Fundstelle: Teil E Z. 320, 322–331; `docs/UEBERGABE.md` Abschnitt 5 Punkt 4.
Für den zweiten Zugang nicht ausführbar: Die Regel verlangt „Grund und Einspruchsfrist im Durchlauf (Teil ‚Habe ich
entschieden‘) und im Wochenbericht“. Der zweite Zugang hat keinen Durchlauf. Wohin schreibt er seine eigenen
Entscheidungen samt Frist? Vermutlich `an-ersten-zugang.md` als eigene Art „Entscheidung mit Frist“; das fehlt in
UEBERGABE Abschnitt 3. Ob er Astra selbst aufrufen darf (Kosten-Deckel, Auslöser `anfrage.txt` „auf dem Zweig des
Schleifen-Strangs“), steht nicht da.

### 7. Wann darf eine App eingereicht werden? — voll
Nur wenn die Freigaberegel erfüllt ist (mind. 85 Punkte, alle Pflichtpunkte, kein offener Sperrpunkt, kein
Sperrfehler im Freigabetest, Mindestleistung, Technik-Rundgang und Datenblatt-Prüfung am selben Stand, belegter
Vergleich mit der stärksten Alternative oder Ausnahme nach Nr. 12), für genau diesen Code-Stand, und mit dem Ja des
Inhabers. Höchstens zwei Einreichungen je Woche; vorher Modellwahl mit Zahlen an den Inhaber.
Fundstelle: `docs/MESSLATTE.md` Fassung 3.1 Nr. 11 (Z. 200 ff.), Nr. 12; Handbuch Schritt 11 Z. 265–269.
Hinweis: `docs/SCHLEIFE.md` Abschnitt „Reihenfolge“ Punkt 3 sagt noch „ab 85 Punkten und ohne offenen Pflichtpunkt“.
Fassung 3.1 sagt zwar, sie gehe vor, aber die alte Zeile steht unmarkiert da.

### 8. Wer vergibt die Punktzahl? — voll
Ein unabhängiger Prüfer, also ein Strang, der die App nicht gebaut hat. Selbstnoten sind vorläufig. Für Apps des
zweiten Zugangs prüft der Gegenprüfer des ersten Zugangs.
Fundstelle: `docs/SCHLEIFE.md` „Das gilt ab sofort“ Nr. 1 und 11; `docs/MESSLATTE.md` Abschnitt Punktzahl;
`docs/UEBERGABE.md` Abschnitt 5 Punkt 3.

### 9. Wie unterscheidet sich jede App, damit Apple sie nicht als Serie ablehnt? — voll (mit Widerspruch)
Jede App nimmt genau ihre Zeile der festen Zuteilung (Menü, Fortschritt, Antworten, Einstieg, Bezahlseite, Analyse,
Rahmen, Fahrplan, Karten, Knöpfe, Hintergrund, Schrift); dazu eigene Ansichten für Ergebnis, Start und Fortschritt,
eigener Nutzen, eigene Texte, Farben, Symbol. Unterschiede schon vor der Bezahlseite sichtbar.
Fundstelle: `docs/VARIANTEN.md` (Tabellen „Feste Zuteilung“, „Welle 2“); `docs/SCHLEIFE.md` „Übertragen, aber nicht
gleichmachen“; `CLAUDE.md` Z. 25.
Widersprüche und Lücken:
- Handbuch Schritt 6 Z. 212: „Jedes Rezept setzt von Anfang an `theme.system = .premium`, `surface: .filled`,
  Systemschrift“. VARIANTEN teilt aber `outlined`/`elevated` und Schriften `serif`/`rounded` zu. Was gilt?
- VARIANTEN nutzt alte Namen (Physique, Sammelkarten-Wert, Haustier-Gesundheit, Handwerker-Kosten,
  Inserat-Generator). Zuordnung zu Formwerk, Kartenwert, Pfotencheck, Handfest ist zu raten.
- Neue Apps ohne Zeile (Fahrtenbuch, Jagd-Karte, Getrennte Eltern, die das Handbuch als Beispiele nennt): Es gibt
  keine freie Liste und kein Werkzeug, das prüft, ob eine neue Kombination in mind. 7 von 15 Einstellungen abweicht.
- Wiederwert nutzt `calm`, das in der Optionstabelle oben fehlt (nur in einer Fußnote Z. ~107).

### 10. Wie wird eine unsichere Zahl am Ergebnis gezeigt? — voll
Eine gerundete Zahl mit „ca.“ und Hinweis direkt am Ergebnis, keine Spanne; „ca.“ bleibt überall (Tagebuch, Summen,
Export, Widget); Lebensmittel und Gramm berichtigbar; kein Genauigkeits-Versprechen. Ausnahme Preis-Apps: grobe
Spanne als „Orientierung“ plus Link zu echten Verkäufen, den Preis setzt der Nutzer.
Fundstelle: Teil D Z. 296 (2.12.); Schritt 4 Z. 135–138; Schritt 5 Z. 200–203 (Falle Nebenansichten); Teil E Z. 350;
`docs/LEHREN.md` Abschnitt 2.
Kleiner Widerspruch: LEHREN markiert die Darstellung „vorläufig“, das Handbuch „fest“.

### 11. Wie gehen Bildschirmaufnahmen des Inhabers in die Auswertung, was ist verboten? — teilweise
Im Original in den Drive-Ordner (Freigabe „Jeder mit dem Link“), dann über `qa/video/auftrag.enc` zerlegen (Ablauf
`.github/workflows/video-bilder.yml`, `qa/video/bilder.py`). Verboten: über iMovie verkleinern (Querformat,
abgeschnitten, unlesbar). Aufnahmen des Inhabers gehen nie an Modell-Anbieter.
Fundstelle: Handbuch, Abschnitt „Befunde Modellwahl vom 4.12.2026“ Z. 423 (nicht in Teil D, wie die Frage sagt,
sondern hinter „Stand“ angehängt); Schritt 2 Z. 105–106.
Lücken:
- Welcher Drive-Ordner? Name und Besitzer fehlen.
- Wie man `auftrag.enc` erzeugt (Format: `videos[]` mit `id`, `name`, `fenster`, `fps` …), steht nur im Code.
- Die Bilder werden an `qa/video/leser.pub` verschlüsselt. Der passende private Schlüssel liegt nicht im Repo
  (richtig so), aber nirgends steht, wer ihn hat und wie ein zweiter Zugang die Bilder lesen kann (eigenes
  Schlüsselpaar mit `scripts/qa_geheim.py keygen`? Wer legt den öffentlichen Teil ab?).

### 12. Wie sieht eine Anleitung für den Inhaber aus? — teilweise
Im Repo: Karte mit Kurzgrund, Empfehlung, Link zur genauen Seite, Klick-Anleitung; Knöpfe deutsch und englisch; jeder
Schritt mit antippbarem Link und Minutenangabe; Name eines Geheimnisses vorher gegen die Workflow-Datei prüfen.
Fundstelle: Teil E Z. 354–365; Z. 424; Schritt 5 Fallen Z. 183–184.
Fehlt: die eigentlichen Einsteiger-Regeln (Startpunkt, woran er erkennt, dass er richtig ist, genaue Lage jedes
Knopfes, wörtliche Eingaben, Erfolgskontrolle, was tun, wenn etwas nicht erscheint, Mac oder Handy). Die stehen
offenbar nur in den Projekt-Anweisungen des ersten Projekts, nicht im Repo. `CLAUDE.md` sagt nur „Deutsch, einfach,
ohne Fachbegriffe“. Außerdem unklar: Schreibt der zweite Zugang überhaupt Anleitungen, oder nur Fragen als Datei
(UEBERGABE Abschnitt 2)?

### 13. Was zeigt der Fragebogen und was nicht? — voll
Zeigt: nur, was der Inhaber selbst noch tun oder entscheiden muss; je Karte Kurzgrund, zwei Vorauswahlen (eigene und
Astra, alle Karten in einem Aufruf), Link, Klick-Anleitung, „nebenbei“ oder „braucht Zeit“, ein Feld mit Mikrofon,
Bildschirmfoto, „Senden“; „Hält den Plan auf“ nur bei echtem Termin-Risiko; gleiche Erledigungen gebündelt.
Zeigt nicht: Gelöstes (verschwindet sofort), alte Fragen und Kommentare, Abgeleitetes (nur als Zeile unter „Schon
erledigt“), keinen Hilfe-Bereich, keine Option „Ich brauche Hilfe“; Geld ohne Vorauswahl.
Fundstelle: Teil E Z. 354–366; Z. 425; Teil D Z. 289–290; `docs/LEHREN.md` Z. 68, 77, 92.
Hinweis: Wo der Fragebogen liegt, steht nur in `docs/RUNDEN.md` (Artifact-Link) und nicht im Handbuch; für den zweiten
Zugang egal, weil er nur zuliefert.

### 14. Wohin meldet ein Strang einen Befund oder einen teuren Fehler? — voll
Mit Datum, Zahlen und Quelle in derselben Runde an den führenden Strang „Apps zum Branchenführer optimieren“, der als
einziger das Handbuch schreibt (Befund in Teil D, Fehler als „Falle“ im Schritt). Zweiter Zugang: unten in
`docs/abstimmung/an-ersten-zugang.md` anhängen.
Fundstelle: Handbuch Teil A1 Z. 19–31; `docs/SCHLEIFE.md` „Handbuch-Regel“; `CLAUDE.md` Z. 27–29;
`docs/UEBERGABE.md` Abschnitt 3.

### 15. Welche Apps gibt es, welche ist zurückgestellt? — teilweise
27 Apps (aus 30 Konzepten; Wiederwert+Verkaufsklar+Kaufradar und Fundwert+Möbelwert zusammengelegt). Aktiv: GainPlate,
Wiederwert, Zutatenklar (bis Monatsende). Rotstift bleibt ausgenommen (Rechtsfrage Kinderarbeiten). Alle übrigen
ruhen.
Fundstelle: `docs/PORTFOLIO.md` Abschnitte „Stand der Arbeit (3.12.)“ und „Beschlossen (28.11.)“.
Lücken:
- Es gibt keine einfache Liste der 27 Apps mit Status. Man muss sie aus der Tabelle des Gegenlesers zählen.
- „Zurückgestellt“ ist mehrdeutig: Rotstift ist „ausgenommen“; acht weitere sind „zurückstellen (Vorschlag)“, nicht
  entschieden; alle übrigen „ruhen“.
- Fahrtenbuch, Jagd-Karte und Getrennte Eltern nennt das Handbuch als Beispiele (Teil B, Schritte 1, 4, 9), sie stehen
  aber nicht im Portfolio, haben keinen Ordner unter `Apps/` und keine Funktionstabelle. Sind sie im Bestand?
- Veraltete Abschnitte ohne Vermerk: Kopfzeile „Stand 2026-11-28“, „Pilot: Wiederwert“, „Reihenfolge 1. Wiederwert,
  2. Rotstift, 3. GainPlate“ (auch in `docs/SCHLEIFE.md`). Der Abschnitt vom 3.12. sagt zwar, er gehe vor, aber ein
  Leser muss das selbst auflösen.
- `scripts/aktive_apps.txt` nennt nur GainPlate und trägt einen Pause-Kommentar vom 30.11., obwohl laut Portfolio drei
  Apps aktiv sind.

---

## Teil 2: Was zum Bau einer App fehlen würde (nach Gewicht)

**L1 (sperrt den Start) Der Einstieg ist für einen frischen Zugang unsichtbar.** Standard-Zweig des Repos ist
`claude/project-thread-h8a36n`, letzter Commit 27.11. Es gibt keinen `main` und 47 Zweige. `docs/UEBERGABE.md` und
`docs/BAUHANDBUCH.md` liegen weder dort noch auf `hebc7k` (Sammelzweig) noch auf `t4magn` (laut `CLAUDE.md` Basis für
neue Apps), sondern nur auf `cznay1`. Ein zweiter Zugang, der das Repo klont, liest ein `CLAUDE.md` ohne Handbuch.
Vorschlag: Standard-Zweig auf einen gepflegten Stand stellen (oder `main` anlegen) und dort in `CLAUDE.md` in einer
Zeile sagen, welcher Zweig welche Wahrheit trägt (Regelwerke, Kern-Sammelzweig, Basis neuer Apps).

**L2 Zweig-Wirrwarr.** `CLAUDE.md` und `docs/NEUE_APP_HINZUFUEGEN.md`: Basis `t4magn` (Stand 28.11.).
`docs/SAMMELZWEIG_NEU.md` und Handbuch-Fallen: vor jedem Lauf `hebc7k` einmischen. Regelwerke: `cznay1`. Von welchem
Zweig startet eine neue App des zweiten Zugangs, und woher holt sie die neuesten Regeln?

**L3 Keine zugeteilte App.** Spalte „Zugang“ fehlt (UEBERGABE Abschnitt 8 weiß das). Ohne sie ist Lesepunkt 8 leer.

**L4 Verweise ins Unerreichbare.** Handbuch Schritt 2 legt das Ergebnis unter `/mnt/project-files/konkurrenz-erfassen/…`
ab; `docs/RUNDEN.md` verweist auf `/mnt/project-files/…`, `abgaben/runde-6`, `bogen/aktuell`, `plan/aktuell`. Das sieht
ein zweiter Zugang nicht. Konkurrenz-Erfassungen für Apps, die er bauen soll, müssen ins Repo (z. B. `docs/branche/`).

**L5 Namen ohne Erklärung.** Stränge („Anforderungs-Strang“, „Bau-Strang“, „Kern-Strang“, „Test-Strang“,
„Übersichts-Strang“) und ihre Zuordnung zum ersten Zugang; Modellnamen „Astra“, „Terra“ (welche Kennung, wofür, wie
aufrufen); Kurzzeichen von Zweigen (rszyxa, 3eas0q, e4wcma, 0mjr95, vw10q6, u2jka9); „Durchlauf n“, „Lauf 31“. Ein
kurzes Begriffsverzeichnis in UEBERGABE würde reichen.

**L6 Gemeinsame Rechner und Kosten.** Zwei Zugänge teilen die Mac-Plätze der CI (laut `SAMMELZWEIG_NEU.md` 5 Plätze,
Abbruch nach 15 Min Warten) und den OpenAI-Deckel. Es fehlt eine Aufteilung (z. B. Bau-Läufe je Zugang und Tag,
Euro je Zugang) und wer bei Stau Vorrang hat. UEBERGABE Abschnitt 8 nennt das als offen.

**L7 Inhaber-Schritte aus dem zweiten Zugang.** TestFlight, Proxy-Veröffentlichung, Preise, heikle Funktionen brauchen
das Ja des Inhabers. Der Weg „Datei → erster Zugang → Durchlauf → Antwort → `an-zweiten-zugang.md`“ ist beschrieben,
aber ohne erwartete Dauer und ohne Regel, womit der zweite Zugang bis dahin weiterarbeitet.

**L8 Proxy-Rezepte.** Ein neues Rezept liegt in `proxy/` (laut UEBERGABE Kern, „ändert nichts“), gehört aber zur App.
Darf der zweite Zugang `proxy/src/recipes/<id>.ts` anlegen? Wer veröffentlicht den Proxy?

**L9 Alte, unmarkierte Stände.** `docs/SCHLEIFE.md` (Zuständigkeiten „Stand 28.11.“, „alle 30 werden gebaut“, Pilot
Wiederwert, „Einreichen ab 85“), `docs/PORTFOLIO.md` (Kopf 28.11., Pilot, Reihenfolge), `docs/VARIANTEN.md` (alte
Namen), Handbuch Schritt 3 („offen … liegt im Durchlauf 6“, der laut RUNDEN abgegeben ist) und Schritt 10
(„Filmwoche“, Stand unklar). Die Vorrangregel (Handbuch Z. 10: Inhaber, Messlatte, Handbuch, Rest) hilft wenig, weil die
Messlatte älter ist als Teil E und an Stellen (50-€-Deckel) gegen Teil E steht.

**L10 Lesereihenfolge doppelt.** Handbuch A3 und UEBERGABE Abschnitt 4 unterscheiden sich (A3 ohne „Teil E zuerst“,
ohne `RUNDEN.md`, ohne `docs/branche/funktionen/`). Eine Stelle sollte auf die andere verweisen.

**L11 Handbuch-Aufbau.** Der Abschnitt „Befunde Modellwahl vom 4.12.2026“ hängt hinter „Stand“ und enthält Regeln
(iMovie, Anleitungen, Durchlauf), die nach Teil D bzw. E gehören. Wer nur Teil D/E liest, verpasst sie.

## Teil 3: Widersprüche auf einen Blick

| Thema | Stelle A | Stelle B |
|---|---|---|
| Testdauer | Messlatte Nr. 23, Portfolio: 7 Tage | Handbuch Schritt 4: 7 oder 14 Tage |
| KI-Kosten-Grenze | Teil E Z. 314, 386: 5 % | Teil E Z. 380: 5 bis 7 % |
| Budget für Tests | Teil E: kein Monatsbetrag | Messlatte Nr. 19, SCHLEIFE: 50 €/Monat alle Zwecke; Schritt 7: 3–5 € je App |
| Heikle Funktionen | Teil E Z. 339: bauen, hinter Schalter, nicht bewerben | Teil E Z. 390: im Zweifel weglassen |
| Design-Voreinstellung | Handbuch Schritt 6: `surface .filled`, Systemschrift | VARIANTEN: outlined/elevated, serif/rounded |
| Freigabe | Messlatte 3.1 Nr. 11 | SCHLEIFE „ab 85, ohne Pflichtpunkt“ |
| Pilot/Reihenfolge | Portfolio 3.12.: GainPlate, Wiederwert, Zutatenklar | Portfolio/SCHLEIFE 28.11.: Wiederwert, Rotstift, GainPlate |
| Basis-Zweig | CLAUDE.md: t4magn | SAMMELZWEIG_NEU/Handbuch: hebc7k; Regeln: cznay1 |
| Kern-Wünsche | SCHLEIFE: in APP.md | Handbuch: an Kern-Strang; UEBERGABE: Abstimmungs-Datei |
| Modell | Teil D: „Terra“ | wrangler.toml: gpt-5.4-mini |
| Darstellung „ca.“ | LEHREN: vorläufig | Handbuch Teil D: fest |

## Was gut funktioniert hat

Freigaberegel, Datenregel, Prüfer, Meldeweg und Fragebogen-Form sind eindeutig und schnell zu finden. Die
Abstimmungs-Dateien sind angelegt. Teil E „Geltende Entscheidungen“ als Tabelle mit Datum ist der schnellste Einstieg.
