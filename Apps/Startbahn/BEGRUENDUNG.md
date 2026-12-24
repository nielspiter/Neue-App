# Avinota (Ordner Startbahn): Begründung je Bildschirm

Stand 18.12.2026 (Prüflauf grün: Bau + 60 Tests, Lauf 50261317787) · Regel: `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8–11 (Zweig `claude/project-thread-cznay1`).
Entscheidungsweg: [koordination/entscheidungen/flugtracker.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/entscheidungen/flugtracker.md).
Alles unten ist „von Claude entschieden (Empfehlung)“, solange Niels nichts anderes wählt. Jede Wahl kann geändert werden;
die Alternativen liegen als Bild bereit, einige auch als Schalter im Code.

Quellen: `SOLL.md`, `LEITBILD.md` (Flighty), `STORE.md`, `UEBERGABE.md`, `marke/namen.md`, `entwuerfe/abstimmung.md` (Claude + Astra,
drei Blindprüfungen), `entwuerfe/bewertung.md` und `entwuerfe/alt/bewertung.md` (Punkte je Variante), Code unter `Sources/`.

Bilder:
- **Gewählte Fassung:** echte Bildschirmfotos aus dem Simulator (`docs/screenshots/Startbahn-*.jpg`, Fotolauf 18.12.2026, Beispielflüge).
  Nachbildungen ohne Mac: `entwuerfe/gebaut/<bildschirm>.png`.
- **Aufbau-Alternativen:** `entwuerfe/bilder/hoehenluft-<bildschirm>-<n>.png`: n = 0 Nachzeichnung Marktführer Flighty, 1 = Variante A (gewählt),
  2 = Variante B, 3 = Variante C. Die Bilder zeigen den **Aufbau** im Vorgänger-Stil „Höhenluft“ (blau); der Aufbau ist in jeden Stil übertragbar.
- **Farb-Alternativen:** `entwuerfe/farben/<bildschirm>-<farbe>.png` (gleicher Bildschirm, nur andere Akzentfarbe).
- **Frühere Stile:** `entwuerfe/alt/bilder/` (Runde 1 „Bordkarte“ u. a.; seit dem Design-Standard vom 14.12. nicht mehr erlaubt).

Ehrlichkeit: Die Punktzahlen je Variante stammen aus Runde 1 (Claude + zweiter Bewerter); die Blindprüfungen der Runde 2/3 bewerteten
den ganzen gebauten Stand, nicht jeden Bildschirm einzeln.

---

## Teil 1 · Die ganze App

### Name: Avinota
- **Wahl:** Avinota („Aviation“ + „Nota“ = Aufzeichnung: das eigene Verzeichnis der Flüge). In allen 8 Sprachen gleich gesprochen.
- **Warum:** Arbeitsname „Startbahn“ ist deutsch und fiel durch (ein Name für 8 Sprachen). Gemeinsame Wertung Claude 17 + Astra 18 = **35**,
  Platz 1; „Paxly“ (Claude-Favorit, 18) ist im App Store schon vergeben. Websuche 15.12.: kein Treffer als App oder Marke.
- **Annahme:** Name ist markenrechtlich frei. Ähnlich klingen Avinode (Charter-Software) und Avinor (norweg. Flughäfen) → amtliche Recherche vor Einreichung (Hürde).
- **Alternativen:**
  - **JetFolio** (Claude 16 + Astra 18 = 34). *Wann besser:* wenn Avinota bei der Markenprüfung hängen bleibt oder der Name englischer klingen soll.
  - **Volmira / Boarda / Volaro** (15–17, ungeprüft). *Wann besser:* wenn ein weicher, romanischer Klang gewünscht ist.
- **Vorbereitet:** Name steht an genau vier Stellen: `project.yml` (`CFBundleDisplayName`), `Sources/Recipe.swift`, `Resources/*.lproj` (Texte), `STORE.md`.
  Ordner und Ziel heißen weiter `Startbahn` (für Kunden unsichtbar).

### Logo: Fallblatt-„A“
![Symbol](marke/symbol-avinota.svg)
- **Wahl:** ein „A“ in leichter Schrift, durch eine feine Fuge geteilt wie ein Fallblatt der Abflugtafel, zwei grüne Striche.
- **Warum:** Idee von Astra, von Claude übernommen: zeigt das Thema „Zeit und Abflug“, ist auf 60 px klar, hebt sich von Flugzeug-Symbolen
  (Flighty, Flightradar24) ab. Keine Silhouette, kein Globus.
- **Alternativen:** Bordkarten-Abriss mit Klappziffer (früheres Symbol, Runde 1, `entwuerfe/alt/`) – *besser*, wenn die Bordkarte die Marke tragen soll;
  „A“ aus einer Startbahn-Mittellinie (Idee aus `marke/namen.md`) – *besser*, wenn das Symbol noch ruhiger sein soll.
- **Vorbereitet:** `marke/symbol-avinota.svg` + `node marke/render_symbol.js` erzeugt das App-Symbol neu; Farbe steht im SVG oben.

### Grundstil: „Taktlinie“
![Start, gebaut](entwuerfe/gebaut/start.png)
- **Wahl:** Kühles Hellgrau #F7F9FC, weiße Karten mit feiner Linie, Schrift Onest (Text) und Outfit (Zahlen/Titel), große leichte Zeiten mit
  **Zweistrich-Doppelpunkt**, Umstieg als maßstäbliche Zeitachse. Ein einziger Akzent.
- **Warum:** Abstimmung Runde 2: Taktlinie (Astra) Claude 88 + Astra 89, Platz 1. Claudes „Höhenluft“ (89) wurde von Astra als „KI-Look“ gesperrt
  (blaue Pille, graue Kleinbeschriftung). Taktlinie hat ein eigenes Markenzeichen aus dem Nutzerproblem „Zeit“. Erfüllt DESIGN_STANDARD
  (hell, kühle Grundlage, moderne Grotesk, kein Beige, keine Serifen, keine Stempel).
- **Alternativen:**
  - **Höhenluft** (Claude): ![](entwuerfe/bilder/hoehenluft-start.png) Weiß + Kobalt, Geist. *Wann besser:* wenn es noch nüchterner und „iOS-typischer“ sein soll; Risiko: wirkt generisch.
  - **Sichtweite** (Astra, Platz 2 mit 80/84): *Wann besser:* wenn Grün großflächiger tragen darf (nach Design-Standard nur als Akzent erlaubt).
  - **Lagune** (Petrol): ![](entwuerfe/bilder/lagune-start.png) / **Startlicht** (Orange): ![](entwuerfe/bilder/startlicht-start.png) *Wann besser:* Lagune für ruhiger/kühler, Startlicht für sportlich-auffällig.
- **Vorbereitet:** Alle Stilwerte an einer Stelle: `Sources/Recipe.swift` (`Palette`, `Typo`), Bausteine in `Sources/Views/Brand.swift`.
  Ein Stilwechsel ist ein Tausch dieser Werte, keine Umbauten an den Bildschirmen.

### Farbe: Rollfeld-Grün #2F7A14
- **Wahl:** ein Akzent Grün (Kontrast 5,4:1 auf Weiß), Verspätung und Geld neutral in Tinte mit Wort statt Warnfarbe.
- **Warum:** Drei Blindprüfungen (62 → 66 → 64 Punkte) scheiterten vor allem an der Farbe: Himbeere lag zu nah an Pulsbuch/Pakuno,
  Orchidee an ManuLinea/Fonotinta. Grün ist die größte freie Lücke im Stilregister (Farbton 83–137°). Idee: grüne Mittellinien-Befeuerung
  der Rollwege = „freie Fahrt“; passt zu „Planmäßig“ und „Umstieg gut“. Design-Standard: Grün als Akzent erlaubt, nie als Fläche – so umgesetzt.
- **Annahme:** Niels mag Grün als kleinen Akzent (er hatte zu viel *grüne Flächen* beanstandet, nicht grüne Akzente).
- **Alternativen** (Start | Rechte):
  - **Schwarz/Monochrom:** ![](entwuerfe/farben/start-schwarz.png) ![](entwuerfe/farben/rechte-schwarz.png) *Wann besser:* wenn die App möglichst edel und farbneutral wirken soll (Flighty-nahe Ernsthaftigkeit).
  - **Fuchsia #C0177A:** ![](entwuerfe/farben/start-fuchsia.png) ![](entwuerfe/farben/rechte-fuchsia.png) *Wann besser:* wenn mehr Wärme gewünscht ist; Abstand zu Pulsbuch/Pakuno ist knapp.
  - **Bernstein #B45309:** ![](entwuerfe/farben/start-bernstein.png) ![](entwuerfe/farben/rechte-bernstein.png) *Wann besser:* wenn die Farbe an Flughafen-Beschilderung (Gelb) erinnern soll; wirkt warnender.
- **Vorbereitet:** `Palette.accent`, `Palette.tint`, `Palette.good` in `Sources/Recipe.swift` (hell/dunkel); Bilder mit `node Apps/Startbahn/entwuerfe/farben/render.js`.

### Bezahlmodell: Avinota Plus
- **Wahl:** Gratis: 3 kommende Flüge, Rechte-Prüfer, Logbuch, Bordkarte scannen. **Plus 19,99 €/Jahr oder 2,99 €/Monat, 7 Tage gratis**:
  unbegrenzt Flüge, Erinnerungen (Check-in 24 h, 3 h vor Abflug), Logbuch-Export (CSV). Kein Wochenabo.
- **Warum:** Flighty kostet 59,99 $/Jahr und ist auf Englisch; viele Bewertungen klagen über den Preis (`LEITBILD.md`). Der eigene Nutzen
  (Rechte-Prüfer) bleibt gratis, damit die App beim ersten Ärger hilft – das bringt Vertrauen und Bewertungen. Ehrliche Bezahlseite: nur Leistungen,
  die heute funktionieren (kein „Live-Stand“, solange keine Flugdaten-Quelle angebunden ist; Astra-Punkt 6).
- **Annahme:** Lizenzkosten der Flugdaten-Quelle passen in diesen Preis (sonst Preis anheben, siehe Datenweg).
- **Alternativen:** 29,99 €/Jahr + 3,99 €/Monat (*besser*, wenn die Flugdaten-Quelle mehr als ca. 0,40 € je Nutzer und Monat kostet);
  Einmalkauf 24,99 € ohne Live-Daten (*besser*, wenn die App dauerhaft ohne bezahlte Datenquelle bleibt).
- **Vorbereitet:** Preise und Kennungen `avinota.plus.yearly/monthly` in `Sources/Recipe.swift`; Gratis-Grenze `Plan.freeUpcoming` in `Sources/FlightData.swift`.

### Datenweg
- **Wahl:** Fassung 1: **nichts verlässt das iPhone.** Flüge, Sitz, Notizen, Logbuch in SwiftData auf dem Gerät; Bordkarte wird auf dem Gerät gelesen,
  der Name darauf nie gespeichert. Flugdaten: Beispielflüge, überall „Beispiel“ markiert, dazu Eingabe von Hand.
- **Warum:** Regel „Nutzerdaten nur lokal“; eine echte Flugdaten-Schnittstelle kostet Geld (Hürde) und ist Niels' Entscheidung.
  Die Quelle ist austauschbar gebaut (`FlightDataSource`), sodass der Wechsel eine neue Datei ist.
- **Alternativen** (für später, je mit Datenblatt-Eintrag „Flugnummer + Datum“):
  - **AeroDataBox** (über API-Marktplatz, ab ca. 0–30 $/Monat): *Empfehlung* für den Start, günstig, Zeiten/Gate/Terminal.
  - **FlightAware AeroAPI** (nutzungsabhängig, teurer): *besser*, wenn Zubringer-Flugzeug und genaue Prognosen wichtig werden.
  - **OpenSky Network** (frei): nur nicht-kommerziell erlaubt → für eine Bezahl-App ungeeignet.
- **Vorbereitet:** Protokoll `FlightDataSource` + `SampleFlightSource` in `Sources/FlightData.swift`; Tests prüfen den Austausch.

---

## Teil 2 · Je Bildschirm

### 1. Flüge (Start)
![Start](../../docs/screenshots/Startbahn-2-fluege.jpg) ![dunkel](../../docs/screenshots/Startbahn-10-fluege-dunkel.jpg) ![größte Schrift](../../docs/screenshots/Startbahn-8-fluege-groesste-schrift.jpg)
- **Nutzerziel:** Beim Öffnen sofort sehen: wann geht mein nächster Flug, von welchem Gate, reicht der Umstieg?
- **Warum so (Variante A „Nächster Abflug als große Zeit + Bordkarte“, 87 Punkte):** Flighty zeigt oben eine Karte und Kacheln; Avinota zeigt die
  **Zeit** groß und leicht (Zweistrich-Doppelpunkt), darunter die Bordkarte mit Sitz/Terminal und den **Umstieg als Zeitachse** (Ankunft → am Gate → Gateschluss)
  mit sichtbaren Annahmen. Abstand zu Flighty 6/6 sichtbar, 5/6 im Aufbau. Astra-Verbesserung 1 + 2 übernommen (Zeitachse, Status als Wort).
- **Annahmen:** Weg zum Gate 45 min, Gate schließt 20 min vor Abflug (stehen sichtbar unter der Achse).
- **Alternativen:**
  - **B · Abflugtafel zuerst** (83): ![](entwuerfe/bilder/hoehenluft-start-2.png) – gebaut, im Simulator: ![](../../docs/screenshots/Startbahn-2c-start-alternative-b.jpg) *Wann besser:* für Vielflieger mit vielen Flügen pro Woche.
  - **C · Reise als Fahrplan** (79): ![](entwuerfe/bilder/hoehenluft-start-3.png) *Wann besser:* für längere Reisen mit mehreren Umstiegen.
  - Zum Vergleich Flighty-Nachzeichnung: ![](entwuerfe/bilder/hoehenluft-start-0.png)
- **Vorbereitet:** Variante B ist **im Code umschaltbar**: Startargument `-startVariant board` (`StartVariant` in `Views/FlightsView.swift`);
  Bildschirmfoto `2c-start-alternative-b` in `screenshots.txt`.

### 2. Flug-Detail
![Detail](../../docs/screenshots/Startbahn-2b-detail.jpg)
- **Nutzerziel:** Alles zu einem Flug: geplant/erwartet, Terminal, Gate, Sitz, Band, Flugzeug, Zubringer-Flug, Herkunft der Angaben.
- **Warum so (Variante A, 87):** eine Zeit groß, darunter „wie geplant“ bzw. „geplant 12:55 · +15 min“ (Astra-Punkt 3); eine Infozeile Terminal · Gate · Sitz · Band;
  Zubringer als Zeile („Flugzeug kommt aus München, gelandet“) – das ist Flightys beliebteste Funktion, hier ohne Karte. Rechte-Prüfung direkt verlinkt.
- **Alternativen:**
  - **B · Große Kürzel, Tabelle** (Runde 1): ![](entwuerfe/bilder/hoehenluft-detail-2.png) *Wann besser:* wenn man am Flughafen nur schnell Gate/Kürzel ablesen will.
  - **C · Kurskarte**: ![](entwuerfe/bilder/hoehenluft-detail-3.png) *Wann besser:* wenn eine Karte gewünscht ist (näher an Flighty, mehr Akku/Daten).
- **Vorbereitet:** Bilder; die Bausteine (`FlapText`, `BoardingPassCard`, `TableRow`) sind dieselben, B wäre ein Umbau von ca. 1 Stunde.

### 3. Suche / Flug hinzufügen
![Hinzufügen](../../docs/screenshots/Startbahn-3-suche.jpg)
- **Nutzerziel:** Flug in höchstens 3 Tipps hinzufügen (SOLL P2).
- **Warum so (Variante A „Nummer, Tag, fertig“, 86):** großes Nummernfeld, Tageskarten gestern bis +6 Tage (gestern für Nachträge ins Logbuch und für die Rechte),
  „Anderer Tag“ mit Kalender (Astra-Punkt 7), Treffer als Zeile mit einem Knopf. Dazu **Bordkarte scannen** (Kamera oder Bildschirmfoto, alles auf dem Gerät) –
  das hat Flighty nicht, und es ist der schnellste Weg. „Von Hand“, wenn kein Treffer.
- **Annahme:** Datum ohne Jahr auf der Bordkarte → nächstliegendes Datum.
- **Alternativen:**
  - **B · Strecke statt Nummer**: ![](entwuerfe/bilder/hoehenluft-add-2.png) *Wann besser:* wenn viele Nutzer die Flugnummer nicht kennen (braucht Datenquelle mit Streckensuche).
  - **C · Scannen zuerst**: ![](entwuerfe/bilder/hoehenluft-add-3.png) *Wann besser:* wenn die meisten mit Bordkarte im Wallet kommen; heute als Knopf in A enthalten.
- **Vorbereitet:** Scan-Ansicht ist eigenständig (`Views/BoardingPassScanView.swift`) und kann als erster Schritt gezeigt werden.

### 4. Rechte (Fluggastrechte-Prüfer, eigener Nutzen)
![Rechte](../../docs/screenshots/Startbahn-4-rechte.jpg) ![größte Schrift](../../docs/screenshots/Startbahn-9-rechte-groesste-schrift.jpg)
- **Nutzerziel:** Nach Verspätung oder Ausfall wissen: steht mir Geld zu, wie viel, bis wann, und wie fordere ich es?
- **Warum so (Variante A, 92 – bester Bildschirm):** Betrag groß und leicht („voraussichtlich 600 €“), darunter „Ursache noch offen“ (Astra-Punkt 4), jede Bedingung
  als Zeile (Strecke im Geltungsbereich, Entfernung → Stufe 250/400/600 €, ≥ 3 h Ankunftsverspätung, 50-%-Kürzung, Frist „Richtwert Deutschland“), „Jetzt fordern“
  kopiert ein fertiges Schreiben. Fluggastrechte-Portale nehmen 20–35 % – hier kostenlos, ohne Daten weiterzugeben. Das ist der Grund, warum Avinota keine Kopie
  von Flighty ist (Apple 4.3).
- **Annahmen:** keine Rechtsberatung, deshalb überall „voraussichtlich“; Frist nach deutschem Recht (3 Jahre zum Jahresende) mit Hinweis auf andere Länder. Hürde: Texte vor Veröffentlichung juristisch prüfen lassen.
- **Alternativen:**
  - **B · Drei Fragen** (geführter Rechner): ![](entwuerfe/bilder/hoehenluft-rechte-2.png) *Wann besser:* für Flüge, die nicht in der App gespeichert sind.
  - **C · Offene Ansprüche (Summe)**: ![](entwuerfe/bilder/hoehenluft-rechte-3.png) *Wann besser:* für Vielflieger mit mehreren offenen Fällen.
  - Astra-Fassung „Taktlinie“: ![](entwuerfe/bilder/taktlinie-rechte.png)
- **Vorbereitet:** Rechner ist reine Logik (`Sources/Eu261.swift`, 20+ Tests); Liste der offenen Fälle steht bereits oben im Reiter (Teil von C).

### 5. Logbuch
![Logbuch](../../docs/screenshots/Startbahn-5-logbuch.jpg)
- **Nutzerziel:** Meine Flüge im Jahr: Kilometer, Stunden, Flughäfen, Länder, Airlines; als Liste exportieren.
- **Warum so (Variante A, 86, ohne Kasten):** eine große leichte Kilometerzahl, darunter eine **Erdlinie** mit einem Strich je Flug („einmal um die Erde“ = 40 075 km),
  dann Liste. Keine 2×2-Kacheln (Kein-KI-Look), keine Karte (Abstand zu Flighty Passport). Jahr-Umschalter gut sichtbar.
- **Alternativen:**
  - **B · Satz + Säulen je Monat**: ![](entwuerfe/bilder/hoehenluft-logbuch-2.png) *Wann besser:* wenn man sehen will, wann im Jahr man fliegt.
  - **C · Strecken-Stern**: ![](entwuerfe/bilder/hoehenluft-logbuch-3.png) *Wann besser:* wer Karten liebt (Flighty-Passport-Fans).
- **Vorbereitet:** Zahlen kommen aus `Logbook` (`FlightData.swift`), getestet; eine andere Darstellung braucht nur eine neue Ansicht.

### 6. Ich (Einstellungen)
![Ich](../../docs/screenshots/Startbahn-6-ich.jpg)
- **Nutzerziel:** Sprache (8 + „Wie das iPhone“), Erinnerungen, Aussehen hell/dunkel, Beispielflüge neu laden, Datenblatt, Abo verwalten.
- **Warum so:** Überschrift „Überblick“, App-Schrift, heller Grund; der Abo-Block kommt aus dem gemeinsamen Kern (`CoreSettingsView`) und darf von der App nicht
  geändert werden (Hinweis an die Steuerung gemeldet: Funkel-Symbol und Text „Auswertungen gehören zu Premium“ passen nicht zu einer App ohne Auswertungen).
  Ebenso duzt die Kern-Bezahlseite („Wenn du Mitteilungen erlaubst …“), während Avinota siezt – Kern-Sache, gemeldet.
- **Alternativen:** Einstellungen als iOS-Standardliste (*besser*, wenn Nutzer Einstellungen „wie im iPhone“ erwarten; wirkt aber generisch).
- **Vorbereitet:** –

### 7. Bezahlseite
![Bezahlseite](../../docs/screenshots/Startbahn-7-bezahlseite.jpg)
- **Nutzerziel:** ehrlich sehen, was gratis bleibt und was Plus kostet.
- **Warum so (Kern-Ausführung „Vergleich“ = Runde-1-Variante B „Tabelle Gratis/Plus“):** Gratis gegen Plus in Zeilen (3 Flüge gegen unbegrenzt,
  Erinnerungen, Export, Rechte-Prüfer in beiden ✓), Jahr und Monat, 7 Tage gratis, kein Wochenabo, keine Leistung, die es noch nicht gibt.
  Variante A (84, „Liste + Preis als Bordkarte“) war im Entwurf vorn; gebaut ist die Vergleichs-Ausführung, weil der Kern sie fertig und geprüft
  mitbringt (neue Apps ändern den Kern nicht) und sie den Gratis-Rechte-Prüfer am deutlichsten zeigt.
- **Alternativen:** **A · Liste + Preis** ![](entwuerfe/bilder/hoehenluft-plus-1.png) (*besser*, wenn es wärmer und weniger tabellarisch wirken soll; bräuchte eine eigene Ausführung);
  **C · Rechnung + Test-Zeitleiste** ![](entwuerfe/bilder/hoehenluft-plus-3.png) (*besser*, wenn man zeigen will, dass sich Plus schon mit einer Erinnerung lohnt).
- **Vorbereitet:** `paywall: .comparison` in `Sources/Recipe.swift` (`LayoutVariants`); jede andere Kern-Ausführung ist ein Wort Änderung.

### 8. Fragebogen (Einstieg)
![Fragebogen](../../docs/screenshots/Startbahn-1-fragebogen.jpg)
- **Nutzerziel:** in zwei Schritten verstehen, was die App kann.
- **Warum so:** Kern-Baustein `OnboardingFlow`, bewusst kurz: eine Erklärseite mit drei Punkten, eine Frage „Wie oft fliegen Sie?“ (Zähler oben, Zeilen statt Kacheln).
  Ohne Konto, ohne Mail-Zugriff (Flighty fragt nach dem Postfach – das vermeiden wir bewusst, SOLL „Vermeiden“).
- **Alternativen:** direkt zur Suche ohne Fragebogen (*besser*, wenn Messungen zeigen, dass Nutzer im Fragebogen abbrechen).
- **Vorbereitet:** Fragen in `Recipe.swift`, Einstiegs-Ausführung über `LayoutVariants`.
