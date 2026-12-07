# Wiederwert gegen SellRaze: Funktions- und Design-Inventar (Paket DA-Z2-0010)

- Datum: 6.12.2026. Erstellt von Zugang 2 (Helfer, Opus 5.5).
- Anlass: Entscheidung Niels vom 6.12.2026 „SellRaze zu 100 %“ mit Aussehen-Mischung SellRaze + Cal-AI-Stil
  (`koordination/zugang2/apps/Wiederwert.md`, Abschnitt „Zwischenziel SellRaze zu 100 %“).
- Geprüfter Stand Wiederwert: `claude/project-thread-e4wcma` @ `d11e8d22` (= Sicherungszweig `claude/wiederwert-sicherung-2026-12-06`),
  `Apps/Wiederwert` und Kern `Packages/PhotoCore`. Geprüft ist die TestFlight-Fassung (neue Oberfläche an, `Sources/NewSurface.swift`);
  wo eine Funktion nur auf der neuen Oberfläche da ist, steht das dabei.
- Vorbild für Aufbau und Zählweise: `Apps/GainPlate/docs/calai-test-2026-12-06.md`.
- **Grenzen:** Kein Gerätetest, keine Installation von SellRaze, kein Bildvergleich. Geprüft ist, ob die Funktion im Code da und für
  Nutzer erreichbar ist. Von SellRaze wurden keine Texte und Bilder übernommen; alle Beschreibungen sind in eigenen Worten.

## 0 Quellen (Abruf 6.12.2026)

| Kürzel | Quelle | Stand |
| --- | --- | --- |
| A-US | App Store USA, https://apps.apple.com/us/app/-/id6455042085 (Beschreibung, Neu-Liste, Käufe, 4 Bewertungen mit Antworten) | erreicht. 4,8 Sterne / rund 45.000 Bewertungen, Fassung 5.32, iOS 16.4+, 6 Sprachen (EN, FR, DE, IT, PL, ES) |
| A-DE | App Store Deutschland, https://apps.apple.com/de/app/-/id6455042085 | erreicht. 4,7 / 244, Beschreibung nur Englisch, 3 Bewertungen mit Antworten |
| A-Neu | „Neu“-Liste beider Stores (Fassungen 5.8 bis 5.32, Juni bis Dezember 2026) | erreicht, aber nur allgemeine Sätze („Fehler behoben, schneller“); **keine einzelne Funktion daraus ablesbar** |
| A-Bild | Bildschirmfoto-Beschreibungen im App Store | **nicht vorhanden**: die Seite liefert nur Bilder ohne Beschriftung |
| W | Website sellraze.com (Start, /mobile, /about, Blog) | **Quelle nicht erreichbar** (Netz der Arbeitsumgebung). Nur Auszüge aus Suchtreffern der Websuche, als „W (Auszug)“ gekennzeichnet |
| W-Hilfe | Hilfe/FAQ von SellRaze | **Quelle nicht erreichbar**; eine eigene Hilfe-Seite wurde auch in der Suche nicht gefunden. Ein FAQ-Auszug zu Plattformen kam über die Suche |
| D | Drittseiten: gistdam.com, fluf.io (Vergleich, Anbieter FLUF), f6s.com, coldiq.com, toolverto.com | **nicht geöffnet**, nur Suchtreffer-Auszüge; teils widersprüchlich |
| B | Bewertungen: A-US, A-DE; justuseapp.com | A-US/A-DE erreicht; justuseapp **nicht erreichbar** (nur Suchtreffer-Auszug) |
| YC, PW | Y-Combinator-Vorstellung, Adapty-Bezahlseiten-Sammlung | **Quelle nicht erreichbar** |

Belegstufe je Zeile: A = App Store selbst, W = Website-Auszug, D = Drittseite, B = Bewertung. Eine Funktion mit nur D/B-Beleg
ist unsicher und mit „(unsicher)“ markiert.

## 1 Ergebnis

Zählweise wie GainPlate: ganz = 1, teilweise = ½ (Spalte „mit halben Punkten“). **Ausgenommen** = braucht einen eigenen Server mit
Nutzerkonto oder das Plattform-Konto des Nutzers (Entscheidung Niels: nicht nachbauen). Angekündigte, noch nicht erschienene
SellRaze-Funktionen zählen nicht mit (Abschnitt 3).

| Bereich | Funktionen | ganz | teilweise | fehlt | ausgenommen | ganz / Gesamt | ganz / (Gesamt − ausg.) | mit halben Punkten, Gesamt | mit halben Punkten, ohne ausg. |
|---|---|---|---|---|---|---|---|---|---|
| Erfassen | 6 | 3 | 1 | 2 | 0 | 50 % | 50 % | 58 % | 58 % |
| Wert | 3 | 1 | 2 | 0 | 0 | 33 % | 33 % | 67 % | 67 % |
| Inserat | 5 | 4 | 1 | 0 | 0 | 80 % | 80 % | 90 % | 90 % |
| Einstellen / Plattformen | 8 | 1 | 2 | 0 | 5 | 13 % | 33 % | 25 % | 67 % |
| Verwaltung / Stapel | 5 | 3 | 0 | 2 | 0 | 60 % | 60 % | 60 % | 60 % |
| Verkauf / Nachverfolgung | 7 | 3 | 0 | 2 | 2 | 43 % | 60 % | 43 % | 60 % |
| Konto / Abo | 7 | 4 | 2 | 0 | 1 | 57 % | 67 % | 71 % | 83 % |
| Sonstiges | 2 | 0 | 0 | 1 | 1 | 0 % | 0 % | 0 % | 0 % |
| **Gesamt** | **43** | **19** | **8** | **7** | **9** | **44 %** | **56 %** | **53 %** | **68 %** |

**Kurz:** Von den 34 Funktionen, die Wiederwert ohne Konto und Server haben darf, sind 19 ganz da (56 %), mit halben Punkten 68 %.
Stärkster Bereich ist das Inserat (90 %), schwächste nachbaubare Bereiche sind Wert (33 % ganz) und Erfassen (Strichcode und
Eintippen fehlen). Die großen SellRaze-Versprechen (direkt auf viele Plattformen einstellen, nach Verkauf überall entfernen,
Versandetikett) sind alle ausgenommen; dort hat Wiederwert eine ehrliche Übergabe von Hand.

## 2 Einzelliste

Zeichen: ✔ ganz, ◐ teilweise, ✘ fehlt, ⊘ ausgenommen. Pfade relativ zu `Apps/Wiederwert/`, Kern zu `Packages/PhotoCore/Sources/PhotoCore/`.

### Erfassen

| Nr. | SellRaze-Funktion (eigene Worte) | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| E1 | Teil fotografieren, die App erkennt, was es ist | A | ✔ ganz | `Sources/Recipe.swift:113` (`scanConfig`), Auswertung über Rezept `proxy/src/recipes/resale.ts`; Ergebnis `Sources/Models.swift:6` (`ResaleAnalysis`) |
| E2 | Mehrere Fotos je Teil | B (A-US, „Fotos reichen zum Einstellen“) | ✔ ganz | `Sources/Recipe.swift:123` (`extraShots`: Etikett, Mängel), `Sources/ResultForm.swift:48` (höchstens 3 in der Leiste), Teilen aller Fotos nur neue Oberfläche `Sources/ResultForm.swift:58` |
| E3 | Strichcode scannen, daraus Titel und Text | A | ✘ fehlt | kein Strichcode-Leser in App oder Kern (Suche nach `barcode`/`DataScanner` ohne Treffer im Kern-Teil für Wiederwert) |
| E4 | Stichwort eintippen statt Foto, daraus Inserat | A | ✘ fehlt | nur Konzept `docs/konzept-eintippen-ohne-foto.md:1` („nicht bauen“). Das Textfeld `Sources/Recipe.swift:122` ergänzt nur ein Foto |
| E5 | Foto aus der Mediathek wählen | B (Fotos in der App bearbeiten/verlieren) | ✔ ganz | Kern `Capture/CaptureView.swift:280` (`PhotosPicker`) |
| E6 | Fotos für das Inserat aufbereiten (Zuschnitt) | B (Entwickler-Antwort A-US nennt behobenen Bild-Zuschnitt) (unsicher) | ◐ teilweise | Freistellen im „Fotostudio“ `Sources/Views/ItemResultView.swift:696`, Original bleibt `Sources/Models.swift:143`; eigenes Zuschneiden fehlt |

### Wert

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| W1 | Preisvorschlag aus dem Vergleich mit laufenden Online-Angeboten | A | ◐ teilweise | grobe KI-Orientierung je Plattform `Sources/Selling.swift:7` (`estimate`), `:17` (`orderedMarkets`), ehrlich als „grob“ gekennzeichnet und im Profil abschaltbar `Sources/Views/OtherViews.swift:219`; **kein** Abgleich mit echten laufenden Angeboten |
| W2 | Kürzlich verkaufte Preise ähnlicher Teile zeigen | D (gistdam, Auszug) (unsicher) | ◐ teilweise | öffnet die eBay-Seite „verkaufte Artikel“ mit belegten Suchwörtern `Sources/Views/ItemResultView.swift:1242`, `Sources/Selling.swift:422`; die Preise kommen nicht in die App, der Nutzer trägt seinen ein |
| W3 | Preis-Check vor dem Kauf („lohnt sich der Einkauf?“) | B (A-US, Händler nutzt ihn beim Einkauf) | ✔ ganz | eigener Reiter „Angebot prüfen“ `Sources/Views/RootView.swift:26`, `Sources/Views/BargainView.swift:6`, Urteil nur mit Vergleichspreis `Sources/Selling.swift:798` |

### Inserat

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| I1 | Titel automatisch | A | ✔ ganz | `Sources/Selling.swift:316` (nur belegte Angaben, `safeTitle`) |
| I2 | Beschreibung automatisch | A | ✔ ganz | `Sources/Selling.swift:305` (`listing`) |
| I3 | Felder vorbefüllt: Titel, Maße, Preis, Kategorie | W (Auszug /mobile) | ◐ teilweise | Kategorie je Plattform `Sources/PlatformCategory.swift:88`, Marke/Größe/Zustand als Auswahlzeilen `Sources/FactPick.swift:73` (neue Oberfläche); **Maße fehlen**, Preis wird bewusst nicht vorgeschlagen (APP.md „KI-Preis später“) |
| I4 | Inserat vor dem Einstellen bearbeiten (Preis, Angaben, Versand) | B (A-US: Preise speichern, Versandangaben ändern) | ✔ ganz | Ergebnis-Formular `Sources/Views/ItemResultView.swift`, eigener Preis `Sources/PriceChoice.swift`, Nachbearbeiten im Stapel `Sources/Views/StackItemEditCard.swift:8` |
| I5 | Inserat je Plattform passend | A („Lieblings-Marktplätze wählen“) | ✔ ganz | `Sources/Selling.swift:305` (`for platform`), Hashtags nur Vinted `:212`, Preisart nur Kleinanzeigen `Sources/PriceKind.swift` |

### Einstellen / Plattformen

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| P1 | Eigene Marktplätze auswählen | A | ✔ ganz | Fragebogen `Sources/Recipe.swift:175`, Plattformen `Sources/Selling.swift:177` |
| P2 | Viele Plattformen (Eigenangabe bis 10: eBay, Facebook, Amazon, Mercari, Depop, Poshmark, Whatnot, Vinted, OfferUp, GOAT) | W (Blog-Auszug; Website-FAQ nennt nur 6, widersprüchlich) | ◐ teilweise | 3 Plattformen für Deutschland: Vinted, Kleinanzeigen, eBay `Sources/Selling.swift:178`; willhaben u. a. fehlen |
| P3 | Auf mehreren Plattformen gleichzeitig direkt einstellen | A | ⊘ ausgenommen | braucht Plattform-Login des Nutzers. Ersatz: Übergabe je Plattform (Teilen, Kopieren, Plattform-Seite öffnen) `Sources/Selling.swift:183` (`sellURL`), Vorschau `Sources/ListingPreview.swift` |
| P4 | Marktplatz-Konten verbinden | B (A-US: Verbinden schwierig) | ⊘ ausgenommen | Konto der Plattform |
| P5 | Vorhandene Inserate von eBay importieren | B (A-US: Import scheiterte) | ⊘ ausgenommen | Konto der Plattform |
| P6 | Inserate auf anderen Plattformen nachträglich ändern, Massen-Änderung | B (A-US: Ändern ging nicht), D | ⊘ ausgenommen | Konto der Plattform |
| P7 | Nach dem Verkauf automatisch überall entfernen | D (fluf.io, Blog-Auszug), B (justuseapp: geht nicht) | ⊘ ausgenommen | Konto der Plattform. Ersatz-Idee siehe Lücke L9 |
| P8 | Viele Teile auf einmal einstellen (aus Tabelle oder vom Handy) | W (Blog-Auszug, ab Stufe Pro) | ◐ teilweise | Stapel nacheinander mit „Nächstes offenes Teil“ / „Weiter fotografieren“ `Sources/AfterShare.swift:39`, `:41`; Angaben gesammelt bestätigen `Sources/Selling.swift:280`; **kein Tabellen-Import** |

### Verwaltung / Stapel

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| V1 | Eine Übersicht aller Teile und aktiven Inserate | W (Blog-Auszug), D | ✔ ganz | Reiter Stapel `Sources/Views/RootView.swift:20`, `Sources/Views/StackView.swift:7`, Zeilen wie „meine Inserate“ `Sources/StackRowContent.swift` (neue Oberfläche) |
| V2 | Gesamtwert des Bestands | W (Blog-Auszug) | ✔ ganz | `Sources/Selling.swift:28` (`openValue`, nur selbst gesetzte Preise) |
| V3 | Stückzahl je Artikel (Menge) | D (unsicher) | ✘ fehlt | Teil hat kein Mengenfeld `Sources/Models.swift:134` (`ClosetItem`) |
| V4 | Einkaufspreis / Kosten je Teil | D (unsicher; fluf.io sagt: fehlt bei SellRaze) | ✘ fehlt | kein Feld in `Sources/Models.swift:134` |
| V5 | Suchen und Filtern | D | ✔ ganz | Suche `Sources/Views/StackView.swift:161`, Filter `Sources/StackFilter.swift:10` |

### Verkauf / Nachverfolgung

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| S1 | Verkauf eintragen | W (Blog-Auszug) | ✔ ganz | von Hand `Sources/Views/SellPlanView.swift:475` (`markSold`), langes Drücken im Stapel; automatisch erkennen wäre ⊘ (Konto) |
| S2 | Auswertung: Umsatz, Zahl verkauft und eingestellt, Durchschnittspreis | W (Blog-Auszug) | ✔ ganz | `Sources/Selling.swift:25` bis `:35` (`Summary`), Reiter Einnahmen `Sources/Views/OtherViews.swift:6`, Kurve `Sources/Views/EarningsExtras.swift:33` |
| S3 | Gewinn (Erlös minus Einkauf) | W (Blog-Auszug; D bestreitet) (unsicher) | ✘ fehlt | ohne Einkaufspreis (V4) kein Gewinn; „Dir bleiben“ nach Gebühren gibt es je Teil `Sources/Shipping.swift:227` |
| S4 | Auswertung für einen gewählten Zeitraum | W (Blog-Auszug) | ✘ fehlt | Einnahmen nur gesamt und als Kurve, keine Zeitraum-Wahl |
| S5 | Versandetikett erstellen | A | ⊘ ausgenommen | braucht Konto und Zahlung beim Versanddienst; Wiederwert rechnet Porto nach Paketgröße `Sources/Shipping.swift:7` |
| S6 | Abholung durch den Versanddienst bestellen | A | ⊘ ausgenommen | wie S5 |
| S7 | Versandangaben festlegen und ändern | B (A-US) | ✔ ganz | `Sources/Views/ShippingSection.swift:5`, Paketgröße und „Versand inklusive“ `Sources/Models.swift` (`parcelSize`, `shippingIncluded`) |

### Konto / Abo

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| K1 | Konto anlegen und anmelden | B (A-DE: Konto ging in der EU nicht; abgemeldet) | ⊘ ausgenommen | bewusst kein Konto, Daten nur auf dem iPhone |
| K2 | Abo mit Testzeit (laut DE-Bewertung 3 Tage) | A, B | ✔ ganz | 7 Tage beim Jahresabo `Sources/Recipe.swift:51` |
| K3 | Mehrere Stufen nach Menge (Plus, Pro, Elite; Monat und Jahr) | A (Käufe-Liste), W (Blog: Elite bis 250 Inserate/Monat) | ◐ teilweise | eine Stufe, Monat oder Jahr, mit offener fairer Grenze 25 am Tag / 150 im Monat `Sources/FairCap.swift:19`, `:21`. Mehr Stufen widersprächen der ehrlichen, einfachen Bezahlseite |
| K4 | Kostenlos nur begrenzt („Einstellen braucht ein Abo“) | A | ✔ ganz | 3 Gratis-Teile `Sources/Recipe.swift:47` |
| K5 | Konto und Daten löschen | B (A-US: nach Löschen blieben Daten) | ✔ ganz | „Alle Daten löschen“ `Sources/Views/OtherViews.swift:276` (lokales Gegenstück, löscht wirklich) |
| K6 | Hilfe / Kontakt zum Anbieter | A (E-Mail in Antworten) | ✔ ganz | Hilfe-Link `Sources/Recipe.swift:60` |
| K7 | Sechs Sprachen | A | ◐ teilweise | Deutsch und Englisch `Resources/de.lproj`, `Resources/en.lproj` |

### Sonstiges

| Nr. | SellRaze-Funktion | Beleg | Wiederwert | Fundstelle / Grund |
|---|---|---|---|---|
| X1 | Kurzvideo-Feed beim Öffnen der App | B (A-US Okt. 2025, als störend beklagt) | ✘ fehlt | **nicht empfohlen** (lenkt vom Verkaufen ab, Bewertung dagegen) |
| X2 | Auch auf Android und im Netz, gleicher Bestand | A (Google Play laut Suche), D | ⊘ ausgenommen | geräteübergreifender Bestand braucht Konto und Server |

## 3 Nicht gezählt: angekündigt bei SellRaze („bald“, A)

| Angekündigt | Wiederwert heute |
|---|---|
| Nachrichten aller Plattformen an einer Stelle | ⊘ ausgenommen (Plattform-Konto) |
| Automatische Antworten auf häufige Käuferfragen | Vorlagen zum Kopieren (verfügbar, Preis, Versand, Abholung) `Sources/BuyerReplies.swift:28`, Karte im Stapel `Sources/Views/StackView.swift:554` |
| KI hilft beim Verhandeln | Käuferseite: Gegenangebot nur mit Vergleichspreis `Sources/Selling.swift:808`, `Sources/Views/BargainView.swift:330` |
| Spam-Filter | ⊘ ausgenommen |

## 4 Was Wiederwert hat und SellRaze nicht (laut Quellen)

- Belegregel: keine Marke, Größe, kein Material ohne Beleg oder Bestätigung (`Sources/Selling.swift`, `safe…`).
- Zustand „In Wiederwert fertig, bei der Plattform ergänzen“ mit genannter Pflichtangabe (`Sources/Selling.swift:1508`).
- „Dir bleiben“ nach Gebühren und Porto je Plattform (`Sources/Shipping.swift:211`).
- Erinnerung an Ladenhüter mit Preis-Senkvorschlag, nur auf Wunsch (`Sources/Selling.swift:698`, `:704`).
- Angebot prüfen als eigener Reiter (Käufer-Sicht), Tabelle (CSV) auch ohne Abo (`Sources/Selling.swift:671`), Sparziel und Abzeichen.
- Kein Konto, Daten nur auf dem iPhone; deutsche Plattformen und Euro.

## 5 Design-Tabelle je Hauptbildschirm

Grundlage SellRaze (Anordnung, Ablauf), dazu gezielt Cal-AI-Stil, wie er bei GainPlate funktioniert (ruhige Karten mit Schatten,
Kapsel-Hauptknopf, große runde Zahlen, viel Weißraum, Plus-Knopf mit Auswahl, laufende Auswertung als Karte, Kurzanleitung vor dem
ersten Foto). **Grenze:** Die Bildschirmfotos von SellRaze sind ohne Beschriftung, die Website war nicht erreichbar. Die
SellRaze-Spalte nennt darum nur, was Beschreibung, Website-Auszüge und Bewertungen belegen; Farben, Schriften und genaue Anordnung
sind **nicht belegt** und vor dem Bau am Gerät nachzusehen. Heutiger Stil Wiederwert: Karten mit feinem Rand ohne Schatten, Knopf
Radius 12 (`Sources/Design/SurfaceStyle.swift:126`, `:127`); `stage2` ist dort als Platz für die Umstellung vorgesehen (`:134`).

| Bildschirm | SellRaze-Element (Beleg) | Cal-AI-Element (GainPlate) | Wahl + Grund |
|---|---|---|---|
| Start | öffnet mit Kurzvideo-Feed (B, beklagt) | „Heute“: eine große runde Zahl oben, darunter ruhige Karten, laufende Auswertung als Karte | **Cal AI.** Oben eine große Zahl („3 Teile brauchen dich“ bzw. Summe bestätigter Preise), darunter die nächste Aufgabe als Karte mit Schatten. Kein Feed: Bewertung dagegen, lenkt ab |
| Hauptknopf / Erfassen | ein Weg „Foto, Strichcode oder Stichwort“ (A) | Plus-Knopf mit Auswahlblatt (Foto, Strichcode, Beschreiben) | **Mischung:** SellRaze-Umfang der Wege, Cal-AI-Form (Kapsel-Plus unten Mitte, Blatt mit drei großen Zeilen). Kurzanleitung vor dem ersten Foto wie GainPlate C17 |
| Kamera | Foto in Sekunden zum Inserat (A) | ruhige Vollbild-Kamera, Hinweis oben, ein runder Auslöser | **Cal AI** (Kern-Kamera bleibt), dazu SellRaze-Gedanke „ein Foto genügt“ (sofort auswerten, schon so `Sources/Recipe.swift`) |
| Auswerten | nicht belegt | „Plan wird erstellt“ mit mitlaufender Prozentzahl, Ergebnis als Karte auf dem Start, falls man weggeht | **Cal AI:** große Prozentzahl, und die Auswertung läuft als Karte im Stapel weiter. Grund: kurzes Warten fühlt sich ruhig an |
| Ergebnis / Inserat-Formular | Formular mit vorbefüllten Feldern (Titel, Maße, Preis) (W-Auszug) | Werte als Kacheln mit großen runden Zahlen, antippen zum Ändern | **SellRaze-Anordnung** (Formular von oben nach unten, schon `Sources/ResultForm.swift`), **Cal-AI-Stil** für den Preis: eine große Zahl mit Spanne darunter in einer Karte mit Schatten. Grund: Formular ist der gewohnte Inserat-Ablauf, die große Zahl macht den Wert sofort lesbar |
| Plattform-Wahl / Übergabe | Marktplätze wählen, dann gleichzeitig veröffentlichen (A); beim Veröffentlichen verrutschte die Ansicht (B) | eine Kapsel-Haupttaste fest unten, sonst nichts Lautes | **SellRaze-Ablauf** (Plattformen als Auswahl-Chips, dann ein Knopf), **Cal-AI-Form** (feste Kapsel unten). Ehrlicher Text: „übergeben“, nicht „veröffentlicht“. Feste Taste verhindert das in B beklagte Verrutschen |
| Stapel / Inventar | Übersicht mit aktiven Inseraten, Bestandswert, Verkäufen (W-Auszug) | Liste mit Uhrzeit, Wochenleiste, viel Weißraum | **SellRaze-Inhalt** (Zeilen mit Foto, Preis, Stand; Bestandswert oben), **Cal-AI-Stil** (Karten mit Schatten statt Rand, mehr Abstand, Bestandswert als große Zahl). Filter-Chips bleiben |
| Einnahmen / Auswertung | Umsatz, verkauft, eingestellt, Durchschnitt, Zeitraum (W-Auszug) | Fortschritt: Kurve mit Zeitraum-Umschalter, Ring zum Ziel, große Zahlen | **Cal AI** für Form (Zeitraum-Umschalter als Kapsel-Segmente, Sparziel-Ring, große Summe), **SellRaze** für Kennzahlen (dazu Gewinn, sobald V4 gebaut) |
| Angebot prüfen | Preis-Check beim Einkauf (B) | Ergebnis als eine große Zahl mit kurzem Urteil | **Cal AI:** Urteil in einem Wort und eine große Zahl, darunter Begründung. SellRaze hat hier keinen eigenen Bildschirm belegt |
| Bezahlseite | mehrere Stufen, 3 Tage Test (A, B) | eine ruhige Seite, Kapsel-Knopf, klare Testzeit | **Cal AI / heutiger Kern** („calm“). Keine Stufen-Auswahl: ehrliche, einfache Bezahlseite (Projektregel) |
| Profil | Konto, Abo (A) | Liste in Gruppen, Schalter, Hilfe, Rechtliches | **Cal AI** (gruppierte Liste wie heute `CoreSettingsView`); ohne Konto-Bereich |

## 6 Lücken als Vorschläge für Bau-Pakete

Reihenfolge nach Nutzen für den Vergleich. Aufwand S = bis 1 Paket ohne Kern, M = mehrere Dateien oder Kern-/Vermittler-Wunsch an
Zugang 1, L = neue Datenquelle oder Prüfung durch Niels nötig. Pakete legt Zugang 1 an.

| Nr. | Ziel | Funktion | Aufwand | Hinweis |
|---|---|---|---|---|
| L1 | Preis aus echten Vergleichsangeboten in der App zeigen (Spanne mit Quelle, z. B. eBay-Suche über den Vermittler) | W1, W2 | L | neue Datenquelle, Datenblatt und Zustimmung ändern sich; eBay-Bedingungen prüfen; Vermittler speichert weiter nichts |
| L2 | Strichcode scannen (Bücher, Spiele, Technik) und daraus Inserat | E3 | M | Kern-Wunsch (Kamera im Kern); GainPlate hat einen Strichcode-Ablauf als Vorlage |
| L3 | Teil beschreiben statt fotografieren | E4 | M | Konzept `docs/konzept-eintippen-ohne-foto.md` liegt vor; Vermittler muss Text ohne Foto erlauben |
| L4 | Einkaufspreis am Teil, Gewinn in Einnahmen | V4, S3 | M | Feld lokal, Gewinn nur, wenn Einkaufspreis eingetragen |
| L5 | Zeitraum-Wahl in Einnahmen (Woche, Monat, Jahr, alles) | S4 | S | Kapsel-Segmente wie GainPlate |
| L6 | Maße im Inserat (Länge, Breite; bei Kleidung optional) | I3 | S | nur aus Eingabe des Verkäufers oder belegt, Belegregel gilt |
| L7 | Menge je Teil (gleiche Teile mehrfach) | V3 | S | Stapel-Summe und Verkauf je Stück |
| L8 | Viele Teile aus einer Tabelle (CSV) anlegen | P8 | M | Gegenstück zum vorhandenen CSV-Export |
| L9 | Ersatz für „nach Verkauf überall entfernen“: beim Eintragen des Verkaufs Liste der anderen Plattformen mit „dort löschen“-Link | P7 (Ersatz) | S | zählt nicht als SellRaze-Funktion (ausgenommen), schließt aber die größte Klage |
| L10 | Foto zuschneiden | E6 | S | Original bleibt erhalten (W-A9) |
| L11 | Weitere Plattform(en), z. B. willhaben (AT) | P2 | M | Pflichtfelder und Gebühren je Plattform belegen |
| L12 | Weitere Sprachen | K7 | L | Portfolio-Frage an Niels; heute Projektregel DE + EN |
| – | Abo-Stufen, Kurzvideo-Feed | K3, X1 | – | **nicht empfohlen** (ehrliche Bezahlseite; Feed beklagt) |
| – | Design-Umstellung nach Abschnitt 5 (`SurfaceStyle.stage2`: Schatten, Kapsel, große Zahlen) | Design | M | nur hinter `NewSurface`, Freigabe Niels |

Mit L1 bis L8 und L10 bis L11 stiege „ganz / (Gesamt − ausgenommen)“ rechnerisch von 56 % auf etwa 91 % (31 von 34); offen
blieben Kurzvideo-Feed (bewusst nicht), Stufen und Sprachen.
