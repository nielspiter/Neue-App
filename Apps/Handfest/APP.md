# Metriva (intern Handfest) – Angebote & E-Rechnung

**Zweck:** Angebote und Rechnungen für Handwerker und kleine Betriebe direkt auf dem iPhone schreiben: Angebot mit
einem Tipp in die Rechnung umwandeln (auch Abschlag, 10 bis 50 % wählbar), vor dem Senden eine Prüfliste der Pflichtangaben,
PDF und E-Rechnung (XRechnung 3.0, Syntax CII, EN 16931) teilen, offene und bezahlte Rechnungen im Blick.
Eigener KI-Nutzen: „Aus Foto“ – Foto der Arbeit, die KI schlägt Positionen mit Preisspanne vor; jede Zeile ist ein
„Vorschlag – bitte prüfen“ und zählt erst nach Übernahme.

**Zielgruppe:** Handwerk (Sanitär, Elektro, Maler, Tischler, Fliesen, Bau) und Kleinbetriebe in Deutschland,
auch Kleinunternehmer nach § 19 UStG. Leitbild: Invoice Simple (`LEITBILD.md`), Soll: `SOLL.md`, Entwürfe: `entwuerfe/`.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.handfest` |
| Proxy-ID | `repair` (`proxy/src/recipes/repair.ts`), nur für „Aus Foto“ |
| Abos | `handfest.premium.yearly`, `handfest.premium.monthly`, 7 Tage gratis; Preis-Vorschlag 134,99 €/Jahr, 12,99 €/Monat (`SOLL.md`, Inhaber kann widersprechen) |
| Gratis | 3 Dokumente (Angebote oder Rechnungen, auch Kopien), 3 Auswertungen „Aus Foto“. Eine Stornorechnung und der Ersatz für eine stornierte Rechnung zählen nicht: Berichtigen geht immer |
| Aufbau | Menüleiste mit Plus „Neu“ in der Mitte (`.dock`): Rechnungen · Angebote · [+] · Kunden · Mehr. Fragebogen mit Balken, Zeilen, Fragen → App (das Gewerk fragt erst das erste „Aus Foto“), eigene Bezahlseite (Gratis-Umfang genannt), Listen ohne Karten |
| Schrift | Barlow (SIL Open Font License, `Resources/Fonts`), auch in PDF und Navigationsleiste |
| Farben | Weiß, Schwarz `#0B0B0F`, Limette `#A3E635` (nur Gemessenes und Bezahltes), Rot `#C9302B` |

## Bildschirme (Fassung „Maßband“, 25.12.2026)
Bildmotiv: ein Maßband, auf dem ein Strich genau eine Einheit ist: senkrecht ein Tag (`Views/Billing/TapeList.swift`), waagerecht 10 cm (`WallSketch`), je Auftrag beim Kunden 5 % der Auftragssumme (`JobShareScale`). Die Bezahlseite hat kein Band. Durchtrennt wird erst ab sieben leeren Tagen, mehrere Rechnungen eines Tages stehen in einer Zeile.
- **Einstieg:** eigene erste Seite (`WelcomePage`): die geflieste Wand (`WallPen`) 4,80 × 2,50 m maßstäblich über die ganze Breite (gezeichnet, kein Bild), darunter der Preis daraus, „Maße eintippen, Angebot fertig.“; danach der Fragebogen des Kerns. „Weiter“ steht in jeder Schriftgröße fest unten.
- **Rechnungen (Start):** groß, was noch aussteht; darunter ist das Maßband die Liste: jede offene Rechnung an ihrem Fälligkeitstag, über „Heute“ der rote Rückstand; „Kunden erinnern“ und „Zahlung erfassen“ stehen an jeder überfälligen (bei der ältesten schwarz; dazu bei langem Druck, dort auch „Als bezahlt markieren“). Entwürfe gestrichelt mit „Senden“, zählen nicht mit. Danach zuletzt Bezahltes und Storniertes. Regeln für gleichen Tag, dichte Tage und lange Lücken: `TapeModel`; jeder Tag ist auf der ganzen Leiste gleich hoch und hat seinen Strich; nur ein aufgeklapptes Bündel dehnt sein eigenes Stück, lange leere Strecken sind durchtrennt und nennen Tage und Ende („59 Tage bis 22.12.“). Größte Schrift: kein Band, Schrift ab Seitenrand, Überfälliges mit rotem Rand. Leer: erst der Knopf, darunter das Zahlungsziel als Strecke.
- **Plus „Neu“:** drei Zeilen: Angebot, Rechnung (mit nächster Nummer), „Mit Aufmaß beginnen“.
- **Aufmaß:** Wand, Boden oder Strecke, Abzüge, maßstäbliche Skizze mit dem Ergebnis, Leistung und Preis; Rechenweg und Skizze bleiben an der Position.
- **Schreiben:** ruhiges Formular in der Reihenfolge des PDFs; die Frist als Maßband (`TermRuler`) mit Datum und „Zahlbar bis“ an seinen Enden, das Leistungsdatum in eigener Zeile; jede Position mit Menge mal Preis, eine gemessene Wand mit ihrer Fläche; „Position hinzufügen“ öffnet Aufmaß, Aus Foto, Artikel oder eigene Position.
- **Senden:** Betrag, Empfänger, über die ganze Breite ein Auszug des Blatts in lesbarer Größe mit Nummer, Positionen und Summen, groß steht der Betrag nur oben (ein Tipp öffnet das ganze PDF; bei sehr großer Schrift stattdessen „Ansehen“ und die Positionen als Zeile zum Aufklappen, `SendExcerpt`), unter dem Namen die Anschrift und unter dem Band der Leistungstag in lesbarer Größe; das Zahlungsziel als liegendes Maßband (`TermRuler`); Abschläge, Storno und Zahlungen stehen im Auszug bei den Summen. Pflichtangaben stehen nur da, wenn etwas fehlt; ist alles da, liegt die Liste im „…“-Menü. „XRechnung beilegen“ als Zeile; unten die E-Mail und direkt darunter ein Hauptknopf.
- **Zahlung erfassen:** eigenes weißes, deckendes Blatt (`PaymentSheet`): groß der offene Betrag, darunter die Rechnung als Maßstab (Limette: was mit dieser Zahlung eingegangen ist), dann die Frage zum Skonto, Tag und Notiz; „Speichern“ fest unten.
- **Übersicht:** eine Skala nur für das Offene (`MoneyScaleView`): groß „Noch offen“, darin eingerückt „Davon überfällig“; das eingegangene Geld des Jahres als eigenes Feld ohne Skala darunter (sonst liest man eine sinnlose Summe ab); Stufen je nach Summe ohne Lücke beschriftet. Ist ein Teil für seine Zahl zu klein oder die Schrift groß, liegt die Skala waagerecht. Direkt darunter „Nur zur Übersicht, keine Buchhaltung“, dann die Dateien für den Steuerberater (Tabelle als Hauptknopf), Rechnungen, Angebote und Angenommen, zuletzt leise der Skonto.
- **„… hat bezahlt.“:** der rote Rückstand wird Limette und öffnet sich zu einem Block vom Fälligkeitstag bis zum Zahltag; darunter läuft das Band im selben Maß weiter: „Noch offen“ und die nächsten Rechnungen an ihrem Tag. „Rückgängig“ nimmt genau diese Zahlung zurück.
- **Auftrag im Verlauf:** senkrechte Tagesskala vom Angebot bis heute. „Alles bezahlt“ erst, wenn auch die Schlussrechnung gesendet und bezahlt ist; vorher „noch abzurechnen“ (`JobTimeline.headline`).
- **Angebote:** Summe der wartenden Angebote, darunter jedes am Tag, an dem es abläuft, am selben Maßband; „Antwort eintragen“ (zugesagt oder abgesagt) beim nächsten und bei bald ablaufenden; dann Zugesagt (Rechnung schreiben), Entwürfe, Erledigt.
  Neue Gestaltung (nur in Testversionen, `OfferBoardView`, `OfferHero`): randlos bis unter die Uhr das Baustellenfoto des größten zugesagten, noch nicht berechneten Auftrags, mit dunklem Verlauf für Titel, Suche und Uhr (`ClockTone`); darunter eine Aussage („1.072,41 € abrechnen“), Kunde und Arbeit, was schon bezahlt oder berechnet ist, und der Hauptknopf. Ohne Foto steht dort die Wand im Maß, beschriftet („Aufmaß: Wand“) und nur so hoch wie nötig (`WallSketch.heights`), sonst niedriger das Zeichen der Leistung. Ohne ein einziges Angebot nur ein gestrichelter Umriss ohne Zahl. Ist nichts zugesagt, steht das Angebot oben, das zuerst abläuft („… angeboten“, „Antwort eintragen“). Dann „Abrechnen“ und „Wartet auf Antwort“, Entwürfe, Erledigtes: alle Zeilen gleich (Bild, Name, Arbeit, Betrag, Stand oder Frist, Pfeil), nur feine Linien, Abgelaufenes rot. Rechts in der Überschrift steht ab zwei Zeilen genau deren Summe: „weitere …“, wenn einer der Gruppe schon groß oben steht, sonst „insgesamt …“ (`OfferBoard.GroupSum`). Jeder Betrag ist genau der, den die (Schluss-)Rechnung ausweist; Geld auf stornierten oder nicht gesendeten Abschlägen zieht sie nicht ab, es steht als „eingegangen, hier nicht abgezogen“ dabei. Rechnung und Antwort der übrigen: auf ihrer Seite oder bei langem Druck. Das Bild ist so hoch, dass der erste Blick unter einer ganzen Zeile endet (`OfferFit`). Beim Suchen kein Bild, nur die flache Liste; bei sehr großer Schrift erst Aussage und Knopf, dann das Bild.
- **Kunden:** Verzeichnis mit festem Suchfeld in vier Abschnitten (`CustomerGroups.Section`): Offen, Noch abzurechnen, Wartet auf Antwort, Weitere Kunden, je mit Summe. Je Kunde die Arbeit als Foto, sonst als kleine Wand, sonst als Zeichen (`WorkFigure`), Name und Betrag; bei Offenen der Betrag größer und der Verzug oder die Restzeit als Stück Maßband (`DayTape`, ein Strich je Tag, ab 14 Tagen durchtrennt). Weitere Kunden stehen klein und ohne Bild. Je Kunde groß der Auftrag mit Foto oder Wand, der offene Betrag, darunter das Lineal des Auftrags (bezahlt in Limette) oder das Maßband der offenen Rechnungen, dann Anschrift, weitere Aufträge und Dokumente; ein Hauptknopf für den nächsten Schritt.
- **Mehr:** Briefkopf, Firmendaten, Artikel und Preise, Vorgaben, Übersicht und Steuerberater, Metriva Plus, Sprache, Datenschutz und Hilfe (Kern).
- **Bezahlseite:** eigene Seite (`MetrivaPaywall`): randlos ein Baustellenfoto, an der gefliesten Wand das Maßband mit Breite und Höhe, darunter auf einem weißen Streifen die Position aus genau diesen Maßen (als „Beispiel“ gekennzeichnet; die App liest keine Maße aus Fotos, darum steht dort Menge × Preis wie beim Aufmaß). Das Foto füllt, was Text und Fuß übrig lassen, höchstens 280 Punkte; die Bedingungen stehen linksbündig. Nutzen in einem Satz, Gratis-Umfang in einer Zeile (insgesamt, nicht je Monat), beim Jahresabo der Monatswert.
- Keine Bilddateien außer dem Symbol und sechs Beispielfotos (`Resources/Samples/LIZENZEN.md`; `demo-bad.jpg` auf der Bezahlseite und in den Beispieldaten; Zuordnung zu Aufträgen: `SampleData.photos`): Wand und Band sind gezeichnet.
- Farben nur in `AppRecipe.Palette`: Grund Weiß, Schwarz #0B0B0F (Knöpfe, Schrift), Limette #A3E635 (nur „gemessen“ und „bezahlt“, nie Knopf oder Schrift; laufende Fristen grau), Rot #C9302B (nur überfällig oder fehlend). Store-Texte: `STORE.md`.

## Abgrenzung (Apple 4.3)
- **Metriva** schreibt Angebote und Rechnungen, rechnet Abschläge ab, erzeugt PDF und XRechnung und verfolgt Zahlungen. Kein Foto nötig.
- **Wandklar** sucht die Ursache feuchter und schimmliger Wände und begleitet sie. **Wohnidee** gestaltet Räume um.
  Metriva beurteilt weder Schäden noch Räume: „Aus Foto“ macht aus einem Foto nur Rechnungspositionen zum Prüfen.

## Hinweise für Privatkunden (ab Build 21)
- Bei Rechnungen ohne USt-IdNr., Käuferreferenz und XRechnung schlägt die App zwei Sätze vor (abschaltbar unter „Notiz“): die
  Aufbewahrung zwei Jahre (§ 14 Abs. 4 Nr. 9 mit § 14b Abs. 1 Satz 5 UStG, nur bei berechneter Steuer) und die Summe der Arbeits-, Fahrt- und
  Maschinenkosten (§ 35a EStG). Quellen: gesetze-im-internet.de (`ustg_1980/__14.html`, `__14b.html`), zdh.de, finanztip.de/handwerkerkosten.
- Was als Arbeit zählt, steht an der Position (Stunden von selbst, sonst Schalter). Mit dem Versand liegt alles fest.
- Satz für Kleinunternehmer: „Steuerfrei nach § 19 UStG (Kleinunternehmer).“ (§ 34a UStDV verlangt den Hinweis auf die Steuerbefreiung).

## Besonderheiten
- Keine Zusage „GoBD-konform“ oder „erfüllt die E-Rechnungspflicht“ (Frage an den Inhaber offen). Die App sagt nur, was sie
  erzeugt (XRechnung nach EN 16931) und dass die Prüfliste beim Ausfüllen hilft.
- Beträge schreibt die App überall wie das Blatt, nach ihrer Sprache und nicht nach dem Land des iPhones.
- Beträge rechnet die App in Cent (keine Rundungsfehler), Steuer je Satz, Nummernkreis RE-/AN-JAHR-NNN ohne Neuvergabe; wer
  ein eigenes Format einträgt („2026/17“), bekommt es weitergezählt.
- Skonto (nur Rechnungen): eigenes Feld bei den Angaben (Prozent, Tage), als Satz im PDF und als `#SKONTO#TAGE=…#PROZENT=…#` in der XRechnung.
  Gerechnet vom noch offenen Betrag; die Rechnung selbst ändert sich nicht. Steht Skonto nur in der Notiz, weist „Senden“ darauf hin.
- Skonto beim Zahlungseingang (`SkontoPayment.swift`): War Skonto vereinbart, fragen „Als bezahlt markieren“ und „Zahlung erfassen“ immer,
  auch nach der Frist: voller Betrag, mit Skonto oder anderer Betrag, mit dem Zahltag (Vorschlag mit Skonto: heute, nach der Frist ihr
  letzter Tag). Steht Skonto nur in der Notiz, öffnet sich statt der Buchung das Zahlungsblatt mit Betrag und Tag. Bei anderem Betrag folgt „Als Skonto anerkennen“ oder „Rest bleibt offen“ (nur bis zu einem Zehntel der Rechnung, mehr ist eine Teilzahlung). Ein offener Rest lässt sich unter „Zahlungen“
  nachträglich anerkennen; wird eine Zahlung gelöscht, verfällt der Abzug. Er hängt an der Zahlung und steht getrennt je Steuersatz
  (Netto und Steuer) in Übersicht und CSV; PDF und XRechnung der gestellten Rechnung bleiben unverändert. Eine Schlussrechnung zieht
  einen mit Skonto bezahlten Abschlag weiter mit dem gestellten Betrag ab; stornierte Rechnungen zählen keinen Skonto.
- Zahltag: unter „Zahlungen“ jederzeit änderbar. Die Übersicht zählt nach Zahltag, die CSV nach Rechnungsdatum; beides steht dabei.
- Eigene Nummern („27/26“ oder „26/27“): Welche Zahl das Jahr ist, sagen die früheren Nummern im selben Format. Lässt es sich nicht
  erkennen („26/26“ als erste), fragt die App einmal und merkt sich die Antwort (`numberYearGroups`). Lief der Zähler schon an dieser Stelle („A-12-25“, „A-12-26“), ist sie kein Jahr. Eine Nummer entsteht nie doppelt.
- Leistung: ein Tag, ein Zeitraum oder beim Abschlag „noch nicht erbracht“; dann erfindet die App kein Datum.
- Alter Entwurf: Vor dem Senden fragt die App, ob das Datum auf heute gesetzt wird; die Frist rückt gleich lang mit.
- Ein Angebot mit gesendetem Abschlag lässt sich nicht löschen, bis der Abschlag storniert ist.
- Ohne eingerichtete KI-Adresse zeigt „Aus Foto“ eine Meldung; ein Beispiel-Ergebnis gibt es nur auf Bildschirmfotos.
- Zweite Gestaltung zum Testen (`LookVariant`, nur Debug und TestFlight, umschaltbar unter „Mehr“, Startargument `-lookVariant bold`): „Senden“ zeigt fehlende Angaben gezählt auf dem Blatt, dort wo sie später stehen (`SendGaps`, `GapSheet`), der XRechnung-Schalter bleibt darunter; „Aus Foto“ ohne erkannte Arbeit zeigt Tipps mit zwei Beispielfotos (`PhotoNothingView`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Offene Punkte (Niels)
- Name „Handfest“ ist ein Arbeitsname: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite (`docs/handfest/`) am 17.12. auf Metriva umgeschrieben; Name, Anschrift und Support-Adresse trägt der Inhaber ein. Abo-Preise in App Store Connect.
- XRechnung: läuft bei jedem Testlauf gegen das KoSIT-Regelwerk (`ergebnisse/xrechnung/PRUEFUNG.md`, 22.12.).

## Datenblatt (Stand 14.12.2026, Zweig claude/handfest-erechnung)

Angebote, Rechnungen, Kunden, Artikel und Firmendaten werden nur auf dem iPhone gespeichert (Datei in Application Support,
Dateischutz „complete“). Zur KI geht nur etwas, wenn der Nutzer „Aus Foto“ nutzt:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Nur bei „Aus Foto“ | 1 bis 3 Fotos der Arbeit (nah, weit) | Proxy → KI-Dienst | Arbeit erkennen, Posten mit Preisspanne vorschlagen |
| Nur bei „Aus Foto“, wenn eingetragen | Freie Beschreibung (`description`) | Proxy → KI-Dienst | Zusatzinfo (z. B. „Armatur tauschen, 2 Stunden“) |
| Nur bei „Aus Foto“ | Gewerk, einmal vor dem ersten Foto gefragt (`tools`), fester Satz „Handwerker schreibt Angebot“ (`skill`) | Proxy → KI-Dienst | Passende Posten |
| Immer (Kern, nur bei „Aus Foto“) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern, nur bei „Aus Foto“) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch |

Nie übertragen: Kunden, Anschriften, Rechnungen, Beträge, Firmendaten, Bankverbindung.

### Ergänzung 17.12.2026 (Funktionen aus der Nachbesserung nach 46 Videos)
Alles Folgende bleibt auf dem iPhone oder verlässt es nur, wenn der Nutzer selbst sendet oder teilt:

| Funktion | Daten | Wohin | Hinweis |
| --- | --- | --- | --- |
| Logo, Fotos zur Leistung, Unterschrift | Bilder | nur Gerät (Application Support/Handfest/Bilder, Dateischutz „complete“) | im PDF nur, wenn der Nutzer teilt; beim Löschen mitgelöscht |
| Sichern und Einlesen (Mehr) | Dokumente, Kunden, Artikel, Firmendaten, Bilder, gesendete Rechnungen in einer Datei `.metriva` (unverschlüsselt, mit Prüfsumme) | dorthin, wo der Nutzer sie ablegt | die Kopie im Zwischenspeicher wird nach dem Teilen gelöscht; Einlesen ergänzt nur, überschreibt nie |
| Per E-Mail senden / Erinnerung | Kundenadresse, PDF, XRechnung | Mail-App des Nutzers (Apple-Mailfenster), kein eigener Server | Nutzer tippt selbst „Senden“ |
| Kunden aus Kontakten | nur der eine gewählte Kontakt (Name, Firma, Mail, Telefon, Adresse) | nur Gerät | Systemauswahl ohne Kontakte-Freigabe, kein Zugriff aufs Adressbuch |
| Zahlcode (GiroCode) | Firmenname, IBAN, BIC, Betrag, Rechnungsnummer | nur im PDF (auf dem Gerät erzeugt) | |
| Mitteilung bei Fälligkeit | Rechnungsnummer | lokale Mitteilung (iOS), kein Server | standardmäßig aus; ohne Betrag/Kundenname |
| CSV für den Steuerberater | gesendete Rechnungen eines Jahres, keine Entwürfe | temporäre Datei auf dem Gerät | Nutzer teilt selbst |
| Alle Rechnungen sichern (ZIP, seit 28.12.) | PDF und XRechnung aller gesendeten und stornierten Rechnungen | temporäre Datei auf dem Gerät | Nutzer teilt selbst |

App-Store-Datenschutzangaben (Vorschlag): „Fotos“ (nur bei „Aus Foto“, an den KI-Dienst, nicht verknüpft, kein Tracking),
„Andere Diagnosedaten/Kennung“ nur die zufällige Geräte-Kennung am Proxy (Missbrauchsschutz, nicht verknüpft). Dazu „Andere Nutzerinhalte“ für die freiwillige
Beschreibung. Sonst „Daten werden nicht erfasst“. `Resources/PrivacyInfo.xcprivacy` nennt dieselben drei Punkte.
