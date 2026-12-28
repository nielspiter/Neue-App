# Wiederwert: Übergabe (für jeden Chat beider Konten)

Stand: 15.12.2026 ca. 02:30 UTC · Chat „1 App-Programmierung › Wiederwert (Teil 2)“ (Konto 2, session_017o49zAnEf3icVmNk45BwJu; davor session_017o49zEeGnLs3xLxMSi3ucV; übernommen von Konto 1 session_01MbRKuDXfV4g4rgN44wMM37). Wecker „Wecker › Wiederwert (stündlich)“ bis Mi 16.12. 9:00 Wien.
Startsatz für einen Nachfolger oder den gleichnamigen Chat in Konto 2: „Lies Apps/Wiederwert/UEBERGABE.md auf deinem Zweig und mach weiter.“

Vor jeder Arbeit lesen (alle auf `claude/project-thread-cznay1`, mit `git fetch origin claude/project-thread-cznay1; git show FETCH_HEAD:<pfad>`):
`koordination/auftraege.md`, `koordination/entscheidungen/wiederwert.md`, `koordination/SOLL.md` (Nachträge 14.12.),
`koordination/zugang1/wiederwert-uebergabe-2026-12-11.md` (Regeln und Restrisiken), `docs/LEITBILD_VERFAHREN.md`.
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-wiederwert (Fragen: #p-wiederwert-fragen).

## JETZT (22.12.2026, Steuerung Zugang 1): Einstellen bei den Börsen neu gebaut
- Befund: Das alte Ausfüllen (WW-0083) war nie an einem Formular geprüft; Vinted, eBay, Flinkanzeigen, Ricardo, tutti fehlten ganz.
- Neu (`Sources/MarketWindow.swift`): alle 7 Börsen; füllt von selbst, sobald das Formular da ist; lässt Such- und Anmeldefelder in Ruhe; überschreibt
  nichts vom Nutzer; liest zurück, was wirklich steht, und nennt, was noch fehlt; dazu Zustand/Preisart (nur echte Auswahllisten) und Postleitzahl.
- Prüfung: `node Apps/Wiederwert/qa/boersen-formulare.js Apps/Wiederwert/Sources/MarketWindow.swift` (7 nachgebaute Formulare) und `Tests/MarketWindowFormTests.swift` (iPhone-Browser im Simulator).
- **Nicht geprüft:** die echten Seiten (Anmeldung nötig). Kategorie und Auswahlfelder aus eigenen Bausteinen wählt der Nutzer weiter selbst. eBay direkt braucht ein eBay-Entwicklerkonto (Inhaber).

## JETZT (16.12.2026 11:45 UTC, Konto 1 = Besitzer, session_01MbRKuDXfV4g4rgN44wMM37)
- Pause beendet (auftraege 16.12. 11:00): Konto 1 macht die Hauptarbeit; Konto 2 nur unterstützend, keine Pushes auf diesen Zweig.
- Prüflauf 49444926274 war grün; **Testversion 175** (TestFlight-Lauf 49453427262, 15.12. 03:15 UTC) = Etikami, Orchidee, Symbol.
- Astra-Stimme zu `frage-prio-design-etikami-v2-1` liegt noch nicht vor (Datei fehlt auf cznay1). Bis dahin gilt der Claude-Platz-1.
- Blindtest (1) Linie #E6E8EC gesetzt (noch ohne Lauf; mit dem nächsten Bündel bauen). (2) Ringe → Balken und (3) ein gefüllter Knopf je
  Bildschirm: nach Astras Stimme. Hinweis zu (3): `accentTint` (rosa) ist die einzige Markierung der gewählten Zeitspanne in
  `EarningsPeriodCard`; neutral färben nur zusammen mit einer anderen Markierung (Häkchen/Unterstrich).
- **Testversion 188** (16.12., Prüflauf 49799060783, Upload 49809034669): Kleinanzeigen-Fenster mit festen Feldkennungen
  `ad-title`, `ad-description`, `ad-price-amount` und Seite `p-anzeige-aufgeben-schritt2.html` (aus github.com/Second-Hand-Friends/kleinanzeigen-bot,
  dort auch: PLZ `ad-zip-code`, Preisart `ad-price-type` + `ad-price-type-menu-option-{0 Fest,1 VB,2 verschenken}`, Zustand-Dialog
  `button[data-kab-condition-trigger]`, Kategorie `a[aria-describedby="ad-category-path"]`). willhaben: Kennungen unbekannt.
- Wartet auf den Inhaber: Rückmeldung zum Fenster der Börse (WW-0083) in 188. Nächster Ausbau: PLZ, Preisart, Zustand bei Kleinanzeigen.

## JETZT (Teil 3, Konto 2, session_017o49zCLGG3AUvgyF7hnx31) – zuerst lesen
Stand 15.12.2026 ca. 02:20 UTC.
1. **Akzent geändert:** Smaragd #0E9F6E war praktisch gleich Zapuno #0A9A63 (dort 02:03 UTC reserviert) → verworfen. Neue Kandidaten im Stilregister
   reserviert (Blattgrün #1A7F37 / Orchidee #B5179E). Claude-Blindtest (`entwuerfe/v2/abstimmung.md`): Grün fällt durch (Kleinanzeigen-Grün, KI-Look),
   **Orchidee besteht, Platz 1 = Orchidee mit Kartenaufbau aus Stil 1**. Nach Astras Stimme die verlorene Farbe im Stilregister freigeben.
2. **Name Etikami umgesetzt** (60b29b0b): Anzeigename, Kamera-/Foto-Texte, `brand.name`, alle 8 Sprachen, Sicherungsdatei „Etikami-Sicherung-…json“.
   Bleibt absichtlich: Bundle-ID, Ziel-/Ordnername `Wiederwert`, `StackBackup.appName` (Dateiformat), Abo-IDs, Datenschutz-URL.
3. **Grundstil Orchidee aktiv** (396ef628): `SurfaceStyle.orchid` = `current` (#F4F5F7, Karten weiß Radius 20 + Linie, Pillen-Knopf 54, Systemschrift,
   Zahlen SF Rounded, `ownFonts = false` → Lochung, Stempel, Fotokiste-Rahmen, Kassenzettel, Preis-Etikett, Bricolage/DM Mono sind automatisch aus).
   `AppRecipe.activeTheme` liest `SurfaceStyle.current`. Tests angepasst (`testOrchidIsCurrent`, `testOrchidThreeRadii`); Kontraste vorab nachgerechnet.
4. **Prüflauf** 49444926274 auf `claude/wiederwert-lauf` (= e4wcma 396ef628 + aktive_apps). Grün → TestFlight (testflight.yml, App Wiederwert), Build-Nummer hier
   und in `koordination/projektseite/projekte/wiederwert.json`. Rot → Fehler aus den Jobs lesen, beheben, neu. Keinen zweiten Lauf parallel.
5. **Astra:** `frage-prio-design-etikami-v2-1` eingereiht (cznay1, Bilder `docs/qualitaet/gegenlesen/eingabe/design-etikami-v2/`). Ergebnis
   `docs/qualitaet/gegenlesen/frage-prio-design-etikami-v2-1.md` → in `entwuerfe/v2/abstimmung.md` eintragen; bei Abweichung Runde 2 (max. 3).
6. **Offen danach:** die 5 Verbesserungen des Blindtests in den Bildschirmen (Ringe/Balken, nur ein gefüllter Knopf je Bildschirm, bereit = dunkel + Häkchen,
   Hinweise ≥ 15 pt, lange Sprachen); App-Symbol in Orchidee (`marke/logos/astra-1.svg` umfärben, hell + dunkel) in `Resources/Assets.xcassets/AppIcon`;
   Entwurfs-Frage `koordination/projektseite/fragen/wiederwert-entwuerfe-v2.json` (vorab freigegeben); Bildschirmfotos der App mit den Entwürfen vergleichen.

## Ziel
Wiederwert wird nur fertig gemacht (Inhaber 13.12.), keine neue Großbaustelle: Testlinks für Bekannte, dann Veröffentlichung im App Store.

## Stand
- Arbeitszweig `claude/project-thread-e4wcma` (Sprachauswahl + 8 Sprachen + Aufräumen WW-0278 eingemischt; vorher `acb3b2eab` grün). Testversion 140 (11.12.) = Umbau nach dem Video „Mein Film 12“ vom 10.12.
- Die neue Oberfläche läuft nur in TestFlight (`Sources/NewSurface.swift`, `released = false`); App Store ab Werk alt.
- Testversion 147 (14.12.) = 140 + Sprachauswahl + 8 Sprachen. Rückmeldung des Inhabers zu 140/147 steht aus (Frage `wiederwert-testversion` auf der Projektseite).
- Offene Zweige (nicht eingemischt): `claude/konto1-ww-0273` (`371c63477`, Scharfschalten Stufe A, braucht Ja des Inhabers und geprüfte Kategoriepfade, liegt auf altem Stand);
  `claude/konto1-ww-0276` (`8f04aec3a`, zurückgestellt, nicht weiterbauen).

> 14.12. 16:25 UTC (Konto 1): Lauf 49330510670 von Konto 2 hätte an einem Konto-1-Fehler (fehlender `import PhotoCore` in
> MarketWindow.swift) scheitern müssen. Behoben; `claude/wiederwert-lauf` neu = e4wcma (Design Platz 1 + WW-0083) @ 46e8de93, ein gemeinsamer Lauf.
> Grün → TestFlight mit beidem. Bitte keinen zweiten Lauf parallel starten.

> 14.12. 19:21 UTC: **Testversion 157** auf TestFlight (Prüflauf 49363734254 grün, Upload 49369296632) = e4wcma @ e90f3caa:
> Design Platz 1 (Konto 2) + WW-0083 + Archiv „Angebot prüfen“. Nächstes: Rückmeldung des Inhabers zum Fenster (welche Felder leer bleiben).

## Fenster der Börse in der App (WW-0083, 14.12.2026, Inhaber nach Test 147)
- Befund des Inhabers: „An willhaben übergeben“ öffnet willhaben, füllt aber nichts aus (so gebaut: Fotos in Fotos, Text kopiert).
- Neu: `Sources/MarketWindow.swift` (WKWebView mit dauerhafter Anmeldung auf diesem iPhone), Knopf auf „Veröffentlichen“
  (`Views/Video12OfferViews.swift`) „Im App-Fenster bei … einstellen (Test)“ für willhaben und Kleinanzeigen, nur TestFlight
  (`MarketWindow.available`). Der Nutzer meldet sich auf der echten Seite an; „Formular ausfüllen“ sucht Felder nach Name/Beschriftung
  und trägt Titel, Beschreibung, Preis und Fotos ein (Fotos über das Foto-Feld der Seite). Kategorie, Zustand usw. wählt der Nutzer,
  abschicken tut er selbst. Test `Tests/WW0083MarketWindowTests.swift`.
- Ungeprüft am Gerät: welche Felder auf den echten Formularen wirklich gefunden werden und ob die Börse Fotos über das Foto-Feld annimmt.
  Anmelden mit Google im Fenster sperrt Google selbst (dann E-Mail und Passwort der Börse nehmen). Nächster Schritt nach der Rückmeldung:
  Feldnamen je Börse fest eintragen, Kategorie und Zustand mit ausfüllen.
- Reiter „Angebot prüfen“: Archiv-Eintrag `bargainTab` (Video12Archive), ab Werk weg, im Archiv zurückholbar.

## Design neu (Konto 2, 14.12.2026, SOLL.md Nachträge 15:40–18:15) – Vorrang
- Entwürfe: `entwuerfe/gen_entwuerfe.py` erzeugt `entwuerfe.json` (Format der Entwurfs-Frage) und `auswahl.html`; Bilder mit Playwright (`bilder/`, Skript im Verlauf:
  je Variante mit Empfehlungs-Stil, Graustufen für M/E, Start in allen 5 Stilen). Frage `koordination/projektseite/fragen/wiederwert-entwuerfe.json` (Status erledigt, vorab freigegeben).
- Bewertung zweier Claude-Bewerter: `entwuerfe/bewertung.md` (+ `bewertung-*.json`). Platz 1: Start E, Fotos E, Inserate = Prüfliste, Inserat E, Veröffentlichen = geführte Reihe, Profil E; Stil „Preisauszeichner“.
- Astra Runde 1 (blind, 35 Bilder, Dateinamen zufällig, Zuordnung `entwuerfe/astra-zuordnung.json`): Zeile `frage-design-wiederwert-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1);
  Ergebnis kommt als `docs/qualitaet/gegenlesen/frage-design-wiederwert-1.md`. Achtung: jeder Push auf anfrage.txt bricht den wartenden Lauf ab, Zeilen erst nach Ergebnis auskommentieren.
  Danach Runde 2 (Erwiderung, Name `frage-design-wiederwert-2`, Auftrag mit Stellungnahme) bis Einigung, Ergebnis in `entwuerfe/abstimmung.md`.
- Gebaut (7a5c80be): `SurfaceStyle.priceTag` (aktiv, `current`), Linien `line/lineWidth`, `ownFonts`; `Design/WWFont.swift` (Bricolage Grotesque ExtraBold, DM Mono Medium,
  `Resources/Fonts`, `UIAppFonts`); `AppRecipe.activeTheme` (Pink nur mit `NewSurface.isOn`); Laufband in `StackCountFilters` + Zeile `stack.flow.caption` (8 Sprachen).
  Tests angepasst (`SurfaceContrastTests`, `WW0026LeitfadenTests`), neu `WWFontTests`. Zurück auf Violett: `SurfaceStyle.current = stage1`.
- Zusätzlich gebaut (Commit nach 7a5c80be): Stapel-Zeilen als Hängeetiketten (`SurfaceStackRow`: Lochung, Preis rechts in DM Mono), Summe oben groß (`StackView.hero`).
- Prüflauf 49322055941 auf `claude/wiederwert-lauf` (Stand e4wcma + aktive_apps = Wiederwert) gestartet 14.12. ca. 15:55 UTC. Ein älterer Konto-1-Lauf 49320769614 (WW-0083) stand
  noch in der Warteschlange; sein Stand ist in e4wcma enthalten. Bei Rot: Fehler im Lauf-Protokoll lesen (`gh api repos/nielspiter/Neue-App/actions/runs/<id>/jobs`), beheben, neu.
  Bei Grün: TestFlight wie Build 147 (Lauf testflight.yml mit App Wiederwert, siehe VERLAUF 15:15 / Konto-1-Vorgehen), Build-Nummer in UEBERGABE/Projektseite.
- Astra: Lauf mit `frage-design-wiederwert-1` als 1. Zeile wartet (49321781480). Danach: Ergebnis lesen, Zuordnung über `entwuerfe/astra-zuordnung.json`, Abweichungen in
  `entwuerfe/abstimmung.md` mit Stellungnahme; Runde 2 als neue Zeile `frage-design-wiederwert-2` (Auftrag mit Stellungnahme + nur die strittigen Bilder; Bilder aus
  `entwuerfe/bilder/` neu erzeugen). Erledigte Zeile in anfrage.txt als „# erledigt:“ auskommentieren (sonst laufen immer wieder dieselben ersten 8). Kosten in docs/qualitaet/kosten.md prüfen (Rahmen 40 $ alle Apps).
- Gebaut (Teil 2): Inserate-Prüfliste „erst was fehlt, dann fertig“ (`OfferListSection`: Kopf „Teile · Börsen“, „Inserate N“ + Kästchen je Inserat,
  Gruppen `ww277.offer.check.*`; `Video12Offer.checklist/scope`, Test `WWOfferChecklistTests`). Noch nicht im Prüflauf 49322055941.
- Astra-Entwürfe (SOLL 18:35): Zeile `frage-design-wiederwert-entwurf-1` (Auftrag `eingabe/design-wiederwert-entwurf-auftrag.md`, 6 Marktführer-Bilder) am Ende von anfrage.txt.
  Ergebnis: HTML-Blöcke rendern (Playwright) nach `entwuerfe/astra/`, Marke „Entwurf Astra“, dann gemeinsame Bewertung aller Entwürfe (Runde 2).
- Platz 1 fertig gebaut (Teil 2, alles nur mit neuer Oberfläche + Grundstil mit eigenen Schriften):
  geführte Reihe beim Veröffentlichen (`OfferPublishSheet.stageHeader`, `Video12Offer.publishOrder/publishStage`); Preis-Etikett unter den Fotos
  (`ResultHead.priceTag`, `ItemResultView.priceTagView`); Fotokiste mit Zähler (`PhotoCrate`); Stempel „verbunden“ (`ProfileStamp`, `MarketStateRow.stamp`);
  Kassenzettel „diese Woche verkauft“ (`SoldReceipt`, `StackView.soldReceipt`). Tests: `WWOfferChecklistTests`, `WWPriceTagTests`, `WWSoldReceiptTests`.
- Prüflauf: `claude/wiederwert-lauf` = e4wcma + aktive_apps (8e4b712d), Lauf wartet auf Mac-Rechner (pending). Ein alter Konto-1-Lauf 49320769614 steht
  noch „queued“ auf demselben Zweig (Abbrechen wurde mir verweigert; schadet nicht, Stand ist enthalten). Bei Grün: TestFlight (testflight.yml, App Wiederwert),
  Build-Nummer in UEBERGABE + projekte/wiederwert.json. Bei Rot: Fehler aus den Jobs lesen (Swift wurde hier nie kompiliert!), beheben, Lauf neu.
- Astra Runde 1 ERLEDIGT: Einigung auf allen 6 Bildschirmen + Grundstil (`entwuerfe/abstimmung.md`, dort auch die späteren Verbesserungen). Lauf-Zweig jetzt eef426c4.
- Astras eigene Entwürfe sind da und gerendert (`entwuerfe/astra/`, Grundstil „Doppelfalz“). Runde 2 blind über je 3 Kandidaten (unser Platz 1 + Astra a/b,
  Zuordnung `entwuerfe/astra-zuordnung-2.json`): Astra-Zeile `frage-design-wiederwert-2` (cznay1), Claude-Unter-Agent bewertet dieselben 18 Bilder blind.
  Claude-Unter-Agent ist fertig: 5/6 für Astras Entwürfe + Astras Stil (Details `entwuerfe/abstimmung.md` Runde 2). Astras Runde-2-Stimme fehlt noch;
  danach entscheiden (Umbau-Folge steht in abstimmung.md); Bildschirmfotos der gebauten App mit Entwürfen vergleichen.
- Prüflauf: Konto 1 hat einen fehlenden `import PhotoCore` in MarketWindow.swift behoben und `claude/wiederwert-lauf` = 46e8de93 neu gestartet (Lauf 49332544916,
  App-Bau wartet auf Mac). KEINEN zweiten Lauf parallel starten. Grün → TestFlight (enthält Design Platz 1 + WW-0083).
- Marke (SOLL 19:40/19:50, `SOLL.md` Abschnitt 19): „Wiederwert“ fällt als deutscher Name durch. Claude-Vorschläge `marke/namen-claude.md` (Etiqo, Tagora, Relisto),
  Astra-Auftrag `frage-name-wiederwert-1` (cznay1, ganz hinten in der Warteschlange, ca. 70 Zeilen vor uns, 8 je Lauf). Nach Ergebnis: blind gemeinsam
  bewerten (bis 3 Runden), dann Markenidee, Logo (je ≥ 3 SVG von Claude und Astra), dann Name an einer Stelle umsetzen.
- Name Runde 1 fertig: Astra Platz 1 **Etikami** (Etikett + Origami), Claude Etiqo – beide Etikett-Idee. Runde 2 blind (16 Namen + 6 Symbole, `marke/LIESMICH.md`,
  `marke/zuordnung-runde2.json`): Astra `frage-name-wiederwert-2`, Claude-Unter-Agent läuft. Vorläufig gilt Etikami. Danach Name + Symbol umsetzen.
- Astra-Warteschlange (SOLL 20:20): Läufe nie parallel; nur wenn kein „Konzept-Gegenlesen“-Lauf läuft und offene Zeilen da sind, per
  `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1` starten.
- Bekannte Grenze: Fließtext bleibt Systemschrift (Textrollen liegen im Kern); eigene Schriften nur für Titel, Zahlen, Preise.

## Sprachauswahl (14.12.2026, SOLL.md 04:30/04:40)
- `Sources/L10n.swift`: `AppLanguage` (Schlüssel `appLanguage`, leer = wie das iPhone), `T()` liest das gewählte `<sprache>.lproj`;
  `WiederwertApp` zeichnet `RootView` bei Wechsel neu (`.id`) und setzt `\.locale`. Profilzeile „Sprache“ in `Views/OtherViews.swift`.
  Test `Tests/AppLanguageTests.swift`. `project.yml`: `CFBundleLocalizations` mit 8 Sprachen.
- Texte FR, ES, IT, PT, NL, PL vollständig (je 1.418), von einem zweiten Modell gegengelesen (32 Korrekturen). Die neuen Sprachen schreiben den
  Bereichsnamen aus („pile“, „pila“, „pilha“, „stapel“, „stos“) statt `{area…}`-Platzhaltern: bei einer Umbenennung dort mit ändern.
- Grenzen: Kern-Bildschirme (Bezahlseite, Fragebogen, Teile des Profils) folgen der Wahl erst mit der Kern-Aufgabe; Texte, die beim Start
  einmal gebaut werden (`AppRecipe.config`, Fragebogen), wechseln erst nach Neustart. App-Store-Texte je Sprache erst nach dem Namen.
- Prüflauf: Wegwerf-Zweig `claude/wiederwert-lauf` (nur `scripts/aktive_apps.txt` = Wiederwert), Lauf 49293331823. Lauf grün (Neustart nach fehlendem Mac-Rechner); TestFlight-Lauf 49302497365 hat Build **147** hochgeladen (14.12.2026 14:10 UTC).

## Funktion optimiert (28.12.2026, FM1 bis FM3)
- FM1 `Sources/Revaluation.swift`: Nach einem anderen Zustand steht beim Preis, für welche Stufe er geschätzt ist. Direkt nach dem Foto gibt es
  „Für … neu bewerten“ (echte Auswertung über den Kern, kein Gratis-Teil, zählt für die faire Obergrenze). Im Stapel nur der Hinweis: Dort
  bietet der Kern keine neue Auswertung. Merker `pricedGrade` in der gespeicherten Auswertung, ältere Teile laden wie bisher.
- FM2 ebenda (`LabelText`, `LabelScanRow`): Zeile „Etikett fotografieren“ bei unsicherer oder fehlender Marke (Kleidung). Das iPhone liest den
  Text, der Verkäufer bestätigt ihn, er geht als Ergänzung in die neue Auswertung. Das Etikett-Foto selbst wird nicht mitgeschickt und
  nicht am Teil gespeichert; das ginge nur mit einer Änderung im Kern.
- FM3: Erststart ohne Erfahrung und Monatsziel. Ziel auf der Seite „Einnahmen“ (ab Werk im Archiv, `earningsTab`), Tipps beim ersten Teil offen.
- Offen: nicht übersetzt, Tests nicht gelaufen; Lesen des Etiketts am Gerät und Wirkung der Ergänzung auf die KI ungeprüft.

## Wer baut
Konto 2 seit 14.12.2026 (Inhaber: Hauptarbeit bei Konto 2 bis Mi 16.12. 9:00 Wien). Konto 1 endet still.

## Meilensteine bis zum App Store (Schätzungen „ca.“; Projektseite ist führend)
| Meilenstein | Datum | Status | Inhaber nötig |
|---|---|---|---|
| Testversion 140 nach „Mein Film 12“ | 11.12. | erledigt | – |
| Sprachauswahl + 8 Sprachen, Testversion 147 | 14.12. | erledigt | – |
| Kategoriepfade und Felder je Börse prüfen (öffentliche Seiten, ohne Anmeldung) | ca. 18.12. | offen (Konto 2) | – |
| Rückmeldung zu Testversion 140 | ca. 18.12. | wartet | ansehen |
| Rückmeldung einarbeiten, Testversion 141 | ca. 21.12. | offen | – |
| Name und Logo festlegen (mit Markenprüfung) | ca. 23.12. | offen | ja (Recht) |
| Neue Oberfläche für alle (Stufe A) | ca. 23.12. | offen | ja |
| Datenschutzerklärung mit Verantwortlichem fertig | ca. 30.12. | offen | ja (Recht) |
| Testlinks für Bekannte (Apple-Prüfung für Tester) | ca. 4.1.2027 | offen | ja (Apple) |
| Abo-Preis festlegen | ca. 8.1.2027 | offen | ja (Geld) |
| Freigabe nach Messlatte, Store-Texte und Bildschirmfotos | ca. 13.1.2027 | offen | – |
| Einreichen bei Apple | ca. 15.1.2027 | offen | ja (Apple) |
| Veröffentlichung im App Store (Deutschland) | ca. 22.1.2027 | offen | – |

## Offene Fragen (alle auf der Projektseite, bis zur Antwort gilt die Empfehlung)
`wiederwert-testversion`, `wiederwert-name`, `wiederwert-uebergabe-weg`, `wiederwert-ebay`, `wiederwert-formulare`,
`wiederwert-leiste`, `wiederwert-laender`, `wiederwert-datenschutz`, `wiederwert-preis`.

## Regeln (Kurzfassung, vollständig in der Übergabe vom 11.12.)
Nur `Apps/Wiederwert/`; kein Kern, keine CI-Dateien, keine Rechtstexte. Commits mit `[skip ci]` und Mitautor-Zeile. Prüfungen vor jedem Lauf:
`kernimport.py`, `quellwaechter.py`, `scripts/check_strings.py`. Kein Passwort-Login bei Börsen, kein automatisches Einstellen,
eBay nur hinter `BoerseSafety.connectingAvailable`. PR 222 und [ZURÜCKHALTEN] nie anfassen.
