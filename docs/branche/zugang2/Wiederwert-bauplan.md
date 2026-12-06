# Wiederwert: Bauplan jetzt / später / nie (Auftrag A-2026-12-05-10)

- Datum: 5.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5
- Quellen-Stände: Leitbild und Inventar `docs/branche/zugang2/Wiederwert-leitbild-inventar.md` (Zweig
  `claude/zugang2-wiederwert-a5` @ `87c3642c`); Methode GainPlate `Apps/GainPlate/AUFGABEN.md` und `APP.md`
  (`claude/project-thread-rszyxa` @ `b87f0d26`); Wiederwert heute `Apps/Wiederwert/APP.md`, `SOLL.md` (ganz gelesen,
  656 Zeilen) und Dateiliste `Apps/Wiederwert/Sources` (`claude/project-thread-hebc7k` @ `6847b757`).
- **Kein Bau vor der Freigabe:** Keine Oberfläche und kein Code für Wiederwert, bis Niels die nahe GainPlate-Fassung
  freigegeben hat (etwa 8.12.). Dieser Plan ist die Vorlage für danach.
- **Grenze:** Wie die Kleinanzeigen-App einen Bildschirm genau anordnet, ist nur aus Pressetext und Ratgebern belegt
  (Store-Bilder nicht lesbar, siehe Inventar). Spalte „nahe Fassung“ beschreibt den belegten Ablauf, nicht gemessene
  Abstände oder Farben. Vor dem Bau an der echten App gegenprüfen (Offene Punkte, Nr. 2).

## 1 Kurzfassung

Methode wie GainPlate: **Stufe 1 „nahe Fassung“** übernimmt Ablauf und Anordnung des Leitbilds (Inserat als ein Formular
von oben nach unten, Vorschau, Erfolgsmoment, Liste „meine Inserate“), aber mit eigenen Texten, eigenen Farben (Violett,
nie Kleinanzeigen-Grün), ohne fremde Logos oder Bilder. Alles hinter einem Schalter, ab Werk aus, nur für interne Tester;
keine Bilder davon in `screenshots.txt` (öffentliches Repo). **Stufe 2** (eigene Gestaltung) erst nach Niels' Ja.

Was Wiederwert schon hat, bleibt: Belegregel, Abhaken, „Dir bleiben“, Übergabe an drei Plattformen, Stapel, Fahrplan,
Einnahmen, Angebot prüfen (Teil 3). Der Abstand zum Leitbild liegt vor allem in der **Anordnung des Ergebnisses**, in einer
**Preisart** (Festpreis / Verhandlungsbasis / verschenken), einer **Vorschau wie für Käufer** und dem **Erfolgsmoment**.

Reihenfolge „jetzt“ (Arbeitspakete, je 30–120 Min, jedes einzeln prüfbar; „WW-N“ = Paket N):

1. **WW-1 Schalter und Gestaltungswerte (60–90 Min).** `Sources/NewSurface.swift` (Startargument `-newSurface YES`,
   ab Werk aus) und `Sources/Design/SurfaceStyle.swift` (Farben, Eckenradius, Knopfform, Kartenstil, Abstände an einer
   Stelle, Kern unverändert). Test `NewSurfaceTests`. Vorbild GainPlate P0 und P2.
2. **WW-2 Ergebnis als Inserat-Formular, Teil 1: Reihenfolge und Fotoleiste (90–120 Min).** In `ItemResultView` hinter
   dem Schalter: oben Fotoleiste mit allen 1–3 Fotos (Teil, Etikett, Mängel; Antippen vergrößert), dann Titel,
   Beschreibung, Angaben, Preis, Versand, unten ein fester Knopf. Bausteine bleiben (`ListingDraftSection`,
   `FactsCheckSection`, `ShippingSection`), nur neu gereiht. Test der Reihenfolge wie `ResultOrderTests`.
3. **WW-3 Ergebnis-Formular, Teil 2: Angaben als Auswahlzeilen (90 Min).** Marke, Größe, Zustand als Zeilen mit Wert
   rechts und Auswahl beim Antippen (Zustand als feste Liste der Plattform-Stufen). Belegregel bleibt: ohne Beleg oder
   Bestätigung steht „bitte wählen“, nie ein erfundener Wert. Tests in `HandoverTests`/`WiederwertTests` ergänzen.
4. **WW-4 Preisart (90 Min).** In `PriceChoice` neben dem eigenen Preis die Wahl Festpreis / Verhandlungsbasis /
   zu verschenken; geht in den Kleinanzeigen-Text („VB“), bei Vinted und eBay nur, wo sinnvoll. „Zu verschenken“ passt
   zum Urteil „spenden“. Kein KI-Preis. Tests für Text je Plattform und `export-faelle.json`.
5. **WW-5 Vorschau wie für Käufer (60–90 Min).** Vor „Inserat für … teilen“ ein Blatt „So sieht dein Inserat aus“: großes
   Foto, Titel, Preis mit Preisart, Text, Versand. Nur Anzeige, gebaut aus `Selling.handoverPayload` (dieselbe Quelle
   wie die Übergabe, also keine Abweichung möglich). Test: Vorschau = Teilen-Inhalt.
6. **WW-6 Erfolgsmoment nach der Übergabe (45–60 Min).** `AfterShare` als eigene Seite: „Übergeben, noch nicht
   online“, Knöpfe „Ja, ist online“, „Nächstes offenes Teil“, „Weiter fotografieren“. „Online“ setzt weiter nur der
   Nutzer. Bestehende Tests `AfterShareTests` erweitern.
7. **WW-7 Stapel-Zeilen wie „meine Inserate“ (90 Min).** In `StackView` hinter dem Schalter: Foto links, Titel, Preis
   (oder „Preis offen“), Stand und nächste Aufgabe; langes Drücken mit Bearbeiten, Als verkauft eintragen, Löschen
   (Vorbild GainPlate D17). Gruppen, Suche, Summe bleiben.
8. **WW-8 Texte und Diktat-Hinweis (30 Min).** Platzhalter `scan.describe` um „tippen oder diktieren“ ergänzen (das
   Tastatur-Mikrofon des iPhones geht schon, kein Kern-Umbau, `descriptionPrompt` ist im Rezept einstellbar). Alle neuen
   Texte DE + EN, `scripts/check_strings.py`.
9. **WW-9 Prüfen und vorzeigen (60–90 Min).** Selbstprüfung ohne Mac (Importe, Optionals), CI grün, privater Fotolauf
   der nahen Fassung, Liste „Das bitte ansehen“ für Niels, Eintrag „Fassung nahe“ analog `docs/gainplate-fassungen.md`.

Summe etwa 10–13 Stunden. WW-1 zuerst; WW-2 vor WW-3 bis WW-5 (gleiche Datei); WW-6 bis WW-8 sind unabhängig.

## 2 Tabelle je Bildschirm

Aufwand: S bis 45 Min, M bis 2 Std, L mehr als ein Paket. Ansicht = heutige Datei in `Apps/Wiederwert/Sources`.

| Nr. | Nahe Fassung zeigt (Leitbild Kleinanzeigen) | Wiederwert heute | Lücke | Aufw. | Vorschlag, Grund |
|---|---|---|---|---|---|
| K1 | Startseite mit Suchfeld, Kategorien, Ort | Stapel als Start (`StackView`, `NextUpCard`) | gewollt | – | **nie**: kein Marktplatz; Stapel ist der eigene Start |
| K2 | Anmelden vor dem ersten Inserat | kein Konto; Fragebogen und Zustimmung (Kern) | gewollt | – | **nie**: Daten nur auf dem iPhone, ohne Konto ist ein Vorteil |
| K3 | ein deutlicher Einstieg „Inserat beginnen“, mittig | Mittelknopf der Menüleiste (`RootView`, `TabShell` `.dock`), direkt zur Kamera | keine im Ablauf; Knopf der ersten Begrüßungsseite heißt fest „Weiter“ | S | **jetzt** (halten); Beschriftung ist Kern-Wunsch (Teil 4) |
| K4 | mehrere Fotos wählen (bis 20), Kamera oder Mediathek, Vorschaubilder | Kamera mit bis zu 3 Fotos (Teil, Etikett, Mängel), Mediathek im Kern; Fotos im Ergebnis nicht als Leiste | Fotoleiste im Ergebnis fehlt; Anzahl 3 statt 20 | M / L | **jetzt** Fotoleiste (WW-2); **später** mehr Fotos (Kern lässt höchstens 4 zu) |
| K5 | KI füllt aus dem Foto vor; übernehmen, ändern oder verwerfen; Stichworte tippen oder diktieren | Auswertung mit Belegen, Abhaken je Angabe (`FactsCheckSection`); optionaler Text vor dem Foto | Hinweis aufs Diktat fehlt; „Eintippen ohne Foto“ fehlt | S / L | **jetzt** Diktat-Hinweis (WW-8); **später** Eintippen ohne Foto (Erstes Update, Patch liegt bereit) |
| K6 | Kategorie als Zeile mit KI-Vorschlag | Gruppe intern (Kleidung, Schuhe, …), keine eigene Zeile | Kategorie der Plattform fehlt | L | **später**: braucht Zuordnung je Plattform; erst bei direkter Übergabe nötig |
| K7 | Titel und Beschreibung als Felder im Formular | Text je Plattform mit Reitern, „Ändern“ je Feld (`ListingDraftSection`) | nur Anordnung | S | **jetzt** in WW-2 (an Position 2 und 3 des Formulars); Text je Plattform bleibt eigener Vorteil |
| K8 | Pflichtangaben je Kategorie als Auswahlzeilen | Marke, Größe, Zustand mit Beleg oder Bestätigung; Rückfrage „Größe fehlt“ | Auswahlzeilen statt Abhak-Liste | M | **jetzt** (WW-3); Belegregel bleibt Pflicht |
| K9 | Preisfeld mit Preisart (Festpreis, VB, verschenken), KI-Preis angekündigt | eigener Preis, „Orientierung nehmen“, „Wie letzter Verkauf“ (`PriceChoice`, `PriceOrigin`); Link zu verkauften Artikeln | Preisart fehlt; KI-Preis bewusst nicht | M | **jetzt** Preisart (WW-4); **später** KI-Preis nur nach besserer Messung (traf 1 bis 6 von 20) |
| K10 | Versand oder Abholung als Wahl im Formular | Paketgröße mit DHL-Porto, Abholung, „Dir bleiben“ (`ShippingSection`, `KeepLinesView`) | nur Position im Formular | S | **jetzt** in WW-2; „Dir bleiben“ ist eigener Nutzen |
| K11 | Ort / Postleitzahl | fehlt | gewollt | – | **nie**: Datenregel; Ort trägt man bei der Plattform ein |
| K12 | Hinweis auf kostenpflichtige Extras vor dem Absenden | Gebühren fließen in „Dir bleiben“; keine Extras | Extras gewollt nicht | – | **nie** Extras; Gebührenhinweis **halten** |
| K13 | Vorschau der Anzeige, dann ein Knopf „veröffentlichen“ | Prüfkarte (`ListingCheckCard`), „Inserat für … teilen“, „Titel/Text kopieren“, „Foto sichern“ (`HandoverSteps`) | Vorschau wie für Käufer fehlt; Übergabe am iPhone ungetestet (W-12) | M | **jetzt** Vorschau (WW-5); Gerätetest W-12 durch Niels bleibt wichtigster offener Schritt |
| K14 | Bestätigung „Anzeige ist online“ mit Link | Satz „Im Stapel abgelegt. Noch nicht online.“, „Ja, ist online“ im Stapel (`AfterShare`) | kein eigener Erfolgsmoment | S | **jetzt** (WW-6); ehrlich „übergeben, noch nicht online“ |
| K15 | „Meine Anzeigen“: Liste mit Bild, Titel, Preis, Stand; bearbeiten, löschen | Stapel als Arbeitsliste mit Gruppen, Suche, Summe, Tabelle; Teil-Seite `StackItemView` | Zeilenaufbau und Schnellaktionen | M | **jetzt** (WW-7); Arbeitsliste bleibt |
| K16 | Nachrichten mit KI-Antwortvorschlag | kein Chat; Preissenkungs-Nachricht, Gegenangebot-Beispiel (`BargainView`) | Chat gewollt nicht | M | **nie** Chat; **später** „Antwort vorschlagen“ zum Kopieren |
| K17 | Merkliste, Suchaufträge | fehlt | gewollt | – | **nie**: Käuferseite |
| K18 | Einstellungen, KI abschaltbar | Profil (`ProfileScreen`, Kern `CoreSettingsView`), Schalter „Grobe Preisorientierung anzeigen“, Ladenhüter | keine | – | **jetzt** (halten, keine Arbeit) |
| K19 | Bezahlvariante „ohne Werbung“ | Bezahlseite des Kerns, 3 Teile gratis, Jahr/Monat aus dem Apple-Angebot, faire Grenze (`FairCap`) | anderes Modell, keine Werbung | – | **jetzt** halten, kein Umbau; Monatsgrenze 150 auf der Bezahlseite nennen ist eigener Punkt (SOLL, Marktrunde) |
| K20 | Wert per Foto („Scanner“) | nur grobe Orientierung plus Link zu verkauften Artikeln | eigene Wertschätzung fehlt | L | **später**: erst nach neuer Messung; nie als Wert-App werben |

Zweitbild Vinted: Zustand (V5) und Paketgröße (V7) sind in WW-3 und WW-2 abgedeckt; „Mängel zeigen“ (V1, V2) ist das
dritte Foto „Mängel“ und erscheint in der Fotoleiste.

## 3 Behalten: Abläufe, die Wiederwert hat und das Leitbild nicht

In der nahen Fassung unverändert; höchstens die Gestaltungswerte aus WW-1 wirken mit.

| Ablauf | Ansicht heute | Vorschlag | Grund |
|---|---|---|---|
| Stapel als Arbeitsliste („2 Teile brauchen dich“, eine Aufgabe je Zeile, „Bestätigte Inseratspreise“, Tabelle) | `StackView`, `NextUpCard`, `StackDropMark` | **behalten** (nur Zeilen in WW-7) | stärkster Bildschirm laut Prüfer; mehrere Teile für mehrere Plattformen kann keine Plattform |
| Fahrplan je Teil (Preis senken, Verkauf eintragen, Versand; Ladenhüter, Saison-Hinweis) | `SellPlanView` | **behalten** | eigener Nutzen nach dem Einstellen; Umbau vom 3.12. („Preis und Teilen nur am Teil“) ist nicht gebaut und nicht Teil dieses Plans |
| Einnahmen (Sparziel, Monats-Balken, „geschätzt → erzielt“, Wochenrückblick) | `EarningsView`, `AccuracyCard`, `EarningsCurveCard` | **behalten** | Leitbild hat nichts Vergleichbares; eigener Richtwert aus echten Verkäufen |
| Angebot prüfen (Reiter „Prüfen“, Urteil nur mit eigenem Vergleichspreis) | `BargainView`, `BargainResultView` | **behalten** | zweiter Weg der App, Abstand zu den Plattformen |
| Belegregel und Abhaken vor der Weitergabe | `FactsCheckSection`, `Selling.safe…` | **behalten** (Pflicht auch in WW-3) | Ehrlichkeit, Sperrfehler-Schutz |
| „Dir bleiben“ mit Gebühren und Porto | `KeepLinesView`, `ShippingSection` | **behalten** | nachrechenbar, eigener Nutzen |
| „Bei der Plattform ergänzen“ (W-13), Fehlerseiten (W-14), faire Grenze | `Selling.platformGaps`, `ScanFailure`, `CapReachedSheet` | **behalten** | Ehrlichkeit; geprüft und getestet |
| Fragebogen, Zustimmung vor der ersten Auswertung | Kern, Texte im Rezept | **behalten** | Datenregel; ersetzt das Konto des Leitbilds |

## 4 Offene Punkte

1. **Freigabe abwarten:** Baubeginn erst nach Niels' Ja zur nahen GainPlate-Fassung (etwa 8.12.). Dann WW-1 bis WW-9.
2. **Anordnung gegenprüfen:** Store-Bilder und App von Kleinanzeigen waren nicht einsehbar. Vor WW-2 klären, ob die
   Reihenfolge Fotos → Titel → Beschreibung → Angaben → Preis → Versand stimmt (App-Store-Seiten freischalten oder Niels
   beschreibt den Ablauf an seinem iPhone in Worten; keine fremden Bilder ins Repo).
3. **Preisart (WW-4):** Ob Vinted und eBay eine Entsprechung zu „VB“ haben, ist nicht belegt; bis dahin nur im
   Kleinanzeigen-Text. Im Gerätetest W-12 mit abfragen.
4. **Gerätetest W-12** (Übergabe am echten iPhone, Tabelle in `APP.md` leer) bleibt Sache von Niels und wichtigster
   offener Beleg; die Vorschau (WW-5) ersetzt ihn nicht.
5. **Nicht in diesem Plan, schon anderswo offen:** gültiger verdeckter Lauf am Einreich-Stand, Abo-Preis
   (39,99 € / 4,49 € vorgeschlagen, Fragebogen), Erstes Update (Patches in `/mnt/project-files/wiederwert-korb2/`).
6. **Kern-Wünsche an Zugang 1** (keiner blockiert WW-1 bis WW-9):
   - Begrüßung: eigene Beschriftung für den Knopf der ersten Seite („Erstes Teil fotografieren“), steht schon in `APP.md`.
   - Nur falls K4 „später“ bestätigt wird: mehr als 4 Fotos je Auswertung (`ScanFlow` schneidet `extraShots` bei 3 ab).
   - `ScanRejection` mit zweitem Knopf „Noch einmal“ für unvollständige Antworten (W-14, steht in `APP.md`).
   - Für „Eintippen ohne Foto“ (später): Text-Modus im Kern, wie bei GainPlate „Beschreiben statt fotografieren“.
   - Kein Kern-Wunsch nötig für den Diktat-Hinweis: `descriptionPrompt` ist im Rezept einstellbar.

---

Zusammenfassung:
Wiederwert übernimmt für die nahe Fassung nur den Inserat-Ablauf von Kleinanzeigen: Formular-Reihenfolge, Fotoleiste, Preisart, Vorschau, Erfolgsmoment, Inserate-Liste.
Neun Pakete (WW-1 bis WW-9, je 30–120 Min, zusammen etwa 10–13 Stunden) hinter einem Schalter, ab Werk aus, Kern unverändert.
Nie: Startseite mit Suche, Konto, Standort, Extras, Chat, Merkliste; später: mehr Fotos, Kategorie, KI-Preis, Wert-Scanner, Antwortvorschlag.
Stapel, Fahrplan, Einnahmen, Angebot prüfen und Belegregel bleiben unverändert; Baubeginn erst nach Niels' Freigabe der GainPlate-Fassung.
