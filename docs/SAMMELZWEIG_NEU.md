# Neu im Sammelzweig (für alle App-Stränge)

Wer den Sammelzweig `claude/project-thread-hebc7k` einmischt, liest hier, was sich geändert hat. Neueste oben.

## 29.11.2026, 23:30 Wien — KEINE SCHEINZAHLEN (Messlatte Nr. 38)

Aus einem Foto geschätzte Größen (cm², Grad, Gewicht, Menge, Prozent, Preis) stehen nur in Worten, als grobe Klasse
oder als breite Spanne mit „etwa“ und Herkunft. Genaue Zahlen nur, wenn gerechnet, nachgeschlagen oder vom Nutzer gemessen.
Vergleiche über die Zeit nur zwischen Werten gleicher Herkunft, sonst „nicht vergleichbar“. Eine Vermutung nie als
Tatsache in Titel, Brief, PDF oder Teilen („Verdacht auf …“). Je App ein Test. Besonders betroffen: Pfotencheck, Rasenrat,
Handfest (Kosten), Formwerk, Haarbild, Lächelcheck, Fundwert, Kartenwert, Habgut. In der nächsten geplanten Runde
mitnehmen, kein eigener Lauf. Vorbild: Wandklar (Größenklasse statt cm²).

## 29.11.2026, 22:40 Wien — A17 MIT ABFANG-TEST BELEGEN (Muster GainPlate)

Der Prüfer wertet A17 (übertragen wird nur, was im Datenblatt steht) als erfüllt, wenn die App einen Abfang-Test hat:
Er fängt im Simulator jede ausgehende Anfrage ab und vergleicht sie Feld für Feld mit dem Datenblatt in `APP.md`
(Foto, Text, Suche, Barcode usw.). Vorlage: `Apps/GainPlate/Tests/DataSheetTests.swift`. Bitte in der nächsten
geplanten Runde jeder App übernehmen, kein eigener Lauf dafür.

## 29.11.2026, 15:50 Wien — STORE-TEXTE: KEINE FREMDEN MARKEN IN DEN STICHWÖRTERN

Gilt für jede `Apps/<Name>/STORE.md`: In den Stichwörtern (Keywords) keine fremden Marken, Plattform- oder App-Namen
(z. B. Vinted, eBay, Kleinanzeigen, ChatGPT, Yuka). Apple lehnt das nach Richtlinie 2.3.7 ab. In der Beschreibung nur
nennen, was am iPhone belegt ist (z. B. eine Übergabe an eine Plattform erst nach dem Gerätetest). Befund des Prüfers an Wiederwert.

## 29.11.2026, 11:50 Wien — KERN-DATEIEN NIE SELBST ZURÜCKSETZEN

- App-Stränge setzen `Packages/`, `proxy/` und `scripts/` nie selbst „auf Sammelzweig-Stand“ (kein `git checkout <alt> -- Packages`).
  Das hat am 29.11. zwei Kern-Korrekturen überschrieben. Immer nur `origin/claude/project-thread-hebc7k` einmischen.
- Fremde Bildschirmfotos (`docs/screenshots/<andere App>-*`) nicht mitschicken.

## 29.11.2026, 10:15 Wien — EIN OFFENER ZUSTAND BLEIBT ÜBERALL OFFEN (Messlatte Nr. 37)

- Unsichere, ungeklärte oder unbestätigte Ergebnisse erscheinen in keiner Folgeansicht als sicher (Zusammenfassung,
  Teilen, PDF, Export, Verlauf, Statistik, Summe, Ziel). Alle Ansichten lesen denselben Zustand und zählen dieselbe Grundmenge.
- Je App ein fester Testfall (bestätigt in beide Richtungen, „unklar“ in allen Ansichten). Sonst A12 höchstens „teilweise“.
- Reine Logik, keine KI-Läufe. Mit der nächsten ohnehin geplanten Runde mitnehmen, kein eigener Bau-Lauf.
- OpenAI-Guthaben seit 09:42 Wien leer: bis zur Freigabe im Sammelzweig keine KI-Läufe (Foto-Tests, Gegenlesen).

## 29.11.2026, 04:10 Wien — KERN-RUNDE 2032af4 (alle 27 Apps grün)
Neu im Kern, Einzelheiten in `docs/NEUE_APP_HINZUFUEGEN.md`:
- **Echtes Foto im Ergebnis-Bildschirmfoto:** `Resources/DemoPhotos/demo-scan.jpg` in die App legen (freies Foto, z. B. aus `qa/beispielfotos/<App>/`), dann wertet `-shotScan` dieses Foto aus statt der Farbfläche.
- Ruhige Bezahlseite mit Tarifen oben, Schild „Günstiger pro Monat“ nur bei echtem Vorteil, „Käufe wiederherstellen“.
- Zustimmung zur KI-Auswertung in drei Aussagen (neue Text-Schlüssel `consent.what/who/stays/details*`).
- `TabShell(scanTitle:)`, `CoreSettingsView(appSectionFirst:)`, `Marketplaces.<x>.proceeds(...)`, `BadgeStore` für eigene Abzeichen-Ansichten.
- Vermittler wertet ohne Zufall aus (temperature 0) und kennt je Rezept einen Nachschritt `finalize`.

## 29.11.2026, 03:55 Wien — KEINE BEZAHLTEN MODELL- ODER CHAT-VERGLEICHE (Messlatte Nr. 36, Entscheidung des Inhabers)
Bis zum Einreichen gilt für alle Stränge:
- **Keine bezahlten Vergleiche** gegen ChatGPT, andere Modelle oder Chats. Der Güte-Vergleich ruht bis vor dem Einreichen, kostet keine Punkte, bleibt aber Sperrpunkt für die Freigabe.
- **Foto-Tests nur für den eigenen Teil** (Anweisung an die KI, Verarbeitung der Antwort), nur nach Änderungen daran, kleine Sätze, günstiges Modell, nur die geänderte App.
- Von Nr. 24 läuft nur der kostenlose Teil (Tipper und Zeit gegen den Weg über einen neuen KI-Chat).
Text: `docs/MESSLATTE.md` Nr. 36.

## 29.11.2026, 00:25 Wien — BEISPIELFOTOS FÜR BILDSCHIRMFOTOS (Messlatte Nr. 31, Test-Strang)
Echte Fotos für Beispiel-Einträge kommen nicht mehr aus euren Umgebungen (Wikimedia ist dort gesperrt). Regel für alle:
- **Ablage:** `qa/beispielfotos/<App>/<name>.jpg` (Test-Zweig `claude/project-thread-3eas0q`), dazu `LIZENZEN.md` mit Lizenz, Urheber, Quelle.
  Nur gemeinfrei (CC0 oder Public Domain), vom Test-Strang einzeln angesehen: keine Marken, keine erkennbaren fremden Gesichter.
  Wiederwert hat eigene Fotos (`Apps/Wiederwert/Resources/Samples/`). Farbsaison und Lächelcheck bleiben bei Zeichnungen.
- **Laden:** Der App-Strang kopiert die Dateien unter demselben Namen in den eigenen Ressourcen-Ordner der App (z. B.
  `Apps/GainPlate/Resources/DemoPhotos/demo-oats.jpg`) und lädt sie wie bisher als Bundle-Bild, nur im Bildschirmfoto-/Demo-Modus.
  Kein Kern-Umbau, kein Laden aus `qa/` zur Laufzeit. LIZENZEN.md mitkopieren.
- **Wünsche:** Motiv und Dateiname dem Test-Strang melden; er trägt sie in `qa/beispielfotos/anfrage.json` ein (Linux-Lauf, keine Kosten).
- **Fertig:** Handfest (demo-wasserhahn), Pfotencheck (demo-hund, demo-katze), GainPlate (demo-oats), Rotstift (künstliche Heftseiten:
  demo-aufsatz, demo-rechnen, demo-englisch). In Arbeit: GainPlate Hähnchen/Skyr, Entdeckerfuchs, Fangbuch, Rasenrat, Fundwert,
  Bauchgefühl, Grünteller, Haarbild (nur ohne Gesicht).

## 29.11.2026, 01:25 Wien — BAU-REIHENFOLGE und weniger Mac-Last (scripts/changed_apps.sh, bitte übernehmen)
1. Wiederwert, Rotstift und GainPlate stehen in jedem Lauf vorn.
2. Ein App-Zweig, der einen neueren Kern einmischt, baut nur noch **seine eigenen Apps**. Alle Apps bauen nur der Kern-Zweig
   (vw10q6) und der Sammelzweig.
3. Einmisch-Commits und reine Unterlagen immer mit **[skip ci]**. **Nie pushen, solange ein eigener Lauf wartet** (jeder Push
   stellt den Lauf hinten an).

## 28.11.2026, 23:30 Wien — FAMILIEN UND CHAMPIONS (docs/PORTFOLIO.md „Familien und Champions“, Zustimmung des Inhabers)
Acht Familien. Je Familie wird zuerst der **Champion** perfekt, daraus entsteht ein Familien-Baustein im Kern, erst dann werden die
Geschwister umgebaut. Champions: Wiederwert (Kartenwert, Fundwert, Habgut) · Rotstift (Briefklar) · GainPlate (Grünteller, Ketoblick,
Restlos, Menüwahl) · Wandklar (Handfest, Pfotencheck, Rasenrat, Leichtraum) · Zutatenklar (Spurenfrei, Bauchgefühl) · Körper-Verlauf
offen (Formwerk, Haltungscheck, Haarbild, Lächelcheck) · Stilfaden (Farbsaison) · Fangbuch (Entdeckerfuchs).
**Geschwister:** keine großen Umbauten mehr, die der Baustein später ersetzt (Sammlung, Tagebuch, Fall-Akte, Verlauf); sinnvoll sind
Soll, Vorlagen-Blatt (jetzt für alle 27 Apps am Ende von `docs/branche/funktionen/<App>.md`), Rezept-Qualität und Fehler. Den Baustein
nicht selbst nachbauen. Neue Apps nur in Familien mit fertigem Champion.

## 28.11.2026, 23:05 Wien — REIHENFOLGE: erst Wiederwert ganz fertig (docs/SCHLEIFE.md „Reihenfolge: erst eine App ganz fertig“)
Zuerst wird **Wiederwert** nach allen Vorgaben zur Perfektion gebracht, danach **Rotstift** und **GainPlate**, dann die übrigen.
- Die Mac-Rechner gehören zuerst Wiederwert und dem Kern. Wartende Bau-Läufe anderer Apps, die sie aufhalten, werden vom
  Fortschritts-Strang abgebrochen; dein Stand wird später gebaut, nichts geht verloren.
- Alle anderen App-Stränge arbeiten nachrangig weiter (Soll, Vorlagen-Blatt, Code), **sammeln ihre Änderungen und starten höchstens
  einen Bau-Lauf je Runde**, am besten erst nach Wiederwert. Kein Push pro Kleinigkeit (jeder Push startet einen Mac-Lauf).
- Stände von Wiederwert und Kern kommen sofort in den Sammelzweig, TestFlight für Wiederwert so früh wie möglich.

## 28.11.2026, 22:50 Wien — DAUERAUFTRAG des Inhabers (docs/SCHLEIFE.md „Dauerauftrag und Ende“)
Alle Apps werden in Schleifen gegen den strengen Vergleich mit den Wettbewerbern überarbeitet, ohne Pause und über Nacht, bis
jede App bei Funktionen, Design und Nutzererlebnis so gut ist wie die besten ähnlichen Apps. Maß: Vorlagen-Blatt (Nr. 34) plus
Nr. 33 (Tipper, Zeit, Übergabe) und Nr. 31 (Design). Erreicht ist es erst, wenn der Prüfer es bestätigt.
**Meldung nach jeder Runde an den Fortschritts-Strang** („Alle 30 Apps fertigstellen…“): Abdeckung des Vorlagen-Blatts in
Prozent, die drei größten Lücken, nächster Schritt. Er trägt das in die Tabelle „Abstand zum Vorlagen-Blatt“ am Ende von
`docs/PORTFOLIO.md` ein. Fehlt das Vorlagen-Blatt des Funktionsvergleich-Strangs noch, nimm `docs/branche/funktionen/<App>.md`
und benenne die Vorlage-Apps selbst.

## 28.11.2026, 22:45 Wien — WICHTIGSTE VORGABE: „beste Vorlage“ (Messlatte 3.2 Nr. 34, Pizza-Regel des Inhabers)
Keine App wird im leeren Raum entworfen. Je App:
1. Die **zwei bis drei besten gleichen oder sehr ähnlichen Apps** als Vorlage nehmen.
2. Die **Summe ihrer Vorteile** als eigene Umsetzung übernehmen, ausdrücklich die Drumherum-Funktionen (Daten speichern und
   verwalten, Verlauf, Tagebuch, Ziele verfolgen, Auswertungen, Erinnerungen, Export), die Abläufe Schritt für Schritt und die Art
   der Darstellung. Keine 1:1-Kopie, kein fremder Code, keine fremden Bilder, Texte, Namen oder Marken.
3. Deren **Nachteile weglassen**.
4. Erst dann **Eigenes** obendrauf.
5. Oberfläche hochwertig, ruhig, modern, auf keinen Fall billig.

Klarstellung zu Nr. 24: Bei der reinen KI-Leistung muss die App nicht besser sein als ChatGPT, nur **nicht schlechter**; ihr Wert
ist Tempo, Einfachheit und Drumherum (Nr. 33).

**Jeder App-Strang** ergänzt in `SOLL.md` ein **Vorlagen-Blatt** (Vorlage-Apps; übernommene Funktionen und Abläufe mit Stand
„gebaut“/„fehlt“; weggelassene Nachteile; eigene Zusätze) auf Grundlage von `docs/branche/funktionen/<App>.md` und arbeitet die
fehlenden Punkte ab. **An keiner App wird angehalten**; die Listen in `docs/KOMPROMISS.md` ordnen nur die Reihenfolge des Einreichens.

## 28.11.2026, 22:25 Wien (Mac-Stau: Einmischen in den Sammelzweig mit [skip ci])
- Wer einen **auf dem eigenen Zweig grünen** Stand in den Sammelzweig einmischt, schreibt **`[skip ci]`** in die Merge-Nachricht.
  Sonst baut der Sammelzweig dieselbe App ein zweites Mal und belegt einen der 5 Mac-Plätze (16 solche Läufe wurden am 28.11. abgebrochen).
- Ändert der Stand ein Proxy-Rezept, danach `proxy.yml` von Hand starten (workflow_dispatch auf hebc7k) oder dem Übersichts-Strang Bescheid geben.
- Kern-Stände (`Packages/`) bauen alle Apps: nur gebündelt einmischen, nach grünen Kern-Tests.

## 29.11.2026, 03:55 Wien: Messlatte Nr. 36 (Inhaber 29.11. 02:39/02:40), gilt vor allem anderen hier
- **Keine bezahlten Modell- oder Chat-Vergleiche in der Testphase.** Kein App-Strang startet einen Direktvergleich (Nr. 24) mit
  ChatGPT/Claude/Astra über die API und keinen Modellvergleich. Der Workflow „Modellvergleich“ startet nur noch von Hand (Test-Strang).
- **Von Nr. 24 läuft nur der kostenlose Teil:** Tipper und Zeit (Hauptablauf im Simulator). Den Güte-Vergleich misst der Test-Strang
  einmal vor dem Einreichen mit dem Modell für die Veröffentlichung.
- **Foto-Tests nur für den eigenen Teil** (Anweisung an die KI, Verarbeitung der Antwort), nur nach einer Änderung daran, nur die
  geänderte App, kleine Sätze, Testmodell. Die KI-Testfotos laufen nie automatisch über alle Apps. Reine Rechnung (Preistabelle,
  Nachschritt) gehört in kostenlose Proxy-Tests mit festen Merkmalen.

## 28.11.2026, 22:20 Wien (Messlatte 3.2 nach dem iPhone-Test des Inhabers)
- **Messlatte 3.2** (`docs/MESSLATTE.md`). Neue Sperrpunkte für jede App:
  - **Nr. 24 Direktvergleich mit der allgemeinen KI:** zehn typische Fotos durch die App und durch ChatGPT oder Claude.
    Die App muss in 8 von 10 gleich gut oder besser sein und darf an keiner Aufgabe scheitern, die ihr Name verspricht.
  - **Nr. 26** Das Rezept darf die KI nicht auf einen Aufgabentyp einengen.
  - **Nr. 27** Alle Muss-Funktionen des Branchenführers aus `docs/branche/funktionen/<App>.md` in brauchbarem Umfang plus
    zwei eigene („eng bleiben die Aussagen, breit wird das Werkzeug“).
  - **Nr. 28** Sichtbar eigener Aufbau: Hauptbildschirm und Weg zum Ergebnis folgen der Aufgabe der App, nicht dem Baukasten.
- Weitere Vorgaben des Inhabers (Messlatte 3.2 Nr. 29 bis 32):
  - **Nr. 29** Der eine Hauptvorteil der App bestimmt ersten Bildschirm, Ablauf und Ergebnis (Wiederwert: ein Foto, Inserate für mehrere Plattformen).
  - **Nr. 30** Grundabläufe (Foto, Ergebnis erzeugen, bearbeiten, speichern, teilen) dürfen in keinem Schritt schlechter sein als bei den engsten verwandten Apps, sonst Sperrpunkt.
  - **Nr. 31** Designsprache hochwertig, ruhig, aufgeräumt in Richtung Apple-Stil mit eigenen Farbakzenten; Unterschiede über Aufbau, Kacheln und Farben.
  - **Nr. 32** Funktionsumfang ausreizen: Nachfragen zum Ergebnis, korrigieren und neu auswerten, Varianten, Export und Teilen. Keine eingeschränkte Fassung von ChatGPT.
- **Nr. 33 Spezialisiert, aber Spitzenklasse:** Maßstab ist Arbeitserleichterung bei der wiederkehrenden Hauptaufgabe, also weniger
  Tipper und weniger Zeit als ein neuer ChatGPT-Chat (auch mit ChatGPT-Abo). Jedes Soll hält fest: die eine wiederkehrende Hauptaufgabe,
  Zahl der Tipper bis zum Ziel beim zweiten Mal (mit Zielwert), was die App sich merkt (nichts doppelt fragen), Übergabe des Ergebnisses
  mit einem Tipper an den nächsten Schritt (Plattform, Mail, Karten, Kalender, Teilen, PDF). Nr. 27 heißt damit: alles, was zur
  Spezialität gehört, in Spitzenqualität, nicht möglichst viele Funktionen.
- **Reihenfolge der Arbeit für jeden App-Strang:** 1) Direktvergleich mit ChatGPT bestehen (seit Nr. 36: erst vor dem Einreichen, durch den Test-Strang) und Funktionslücken zum Führenden schließen,
  2) Aufbau und Führung, 3) Feinschliff.
- Neu: `docs/KOMPROMISS.md`, `docs/PORTFOLIO.md` (Vorschlag an den Inhaber, **noch nicht entschieden**: Pilot Wiederwert, dann Habgut).
- Das Foto-Modell (bisher gpt-5.4-mini) macht der Kern je Rezept wählbar, der Test-Strang vergleicht. **App-Stränge stellen nichts selbst um.**

## 28.11.2026, 21:20 Wien (Zutatenklar, Apple-Abläufe)
- Zutatenklar (Proxy-Rezept `halal`) ist im Sammelzweig. Der Proxy wird mit diesem Stand neu veröffentlicht.
- `apple-setup.yml` und `asc-abos.yml` starten bei push nur noch auf dem Sammelzweig; Einmischen in App-Zweige startet sie nicht mehr.
- Merges in den Sammelzweig mit `[skip ci]` veröffentlichen den Proxy **nicht**. Wer ein Proxy-Rezept ändert, ohne `[skip ci]` einmischen lassen.

## 28.11.2026, 20:55 Wien (TestFlight vom Sammelzweig)
- Die funktionierende TestFlight-Signierung (u2jka9) ist im Sammelzweig: `testflight.yml` kann jetzt jeder Strang direkt von
  hebc7k starten. Neue Apps brauchen vorher App-ID (`apple-setup.yml`) und App-Store-Eintrag: beim Strang
  „Apple-Einrichtung über Chrome erledigen“ anfragen. Höchstens 4 TestFlight-Läufe gleichzeitig.

## 28.11.2026, 20:35 Wien (Entscheidung des Inhabers: 7 Tage gratis, dann Abo)
- **Standard für alle Apps: 7 Tage kostenlos testen, danach Abo.** Kern ist umgestellt (vw10q6, e1fddd2), kein Wochen-Abo mehr.
- In `Apps/<App>/Sources/Recipe.swift` überall `trialDays: 7` setzen und `weeklyID` entfernen; Texte mit „3 Tage“ /
  „3 days“ (DE + EN) anpassen. Stand Sammelzweig 20:35:
  - noch `trialDays: 3`: Fundwert, GainPlate, Kartenwert, Menüwahl, Rasenrat, Restlos, Rotstift, Stilfaden, Verkaufsklar, Wiederwert
  - noch `weeklyID`: zusätzlich Briefklar, Formwerk, Handfest, Pfotencheck, Wandklar
  - Apps nur auf eigenem Zweig: selbst prüfen.

## 28.11.2026, 20:30 Wien (Vorgabe des Inhabers: OpenAI sparsam)
- Astra nur noch an wichtigen Stellen: **Konzept-Gegenlesen und Freigabe-Prüfung**. Keine Routine-Zweitprüfung der
  Bildschirmfotos, keine doppelten Läufe desselben Stands. Selbstprüfung und Bewertung macht Claude.
- Täglicher Bericht an den Inhaber um 8 und 19 Uhr (Wien), gepflegt vom Übersichts-Strang.

## 28.11.2026, 20:25 Wien (Funktionsvergleich, Rundgang, Freigabesatz)
- **Funktionsvergleich für alle Apps** (aa9p4i): Tabellen in `docs/branche/funktionen/`, je App ein Block
  „Funktionsvergleich“ in `Apps/<App>/SOLL.md` bzw. `docs/soll/<App>.md`. Jeder Strang übernimmt die Punkte unter
  „Ins Soll aufnehmen“ in sein Soll und baut sie. `docs/soll/Moebelwert.md` gilt als Zusatz zu Fundwert.
  Spurenfrei muss sich im Einstieg klar von Menüwahl und Zutatenklar trennen (Regel 4.3). Lehren: `docs/ERKENNTNISSE.md`.
- **Rundgang** (`qa/anfrage.txt`): neue Namen anhängen, die Zeile nicht ersetzen. Neue Anfragen warten jetzt, statt einen
  laufenden Rundgang abzubrechen.
- **Verdeckter Freigabe-Fotosatz** (13 Rezepte, verschlüsselt) läuft nur auf dem Test-Zweig 3eas0q; Ergebnisse nur als
  Zahlen in `docs/qualitaet/ki-freigabe.md`.
- Weitere Zusammenlegungen (Ernährung, Zutaten-Scanner, Stil) werden geprüft: **nichts davon umsetzen**, bis der Inhaber entschieden hat.

## 28.11.2026, 20:05 Wien (Vorgabe des Inhabers: nur Astra)
- Für Verbesserung, Funktionalität, Bewertung und Kritik der Apps wird als OpenAI-Modell **nur gpt-6.2-astra** verwendet,
  nicht gpt-6.2-sol (keine stille Rückfall-Lösung). Gesamtdeckel 50 € im Monat; wenn er absehbar nicht reicht, früh melden.
  Das Modell, das die Apps selbst für Nutzer verwenden (`proxy/wrangler.toml`), ist davon nicht betroffen.

## 28.11.2026, 20:00 Wien (27 statt 30 Apps)
- **Zusammenlegung** (Entscheidung des Inhabers, `docs/EINREICHEN.md`): **Wiederwert** ist Träger und nimmt Verkaufsklar
  („Inserat schreiben“) und Kaufradar („Angebot prüfen“) als Bereiche auf; Fundwert nimmt Möbelwert („Möbel“) auf. 27 Apps.
  Bauvorgaben: `docs/soll/Wiederwert-zusammengelegt.md`, `docs/soll/Fundwert-zusammengelegt.md`.
  Einreich-Reihenfolge (auch Vorrang beim Bauen): Kartenwert, Fundwert, Fangbuch, Wiederwert, Rasenrat, Rotstift.
- OpenAI-Guthaben ist aufgeladen, Deckel 50 € im Monat. KI-Testläufe trotzdem sparsam.

## 28.11.2026, 20:00 Wien (Kern-Runde 2, Teil 1 und 2)
- Beispielpreise auf der Bezahlseite bei `-showPaywall YES` (A3/A4 an Fotos prüfbar).
- Test-Schalter `-qaPhoto` (Beispielfoto statt Kamera) und `-qaDateOffset` (`CoreClock.now`) für den Test-Strang.
- Profil in drei Ausführungen (richtet sich nach `Theme.backdrop`), Bezahlseite „Bühne“ je App verschieden.
- `scripts/check_strings.py` warnt bei „Alles bleibt auf deinem iPhone“ (nicht mehr ehrlich, siehe A17-Satz).
- Statusleisten-Fix in `scripts/screenshots.sh`. Alles ergänzend, keine App muss etwas ändern.

## 28.11.2026, 19:50 Wien (Messlatte 3.0)
- **Messlatte 3.0** (`docs/MESSLATTE.md`, Abschnitt „Fassung 3.0“). Neu je App in SOLL.md bzw. APP.md:
  1. **Freigabetest**: „Erkennbar / Schluss / Sperrfehler / Zielwert“; „nicht beurteilbar“ ist ein richtiges Ergebnis.
  2. **Ein enger, prüfbarer Anspruch** statt „besser als der Beste“, mit der stärksten Alternative (auch kostenlos oder ohne App).
  3. **Datenblatt**: jedes Feld, das das Gerät verlässt; urteilsfärbende Angaben nicht mitsenden.
  4. **Bedarfsblatt**: wer zahlt wofür, wie oft, Abo oder Einmalkauf.
  5. **Tabellen** mit Quelle, Stand und Ablaufdatum.
- Alle bisherigen Punktzahlen gelten als „nicht nach Fassung 3.0 bewertet“ und geben nichts frei.
- CLAUDE.md-Regel jetzt: Nutzerdaten „nur lokal gespeichert“.

## 28.11.2026, 19:25 Wien (b73a74e)
- **Messlatte 2.1** (`docs/MESSLATTE.md`): Pflicht-Belegfotos je App. „Steht im Code“ zählt nicht als erfüllt.
  Der Prüf-Strang „Apps unabhängig gegenprüfen“ hat Welle-2-Selbstnoten um 15 bis 25 Punkte gesenkt
  (`docs/qualitaet/gegenpruefung.md`). In der Fortschrittsübersicht zählt nur seine Zahl.
- **Neuer A17-Satz**: „von uns nicht gespeichert, nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten“.
- **Neue Marktfunde** je App unter „Neue Marktfunde (Runde 3)“ in `docs/soll/<Name>.md` bzw. `Apps/<Name>/SOLL.md`.
- **Test-Werkzeuge**: `qa/testfotos` (KI-Testfotos, Ablauf `ki-testfotos.yml`), Rundgang im Simulator nur über
  `qa/anfrage.txt` (App-Namen eintragen), Kennzahlen in `docs/qualitaet/kennzahlen.json`. Damit lassen sich A19
  und die Stufe „Gemessen“ belegen.
- **Wochen-Abo** (`weeklyID`) nur anbieten, wo das eigene Soll es ausdrücklich verlangt.

## 28.11.2026, 19:20 Wien (5af485a)
- **Kern-Runde 1**: Zustimmungs-Seite vor der ersten Auswertung (A21); `.planThenPaywall` zeigt die Bezahlseite erst
  nach dem ersten Ergebnis. Neue Standard-Fotozeile `3-zustimmung (-shotScan YES -shotConsent YES)` in
  `scripts/screenshots.default.txt`; bei eigener `screenshots.txt` übernehmen.

## 02.12.2026 abends (Fotos schneller)
- Fotos laufen nur noch in `screenshots.yml`, verteilt auf bis zu 5 Macs (Eingabe „teile“, Standard 4).
  „[fotos]“ in der Commit-Nachricht stößt das über den CI-Job „Fotos anstoßen“ an; „[fotos:3s,4-]“ macht nur
  Fotos, deren Name so beginnt (dann 1 Mac). Neuer Foto-Lauf bricht den alten desselben Zweigs ab.
- `scripts/screenshots.sh`: wartet je Foto, bis das Bild ruhig steht (höchstens 8 s statt fest 7 s; Analyse-Fotos fest 11 s),
  `SHOT_FILTER` (Namensanfänge) und `SHOT_PART` („k/n“) wählen aus.

## 02.12.2026 (Bau-Tempo)
- **Bildschirmfotos nicht mehr in jedem CI-Lauf.** Gemessen: Bauen+Testen 4–9 Min, Fotos 28–45 Min im selben Job.
<<<<<<< HEAD
<<<<<<< HEAD
  Fotos jetzt nur mit dem Wort fotos in eckigen Klammern in der Commit-Nachricht (Vorsicht: auch im Text der Nachricht zählt es), bei „Run workflow“ der CI oder über `screenshots.yml`
=======
  Fotos jetzt nur mit „[fotos]“ in der Commit-Nachricht, bei „Run workflow“ der CI oder über `screenshots.yml`
>>>>>>> 2556532585df67989abfde7a04b914df7b951a4b
=======
  Fotos jetzt nur mit dem Wort fotos in eckigen Klammern in der Commit-Nachricht (Vorsicht: auch im Text der Nachricht zählt es), bei „Run workflow“ der CI oder über `screenshots.yml`
>>>>>>> 6c13223daa46b55810301d864abc082e54ca2cde
  (dort jetzt auch der Wächter Ergebnis-Fotos). Bildfolgen für Prüfer/Gegenlesen also auf Abruf.

## 28.11.2026, 18:55 Wien (6d1df28)
- **Bildschirmfotos** entstehen im CI-Job „App bauen“ direkt nach dem Bau (nur bei push). Der Ablauf
  „Bildschirmfotos“ läuft nur noch per Hand. Pushes bündeln: es gibt nur 5 Mac-Server.

## 28.11.2026, 18:35 Wien (481894d)
- **Proxy** wird nur noch vom Sammelzweig veröffentlicht. Neue Rezepte wirken live erst nach dem Einmischen.
