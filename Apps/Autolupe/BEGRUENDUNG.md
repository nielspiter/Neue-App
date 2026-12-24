# Rondaro – Begründung je Bildschirm (Entscheidungsweg, Stand 18.12.2026)

Nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 9 (Zweig `claude/project-thread-cznay1`). Für jeden Bildschirm steht hier, was er leisten
soll, warum er so gebaut ist, welche Annahmen darin stecken, welche Alternativen es gibt und was davon schon vorbereitet ist.
Gebaut ist immer die bevorzugte Fassung (Zweig `claude/fahrzeugcheck-leitbild`, Ordner `Apps/Autolupe`, intern noch „Autolupe“).

**Bilder**
- Gewählte Fassung: Bildschirmfotos aus der echten App (Simulator, Beispiel-Bestand „VW Golf VII“), `docs/screenshots/Autolupe-*.jpg`.
- Alternativen im Aufbau: `entwuerfe/bilder/<bildschirm>-1…5.jpg`. Nr. 1 ist immer die Nachzeichnung des Marktführers (wird nie gebaut),
  Nr. 2 die gewählte Fassung als Entwurf, Nr. 3–5 die eigenen Alternativen. Alle im heutigen leichten Stil neu gezeichnet (Runde v2.3).
- Grundstile: `entwuerfe/bilder/stile.jpg` (Signal, Glasklar, Frischluft), Astras Entwürfe `entwuerfe/astra/*.png`, die fünf alten Stile `entwuerfe/alt/`.
- Alternativ-Stile in der echten App: `docs/screenshots/Autolupe-a1…a4-*.jpg` (per Schalter umgestellt, siehe „Vorbereitet“).

**Belege**
- Leitbild carVertical (DE 4,7★, ca. 2.000–2.850 Bewertungen; Umsatz 2025 ca. 75,8 Mio €), US: CARFAX (4,9★, ca. 368.000): `LEITBILD.md`.
- Videos: 44 Auswertungen (carVertical, CARFAX, Besichtigungs-Ratgeber von ADAC/DEKRA/TÜV), `docs/leitbild/videos/` auf cznay1.
- Punktzahlen: `entwuerfe/bewertung.md` (Gewichte A Hauptaufgabe 25, B lesbar 20, C ehrlich 15, D bewährter Ablauf 10, E eigenständig 20,
  F baubar 10; Claude + blinder Prüfer), `entwuerfe/bewertung-v2.md` (leicht und modern, zwei blinde Prüfungen), `entwuerfe/abstimmung.md` (Claude + Astra).
- Name und Symbol: `marke/einigung-name.md`, `marke/einigung-symbol.md`. Feste Zahlen mit Quelle: `ZAHLEN.md`.

---

## A · Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Name | **Rondaro** (Store: „Rondaro: Autocheck mit Fotos“, Untertitel „Gebrauchtwagen selbst prüfen“) | Platz 1 bei Astra und beim blinden Prüfer (18/20). „ronda“ = Runde/Rundgang in ES/IT/PT, passt zum Kern (einmal ums Auto). In allen 8 Sprachen gleich gesprochen, keine peinliche Bedeutung gefunden. | **Revisio** (Claude Platz 1): klingt in IT/ES amtlich, viele ähnliche Prüf-Software-Namen. **Panelo** (15/20): besser, falls Rondaro an der Markenprüfung scheitert. „Autolupe“: nur deutsch verständlich. | Anzeigename steht an einer Stelle (`Recipe.swift` + Texte `app.name`); Wechsel ca. 1 Stunde. Weitere Namen: `marke/namen-claude.md`. |
| Logo | Draufsicht eines Autos mit offenem Heck in einem Ring aus 12 Punkten (Mint auf Weiß) | Synthese aus Astras Idee „Das Auto ist die Strecke“ und Claudes 12-Punkte-Ring nach 3 Runden; Blindtest: einziges Symbol, das den Gang ums Auto zeigt; bei 60 px klar. | Astra A pur (ruhiger, aber „Punkt rätselhaft“), Sucherfront B, Rundsucher C, Standard-Auto Q (zu nah am Apple-Symbol). Vergleichsbild `marke/symbol-vergleich.png`. | `marke/symbol-rondaro.svg`, `marke/astra-idee-a.svg`; App-Symbol `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`. |
| Grundstil | **Frischluft**: Weiß, Flächen #F6F9F9, Systemschrift SF Pro, feine Linien, Akzent **Mint #00A88E** nur für Bedienung, **Korall #FF5A4E** nur für Mängel | Projektstandard (`DESIGN_STANDARD.md`, Vorbild Cal AI). Blinde Prüfung: ruhigste Fassung; Signal (Rot) wirkte wie Alarm, weil Marke und Warnung dieselbe Farbe hatten; Glasklar (Violett) = „KI-Standard“. Mint ist im Stilregister frei. Grün nur als Akzent, nie als Fläche. | **Signal** (Rot #F0442C auf Kühlgrau): besser, wenn die App „dringlicher“ wirken soll. **Glasklar** (Violett): nur, wenn ein ganz anderer Ton gewünscht ist. Astras **Freilauf** (schräge Zeichnung): eigenständiger, aber Grün fast als Grundton. Alte Stile (Prüfbericht, Nachtgarage, Plakette, Technikzeichnung, Kennzeichen) nach Projektstandard ausgeschieden. | Ein Schalter: `LupeStil` in `Sources/Style/Pruefbericht.swift` (8 Stile fertig), Startargument `-al.stil signal` usw. Bilder: `docs/screenshots/Autolupe-a1-garage-signal.jpg`, `-a2-garage-glasklar.jpg`, `-a3-garage-klassisch.jpg`. |
| Bezahlmodell | Gratis für immer: 1 vollständige Besichtigung, Fahrgestellnummer, Checklisten, Vergleich, gespeicherte Berichte. Danach Abo: Vorschlag 6,99 €/Monat oder 24,99 €/Jahr, 3 Tage gratis, kein Wochenabo | Ein Bericht beim Marktführer kostet 24,99–38,99 € einmalig. Käufer prüfen meist 3–6 Autos in wenigen Wochen, dafür passt ein Monatsabo. Ehrliche Bezahlseite (Ausführung „calm“) mit Vergleich gratis gegen Abo. | **Einmalkauf je Bericht** (z. B. 4,99 €): näher am Marktführer, aber ohne laufende Einnahmen bei laufenden KI-Kosten. **Nur Jahresabo**: einfacher, aber zu hohe Hürde für einen einmaligen Autokauf. **Wochenabo**: ausgeschlossen (wirkt unseriös). | Produkt-Kennungen `autolupe.premium.monthly/.yearly`, `trialDays: 3` und Gratis-Grenzen in `Recipe.swift`. Preise legt Niels in App Store Connect fest (`koordination/FUER_NIELS_AM_ENDE.md`). |
| Datenweg | Autos, Berichte, Notizen und Häkchen nur auf dem iPhone. Nur die Fotos einer Station gehen nach Zustimmung über den Vermittler (`proxy/`, speichert nichts) zur KI. Kein Konto. | Regel „nur lokal“ (CLAUDE.md) und Inhaber 14.12.: Daten verlassen das Handy nur als Kernfunktion und im Datenblatt. Der Marktführer verlangt ein Konto (Apple/Google) – für eine einmalige Besichtigung unnötig. | **Abgleich über iCloud** (2. Schritt, `SOLL.md`): besser für Nutzer mit iPad. **Historien-Daten eines Partners** (Unfälle, Kilometer aus Datenbanken): stärkster Zusatznutzen, kostet aber Geld und Vertrag (Hürde). | Alle Daten in einer Datei (`GarageStore`), damit ein iCloud-Abgleich ohne Umbau möglich ist. Amtliche Gratis-Abfragen (Rückrufe) schon als Links in der Fahrgestellnummer-Ansicht. |
| Aufbau-Variante | classic · segments · tiles · mittig · straightToScan · calm · checklist · none · timeline · filled · rounded/solid · grouped · default/heavy | Abstand ≥ 8 von 15 zu allen anderen Apps (`docs/VARIANTEN.md`), auch zum Fahrtenbuch. | Andere Menüleisten des Kerns (`.dock`, `.floating`, `.quiet`). | Eine Zeile in `Recipe.swift`. |

---

## B · Bildschirme

### 1 · Garage (Start)
![gewählt](../../docs/screenshots/Autolupe-2-garage.jpg)
- **Nutzerziel:** sofort sehen, wie es um das Auto steht, das man gerade anschaut, und mit einem Tipp weitermachen.
- **Warum so:**
  - Oben das Auto (Name, Erstzulassung, Kilometer, Preis), links eine große leichte Zahl „3 Befunde · 9 ohne Befund“, rechts die
    Draufsicht mit 12 Stationen (ausgefüllt = auffällig, gestrichelt = nachsehen). Darunter „Nachverhandeln, geschätzt 400–700 €“ und
    ein einziger Hauptknopf, der sich nach dem Stand richtet (starten / fortsetzen 10/12 / neuer Rundgang).
  - Gemeinsame Wahl Claude + Astra: Aufbau „Flanke“ (blinder Prüfer Platz 1 mit 38 Punkten, Astra Platz 2 mit 1 Punkt Abstand),
    `entwuerfe/abstimmung.md`. Der Marktführer startet mit einem leeren Nummernfeld und einem Kaufknopf – bei uns steht der Zustand vorne.
  - Die Verhandlungsspanne blieb trotz Astras Einwand: der Prüfer nannte sie den stärksten Nutzen; sie trägt „geschätzt“, die Begründung steht im Bericht.
  - Weniger Inhalt (Prüfer v2.2): Fahrgestellnummer und Zeitleiste liegen unter „Einzelheiten“.
- **Annahmen:** Man prüft meist ein Auto nach dem anderen; der Wechsel zwischen Autos reicht oben über „Garage · 1 von 3“.
- **Alternativen:**
  - [Prüfauftrag mit Nummer und Datenblatt](entwuerfe/bilder/garage-3.jpg) (77 Punkte): besser für Nutzer, die viele Fakten auf einmal wollen.
  - [Prüf-Zeitleiste](entwuerfe/bilder/garage-4.jpg) (69): besser, wenn mehrere Besichtigungen desselben Autos wichtig werden.
  - [Draufsicht groß](entwuerfe/bilder/garage-5.jpg) (78): besser auf großen iPhones, wenn die Karte das Hauptelement sein soll.
  - Astras [Freilauf](entwuerfe/astra/freilauf.png) und [Umlauf](entwuerfe/astra/umlauf.png); Nachzeichnung Marktführer [garage-1](entwuerfe/bilder/garage-1.jpg).
  - Untervariante Farbe: Signal/Glasklar (`docs/screenshots/Autolupe-a1/a2-*.jpg`).
- **Vorbereitet:** Die ältere „Prüfakte“-Fassung ist im Code (`GarageView.carFile`, mit `-al.stil pruefbericht` sichtbar, Bild `Autolupe-a3-garage-klassisch.jpg`; dort bricht der schwebende Startknopf auf schmalen Bildschirmen um – vor einem Wechsel nachbessern).
  Alle Zahlen kommen aus `GarageStore`/`Rules`, jede Anordnung kann sie nutzen.

### 2 · Rundgang (Foto-Station)
![gewählt](../../docs/screenshots/Autolupe-6-ergebnis.jpg)
- **Nutzerziel:** an jeder der 12 Stellen wissen, was man fotografieren soll, und gleich das Ergebnis der Station sehen.
- **Warum so:**
  - Heller Sucher mit Schablone (Umriss der Stelle) und einer kleinen Lagekarte „wo am Auto bin ich“; Stationen sind überspringbar,
    bis zu 4 Fotos je Station über den gemeinsamen Kern-Ablauf. Danach das Ergebnis der Station mit Sicherheitsstufe und Begründung.
  - Platz 1 „Sucher mit Lagekarte“ (92). Prüfer v2.2: Sucher hell statt schwarz, Schablone kräftiger.
  - Leitbild-Videos (ADAC/DEKRA-Ratgeber): Reihenfolge ums Auto, Spaltmaße und Reifen sind die häufigsten Fehlerquellen; die 12 Stationen folgen dieser Reihenfolge.
- **Annahmen:** Man steht neben dem Verkäufer und hat wenig Zeit – eine Aufgabe je Bildschirm, kurzer Hinweis, ein Auslöser.
- **Alternativen:**
  - [Prüfpunkte je Station](entwuerfe/bilder/rundgang-3.jpg) (77): besser für Gründliche, die jede Stelle abhaken wollen.
  - [Rundweg ums Auto](entwuerfe/bilder/rundgang-4.jpg) (74): besser, wenn die Reihenfolge frei sein soll.
  - [Vollbild-Sucher](entwuerfe/bilder/rundgang-5.jpg) (71): besser bei schlechtem Licht (mehr Bildfläche).
- **Vorbereitet:** Stationen, Schablonen und Reihenfolge liegen in `Sources/Model/Inspection.swift` (`StationID`), die Ansicht in `WalkView.swift`.

### 3 · Prüfbericht
![gewählt](../../docs/screenshots/Autolupe-3b-pruefbericht.jpg)
- **Nutzerziel:** in 10 Sekunden wissen: kaufen, nachverhandeln oder Finger weg – und was man den Verkäufer fragen muss.
- **Warum so:**
  - Urteil zuerst (ein Satz), dann die Befunde mit Sicherheitsstufe, Begründung und Frage an den Verkäufer, dann die Verhandlungsspanne
    und der realistische Preis; Reifen- und Kilometer-Streifen aufklappbar (Prüfer v2.3: Bericht entzerrt). PDF zum Teilen.
  - Platz 1 „Urteil zuerst“ (92). Bewertungen beim Marktführer klagen über „leere Berichte“ – bei uns steht oben, was es bedeutet.
  - Vertrauens-Bausteine des Kerns (Spanne, Sicherheitsstufe, Begründung) und der Hinweis „ersetzt kein Gutachten“.
- **Annahmen:** Käufer wollen eine Handlungsempfehlung, keine Rohdaten. Die Spanne ist bewusst breit und als „geschätzt“ markiert.
- **Alternativen:**
  - [Prüfprotokoll-Tabelle](entwuerfe/bilder/bericht-3.jpg) (85): besser, wenn der Bericht einem Händler oder einer Werkstatt gezeigt wird.
  - [Schadenkarte zuerst](entwuerfe/bilder/bericht-4.jpg) (80): besser für visuelle Nutzer.
  - [Verhandlungszettel](entwuerfe/bilder/bericht-5.jpg) (77): besser, wenn der Preis das Wichtigste ist.
  - Farb-Untervariante Signal: `docs/screenshots/Autolupe-a4-bericht-signal.jpg`.
- **Vorbereitet:** Rechenregeln getrennt von der Ansicht (`Rules.verdict`, `Rules.negotiation`, `Rules.realisticPrice`), Abschnitte einzeln in `ReportView.swift`; PDF-Erzeugung eigenständig.

### 4 · Menüleiste (hier auf „Checklisten“)
![gewählt](../../docs/screenshots/Autolupe-4-checklisten.jpg)
- **Nutzerziel:** jederzeit zwischen Garage, Berichten, Checklisten und Profil wechseln; ein laufender Rundgang ist nie verloren.
- **Warum so:**
  - Flache Leiste mit vier Reitern, ohne schwebenden Knopf. Der Start liegt als Hauptaktion in der Garage; läuft ein Rundgang,
    erscheint darüber eine schmale Zeile „Rundgang fortsetzen 10/12“.
  - Ursprünglich war Platz 1 ein beschrifteter Knopf über der Leiste (92). Die blinde Prüfung „leicht und modern“ (v2.2, Punkt 5)
    verlangte eine flache Leiste: der schwebende Knopf wirkte schwer. Checklisten mit Probefahrt, Papieren, Kaufvertrag und Fragen sind eigener Nutzen (beim Marktführer nicht vorhanden).
- **Alternativen:**
  - [Beschrifteter Knopf über der Leiste](entwuerfe/alt/bilder) (alte Fassung, im Code als `classicBar`): besser, wenn der Start auf jedem Reiter sichtbar sein soll.
  - [Startband](entwuerfe/bilder/menue-3.jpg) (83), [Startblock mit Zahl](entwuerfe/bilder/menue-5.jpg) (74).
- **Vorbereitet:** `LupeTabBar` hat beide Fassungen (`flatBar`, `classicBar`), Wechsel über den Stil-Schalter.

### 5 · Berichte und Vergleich
![gewählt](../../docs/screenshots/Autolupe-3-berichte-vergleich.jpg)
- **Nutzerziel:** zwei oder drei angeschaute Autos fair nebeneinanderstellen und das beste finden.
- **Warum so:** Gegenüberstellung mit Mini-Draufsicht und drei Kennzahlen je Auto (Befunde, Nachverhandeln, realistischer Preis),
  darunter alle Berichte. Platz 1 „Gegenüberstellung“ (92); Prüfer v2.3: luftiger, nur 3 Kennzahlen, Beschriftung 13 pt.
  Beim Marktführer gibt es keinen Vergleich – häufiger Wunsch in Foren, weil man mehrere Autos anschaut.
- **Annahmen:** Höchstens drei Autos gleichzeitig; mehr passt nicht lesbar auf ein iPhone.
- **Alternativen:** [Ankreuzen und vergleichen](entwuerfe/bilder/berichte-3.jpg) (78), [Rangliste nach Kosten](entwuerfe/bilder/berichte-4.jpg) (80, besser, wenn nur der Preis zählt), [Karteireiter](entwuerfe/bilder/berichte-5.jpg).
- **Vorbereitet:** Umschalter „Vergleich / Alle Berichte“ (`ReportsView`), Auswahl über `GarageStore.setCompared`.

### 6 · Fahrgestellnummer
![gewählt](../../docs/screenshots/Autolupe-3c-fahrgestellnummer.jpg)
- **Nutzerziel:** die Nummer per Kamera oder Tippen erfassen und sofort sehen, ob sie zum Inserat passt.
- **Warum so:** Nummer als eine ruhige Zeile ohne Kästchen, darunter die offline entschlüsselten Teile (Hersteller, Modelljahr, Werk,
  Prüfziffer) und der Abgleich mit dem Inserat. Kamera-Scan nach dem Vorbild aus den CARFAX-Videos (Lesefehler O/0, I/1 werden ausgebessert).
  Platz 1 „Entschlüsselt mit Abgleich“ (92). Beim Marktführer ist die Nummer der Einstieg zum Kauf eines Berichts – bei uns kostenlos und ohne Netz.
- **Annahmen:** Die Nummer ist für Laien kryptisch; die Übersetzung in Klartext ist der Nutzen, nicht die Nummer selbst.
- **Alternativen:** [Stellen-Tabelle](entwuerfe/bilder/fin-3.jpg) (79), [Typenschild](entwuerfe/bilder/fin-4.jpg) (73), [Ein Satz](entwuerfe/bilder/fin-5.jpg) (74, besser für sehr kleine Bildschirme).
- **Vorbereitet:** Entschlüsselung als reine Logik (`Sources/Model/Vin.swift`, `VinScan.swift`, mit Tests), Ansicht getrennt (`VinView`, `VinScannerView`).

### 7 · Profil
![gewählt](../../docs/screenshots/Autolupe-5-profil.jpg)
- **Nutzerziel:** Sprache, Einheiten (km/Meilen), Abo und Datenschutz finden – ohne Konto.
- **Warum so:** „Kein Konto – alles auf dem iPhone“ (87) als Botschaft oben, Sprache (Wie das iPhone + 8 Sprachen, sofort wirksam), Einheiten, Abo, Hilfe, Datenschutz. Der Marktführer braucht ein Konto mit Guthaben.
- **Alternativen:** [Gruppen](entwuerfe/bilder/profil-3.jpg) (74), [Prüfheft](entwuerfe/bilder/profil-4.jpg) (76), [Kompakt](entwuerfe/bilder/profil-5.jpg) (69).
- **Vorbereitet:** Profil nutzt den gemeinsamen Kern (`CoreSettingsView`); eigene Zeilen in `ProfileView.swift`.

### 8 · Bezahlseite
![gewählt](../../docs/screenshots/Autolupe-7-bezahlseite.jpg)
- **Nutzerziel:** ehrlich sehen, was gratis bleibt und was das Abo bringt.
- **Warum so:** Ausführung „calm“ des Kerns: Vergleich gratis/Abo Zeile für Zeile (Besichtigungen: eine gratis, mit Abo weitere bis zu 60 Auswertungen am Tag; alles andere in beiden), Testzeit 3 Tage klar genannt, kein Zeitdruck, kein vorausgewählter teurer Plan. Messlatte „ehrliche Bezahlseite“.
- **Alternativen:** Kern-Ausführungen der Bezahlseite (`LayoutVariants`): besser, wenn mehr Abschlüsse nötig werden (nur nach Messung).
- **Vorbereitet:** eine Zeile `paywall: .calm` in `Recipe.swift`.

### 9 · Fragebogen beim ersten Start
![gewählt](../../docs/screenshots/Autolupe-1-fragebogen.jpg)
- **Nutzerziel:** in wenigen Tipps zur ersten Besichtigung kommen.
- **Warum so:** Einstieg `straightToScan`: eine Begrüßung mit drei Sätzen und eine überspringbare Frage „Privat oder Händler?“ (ändert die Fragen an den Verkäufer im Bericht), Zustimmung zur KI-Auswertung, dann direkt das Auto-Formular (alle Angaben freiwillig).
- **Alternativen:** längerer Fragebogen (Budget, Fahrzeugart) – besser für spätere Empfehlungen, jetzt unnötig. Ohne Fragebogen direkt in die Kamera – schneller, aber ohne Erklärung des Rundgangs.
- **Vorbereitet:** Fragen in `Recipe.questions`, Einstieg und Fortschritt (`segments`, `tiles`) je eine Zeile.

### 10 · Dunkelmodus
![gewählt](../../docs/screenshots/Autolupe-8-garage-dunkel.jpg)
- Echtes Dunkel nach Projektstandard (kein Braun), Mint und Korall bleiben unterscheidbar.

---

## C · Was offen ist (ehrlich)
- Im Beispiel-Bestand steht „Eine Einschätzung aus 0 Fotos“, weil die Beispiel-Befunde keine echten Fotos haben; mit echten Rundgängen steht dort die richtige Zahl.
- TestFlight: Apple braucht den App-Eintrag in App Store Connect (nur Niels, ca. 3 Minuten; App-ID `com.nielspiter.autolupe` ist seit 18.12. angelegt).
- Markenprüfung „Rondaro“ (EUIPO, DPMA, USPTO, WIPO Kl. 9/42), Verantwortlicher in der Datenschutzerklärung, Preise: `koordination/FUER_NIELS_AM_ENDE.md`.
- Test mit echten Autos und Personen (Genauigkeit der KI bei Lack/Spaltmaß) vor dem Einreichen.
