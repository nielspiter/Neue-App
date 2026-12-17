# Freigabe-Prüfung Metriva (intern Handfest)

- **Code-Stand:** `369c75b6` (Zweig `claude/handfest-erechnung`), geprüft am **2026-12-17**
- **Maßstab:** Messlatte Fassung 3.2 (`docs/MESSLATTE.md` auf `cznay1`), Freigaberegel Nr. 11, dazu Nr. 12, 13, 24, 36, 37, 38; Projektstandard Design (`koordination/DESIGN_STANDARD.md`)
- **Art der Prüfung:** Bau-Chat liest Code, Tests, Prüfläufe und Bildschirmfotos. Kein iPhone, kein Rundgang, keine Testfotos gegen die KI. Diese Prüfung ist **vorläufig** (Messlatte: Selbstbewertung zählt erst nach unabhängiger Gegenprüfung).
- **Testversion:** TestFlight 1.0.0 (11) = Stand `ae5b49a9`. Bis `369c75b6` hat sich am Code nur die Hilfe für Bildschirmfotos geändert (`RootView.swift`, `ScreenshotSupport.seedIfRequested`). Der Prüflauf 49994818623 für diesen Stand ist grün (Handfest gebaut, Tests grün). Eine Freigabe gilt aber nur für genau einen Stand. Deshalb braucht es vor dem Einreichen eine neue Testversion (Build 12) von genau dem Stand, der freigegeben werden soll.

## Urteil: einreichbar – **nein**

Kurz gesagt: Rechnung, Angebot, PDF und E-Rechnung sind gebaut, laufen durch die automatischen Tests und sind belegt. Die E-Rechnung wurde mit Mustang geprüft: 4 Beispiel-Dateien sind gültig. Für eine Freigabe fehlen aber fast alle **Nachweise**, die die Regel Nr. 11 verlangt:
1. Für den neuen Zweck (Rechnungen für Handwerker) gibt es im Soll **keine Pflichtpunkte, keinen Anspruchssatz und keinen Freigabetest**. Die Tabellen P1–P7 und der Freigabetest in `SOLL.md` gehören zur alten Mieter-App. Ohne festgelegten Maßstab kann man die Freigabe nicht bestehen.
2. Sechs **Sperrpunkte aus Teil A** sind nicht voll erfüllt oder ungeprüft (A1, A3, A4, A12, A19, A20). Es gab **keinen Rundgang auf dem iPhone**: kein Testkauf, keine größte Schrift, kein VoiceOver, keine echte Kamera.
3. Die Funktion **„Aus Foto“ läuft heute nur im Beispiel-Modus**. Das OpenAI-Guthaben ist leer, und der Freigabetest mit verdeckten Fotos wurde nie gefahren. Der letzte Lauf des Rezepts `repair` vom 29.11. galt noch dem alten Zweck: 2 Sperrfehler, 8 von 15 richtig.
4. Es gibt **keinen belegten Vergleich** mit der stärksten Alternative und keine Ausnahme nach Nr. 12.
5. Dinge, die nur der Inhaber erledigen kann, fehlen noch: App Store Connect (Produkte, Preise), Name und Anschrift auf der Datenschutzseite, Markenprüfung „Metriva“.

**Punktzahl (Schätzung, siehe unten): etwa 65 von 100.** Die Einreichungsgrenze liegt bei 85, das Grundniveau bei 70.

---

## 1. Bedingungen der Freigaberegel Nr. 11

Wer: **Chat** = Bau-Chat kann es allein · **iPhone** = braucht einen Test des Inhabers am iPhone · **Inhaber** = Entscheidung des Inhabers oder App Store Connect · **Prüfer** = unabhängiger Prüf- oder Test-Strang

| # | Bedingung | Stand | Beleg | Was fehlt | Wer |
| --- | --- | --- | --- | --- | --- |
| 1 | Mindestens 85 Punkte | **offen** (Schätzung ≈ 65) | Abschnitt 2 dieser Datei; letzte geprüfte Zahl 56,4 vom 28.11. galt noch der alten Mieter-App | Sperrpunkte schließen, Belegfotos am aktuellen Stand, Gegenprüfung durch den Prüfer-Strang | Chat + Prüfer |
| 2 | Alle Pflichtpunkte des eigenen Solls bestanden | **nicht prüfbar** | `SOLL.md` Abschnitt 0 nennt K1–K9 und „Kein KI-Look“, aber ohne Pflicht-Tabelle mit Prüfkriterium und Belegstufe. P1–P7 gehören zum alten Zweck. Ersatzweise bewertet: K7 „Aus Foto“ nur teilweise (Beispiel-Modus, Sicherheitshinweis fehlt), K1 teilweise (Gruppen statt Filter, bezahlte nur die letzten 5) | Pflicht, Vorsprung und Vermeiden für den neuen Zweck in `SOLL.md` schreiben, dann jeden Punkt belegen | Chat (Entwurf), Inhaber/Messlatte-Strang bestätigen |
| 3 | Kein offener Sperrpunkt (A-Punkte mit ⛔) | **offen** | A21 erfüllt (Foto `Handfest-9-zustimmung.jpg`, Kern `AIConsent`/`ScanFlow`). A1, A3, A4, A12, A19, A20 nur teilweise (Einzelheiten in Abschnitt 2). Dazu die Sperrpunkte aus 3.2: Nr. 24 (Direktvergleich), Nr. 30 (Grundabläufe nicht schlechter als die Konkurrenz; die Tipper sind bisher nur aus dem Code geschätzt, `entwuerfe/nachbesserung-46-videos.md` Abschnitt 2), Nr. 40 Fragen 4/6/7/8/29 nicht beantwortet | Rundgang, Testkauf, größte Schrift und VoiceOver am iPhone; Belegfotos; Freigabetest | Chat + iPhone |
| 4 | Kein Sperrfehler im Freigabetest | **nicht geprüft** | Für den neuen Zweck ist kein Freigabetest festgelegt. Alter Stand (`docs/qualitaet/Handfest/kennzahlen.md`, 29.11., Mieter-Zweck): **2 Sperrfehler**. Was kostenlos testbar ist, ist teilweise abgesichert: Vorschläge zählen erst nach Bestätigung (`Billing.swift` `totals`, `DocumentPDF`, `XRechnung` filtern `isSuggestion`; Tests `BillingTests` Zeilen 51/73, `BillingStoreTests` Zeile 17) | Sperrfehler im Soll festlegen (z. B. ein unbestätigter Vorschlag landet in PDF, XML, Summe, CSV oder Erinnerung; Umsatzsteuer beim Kleinunternehmer; doppelte Nummer; Anleitung bei Strom oder Gas). Verdeckter Satz mit mindestens 20 Fotos vom Test-Strang. Lauf mit dem Modell, das später wirklich ausliefert | Chat (Soll, Tests), Prüfer (verdeckter Satz), Inhaber (Guthaben, Modell) |
| 5 | Mindestleistung bei lösbaren Fällen | **nicht geprüft** | Lösbare und nicht entscheidbare Fälle für „Aus Foto“ sind nicht benannt (Nr. 13) | wie Nr. 4; Regel getrennt nach: richtig gelöst, richtig abgelehnt, unnötig abgelehnt, gefährlich falsch | Chat + Prüfer |
| 6 | Technik-Rundgang am selben Stand bestanden | **nicht geprüft** | Nur Bau und Unit-Tests sind grün (Lauf 49994818623; 47 Tests laut `UEBERGABE.md`). Bildschirmfotos v2 vom 17.12. Kein Stufe-1-Bericht. Auffällig auf den Fotos: Hauptknopf auf „Senden“ halb unter der Menüleiste (`Handfest-5-senden.jpg`), unschöner Umbruch „(19 / % / 7 %)“ auf „Ihr Betrieb“ (`Handfest-2-betrieb.jpg`), auf der Bezahlseite liegt ein drittes Element halb unter dem unteren Block (`Handfest-10-bezahlseite.jpg`) | Automatischen Rundgang anstoßen (falls der Workflow Handfest kennt); am iPhone: frische Installation, größte Schrift, VoiceOver, dunkel, Sprache wechseln, Kamera | Chat + iPhone |
| 7 | Datenblatt-Prüfung am selben Stand bestanden | **offen** | Datenblatt steht in `APP.md` (Stand 14.12. + Ergänzung 17.12.), passt zu `docs/handfest/privacy.html`. Am gebauten Stand **nicht geprüft**: kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Ortsangaben im Foto, keine Fotos im Protokoll des Vermittlers. Für Handfest gibt es keine `DataSheetTests` (`UEBERGABE.md`) | Test wie bei den anderen Apps anlegen (ohne Kern-Änderung); Proxy-Protokoll prüfen | Chat |
| 8 | Vergleich mit der stärksten Alternative belegt, oder Ausnahme nach Nr. 12 | **offen** | Keine stärkste Alternative für den neuen Zweck benannt (Kandidaten: Invoice Simple; kostenlos: Word- oder Excel-Vorlage plus kostenloser XRechnung-Erzeuger; ChatGPT). Tipper nur aus dem Code geschätzt (Metriva 9–11 gegen Marktführer etwa 6–9). Keine Ausnahme in `docs/PORTFOLIO.md` | Vergleich am iPhone mit Stoppuhr an denselben Aufgaben, **oder** der Inhaber erlaubt einen „Marktversuch, Vorsprung ungeprüft“ (dann in PORTFOLIO eintragen) | iPhone oder Inhaber |
| + | Zeile „Einreichbar“ der Stufentabelle: Anspruch formuliert; N2, F1, G4 erfüllt | **offen** | Der Anspruchssatz in `SOLL.md` gehört zum alten Zweck. Erlebnis-Kennzahlen nicht gemessen | Anspruch neu schreiben (Chat); Kennzahlen messen (Prüfer) | Chat + Prüfer |
| + | Probelauf „Abschalten“ vor der ersten Einreichung (Nr. 16) | **offen** | nicht durchgespielt | Rezept `repair` für Metriva am Vermittler abschalten, Verhalten der App prüfen, wieder freigeben | Chat (Plan), Inhaber (Proxy-Veröffentlichung) |
| + | Ja des Inhabers | **offen** | – | erst, wenn alle Zeilen oben „bestanden“ zeigen | Inhaber |

---

## 2. Punktzahl (Schätzung des Bau-Chats, nicht gegengeprüft)

Rechenweg wie in der Messlatte: erfüllt 2, teilweise 1, offen 0. Ein „erfüllt“, das nur im Code steht, zählt als **teilweise**, solange ein Foto oder ein Test möglich wäre. „Nicht geprüft“ zählt wie offen. A7–A10 und A13 betreffen nur „Aus Foto“; die Rechnung selbst rechnet das iPhone.

### Teil A (40 Punkte)

| Punkt | Stand | Pkt | Beleg / Grund |
| --- | --- | --- | --- |
| A1 ⛔ Ergebnis vor der Bezahlseite | teilweise | 1 | Code: 3 Dokumente und 3 „Aus Foto“ gratis (`NewDocument.mayCreate`, `freeScans: 3`). Ein Rundgang von der frischen Installation bis zum ersten echten Ergebnis ohne Kauf fehlt. „Aus Foto“ gibt ohne Guthaben kein echtes Ergebnis |
| A2 Preis früh genannt | offen | 0 | Fragebogen und „Ihr Betrieb“ nennen weder Preis noch „3 gratis“ (`BusinessPlanView`, Texte `q.*`, `plan.*`) |
| A3 ⛔ Bezahlseite vollständig | teilweise | 1 | Foto `Handfest-10-bezahlseite.jpg`: Preis, Zeitraum, Testzeit, erste Abbuchung am „23. Dezember 2026“, Schließen und Wiederherstellen sind da. Aber es sind **Beispielpreise** (29,99 € / 4,99 €) statt des Vorschlags 134,99 € / 12,99 €. Die Produkte stehen noch nicht in App Store Connect |
| A4 ⛔ Angezeigter Preis = abgebuchter Preis | teilweise | 1 | Kein Wochenabo (nur `yearly`/`monthly` in `Recipe.swift`), kein zweites Angebot nach „Nein“. Ein Testkauf in der Sandbox fehlt (Nr. 10: Kauf, Abbruch, Wiederherstellen nur durch Bedienen belegbar) |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | 2 | nur zwei Abos; Wartezeit nur im Beispiel-Modus |
| A6 Kündigen im Profil erklärt | teilweise | 1 | Kern `CoreSettingsView` („Abo kündigen“ mit Erklärung); kein Foto am aktuellen Stand |
| A7 Spanne und Sicherheitsstufe | teilweise | 1 | Vorschlag zeigt „KI-Schätzung 35–70 €“, aber in der Zeile steht eine einzelne Mitte (53,00 €) und keine Sicherheitsstufe (`PhotoItems.lineItems`, Foto `Handfest-9-aus-foto.jpg`) |
| A8 Begründung je Aussage | teilweise | 1 | Prüfliste nennt den Grund („Beim Kunden erfragen“); KI-Vorschläge ohne „weil …“ |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | 1 | Ergebnis-Zwischenspeicher im Kern (`ResultCache`); Stabilität für den neuen Zweck nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | 1 | Text „Auf dem Foto war keine Arbeit zu erkennen“ (`photo.none`); nicht mit Fallen-Fotos geprüft |
| A11 Ergänzen, korrigieren | teilweise | 1 | Jede Vorschlagszeile lässt sich ändern und einzeln bestätigen (`LineItemEditor`, `item.accept`); „neu auswerten mit Korrektur“ gibt es nicht; kein Foto |
| A12 ⛔ Nie mehr behaupten als das Foto | teilweise | 1 | Gut: Vorschläge zählen erst nach Bestätigung, überall (Summe, PDF, XML, Prüfliste; Nr. 37, mit Tests). Offen: Freigabetest fehlt; der Sicherheitshinweis (Strom, Gas, Statik, Asbest) wird im Ergebnis „Aus Foto“ **nicht angezeigt**, obwohl `SOLL.md` Abschnitt 0 ihn verlangt (`hazard` in `Models.swift`, aber nicht in `PhotoSuggestionView`) |
| A13 Quelle und Stand | teilweise | 1 | „KI-Schätzung“ ist von eigenen Preisen getrennt; keine Preisquelle und kein Stand |
| A14 Konkreter nächster Schritt | erfüllt | 2 | Foto `Handfest-5-senden.jpg`: „Fehlt: Käuferreferenz … eintragen“, ein Hauptknopf |
| A15 Verlauf, Erinnerung | teilweise | 1 | „Auftrag im Verlauf“ (`JobTimelineView`), Mitteilung bei Fälligkeit (`InvoiceReminders`, standardmäßig aus); nur Code, kein Foto |
| A16 Mehr als ChatGPT | teilweise | 1 | Fertiges PDF + XRechnung, mit Mustang gültig (`ergebnisse/xrechnung/PRUEFUNG.md`). Nach Nr. 24 gilt der Punkt erst nach dem Direktvergleich, und der fehlt |
| A17 Datenschutz-Satz, Export frei | teilweise | 1 | Satz vor dem ersten Foto ist da (Zustimmungs-Bildschirm). Export frei (PDF, XML, CSV werden nicht gesperrt). Nr. 4: Ohne Datenblatt-Prüfung am gebauten Stand höchstens teilweise |
| A21 ⛔ Zustimmung mit Namen des Dienstes | erfüllt | 2 | Foto `Handfest-9-zustimmung.jpg` („KI-Dienst OpenAI“, „Nicht jetzt“), Kern `AIConsent`, `AnalysisError.consentMissing`; `privacy.html` nennt Cloudflare und OpenAI |
| A18 Fragebogen kurz und nützlich | teilweise | 1 | 3 Fragen + 2 Infoseiten; Gewerk geht an die KI, Kleinunternehmer setzt § 19. Die Antwort „Kunden“ wird nur angezeigt und steuert nichts (`BusinessPlanView` Zeilen 28/71) |
| A19 ⛔ Technik sauber | teilweise | 1 | Bau und Tests grün; 8 Sprachen (`check_strings.py` OK); dunkel sauber (`Handfest-11-rechnungen-dunkel.jpg`). Kein Rundgang, größte Schrift nur auf der Bezahlseite fotografiert (lesbar, Preis erst nach Scrollen), VoiceOver **nicht geprüft**; kleine Befunde siehe Bedingung 6. Anrede uneinheitlich: Zustimmung im Kern duzt („dein Foto“), die App siezt |
| A20 ⛔ Eigenständig, Schutz | teilweise | 1 | Eigener Zweck (Rechnungen statt Foto-Urteil), eigene Farbe Limette, Name Metriva. Kein Vergleich mit Schwester-Apps nebeneinander am aktuellen Stand (Messung 70 % Bild-Ähnlichkeit stammt vom alten Stand); Altersfreigabe nicht festgelegt |
| **Summe Teil A** | | **23 von 42** | **= 21,9 von 40** |

### Teil B (20 Punkte, Gruppe B5)

Der neue Zweck passt schlecht zu B5 (Besitz und Werte). Der Messlatte-Strang sollte Ersatzpunkte für Rechnungs-Apps schreiben.

| Punkt | Stand | Pkt | Grund |
| --- | --- | --- | --- |
| B5.1 Spanne, Sicherheit, Quelle | teilweise | 1 | Spanne ja, Sicherheitsstufe und Quelle nein |
| B5.2 Eigenes Wissen eingeben, neu auswerten | teilweise | 1 | Zeilen änderbar, kein Neu-Auswerten |
| B5.3 Inventar | zählt nicht | – | passt sachlich nicht |
| B5.4 Export immer frei | teilweise | 1 | im Code frei (PDF, XML, CSV); kein Beleg am Gerät nach Ablauf des Gratis-Kontingents |
| **Summe Teil B** | | **3 von 6** | **= 10,0 von 20** |

### Eigenes Soll (40 Punkte) – **Ersatzwertung**

Abschnitt 0 hat keine Pflicht-Tabelle. Bewertet sind deshalb ersatzweise K1–K9 und die festen Anforderungen aus Abschnitt 0. Das ist **nicht die amtliche Zählung**.

| Punkt | Stand | Pkt | Beleg |
| --- | --- | --- | --- |
| K1 Rechnungsliste, Summe offen | teilweise | 1 | Foto `Handfest-3-rechnungen.jpg`; Gruppen statt Filter Alle/Offen/Überfällig/Bezahlt, bezahlte nur die letzten 5 |
| K2 Formular komplett | erfüllt | 2 | Foto `Handfest-4-rechnung-schreiben.jpg`, `DocumentEditorView`, Tests |
| K3 Angebot → Rechnung, Nummern fortlaufend | erfüllt | 2 | Foto `Handfest-6-angebote.jpg`, `BillingStoreTests` (Nummern, Umwandeln, nie doppelt) |
| K4 Bezahlt, Teilzahlung, Erinnerung | erfüllt | 2 | Foto `Handfest-3-rechnungen.jpg` („Erinnern“, „300,00 € erhalten“), Tests |
| K5 PDF-Vorschau, Senden | erfüllt | 2 | Foto `Handfest-5-senden.jpg`, `MailComposer.swift` |
| K6 XRechnung + Prüfliste | erfüllt | 2 | gemessen: 4 Dateien mit Mustang 2.27.0 gültig; der offizielle KoSIT-Prüfer ist nicht gelaufen (Mustang nutzt dieselben Regeln) |
| K7 Aus Foto | teilweise | 1 | nur Beispiel-Modus belegt; Sicherheitshinweis fehlt; kein Freigabetest |
| K8 Kunden, Artikel, Firmendaten | erfüllt | 2 | Fotos `Handfest-7-kunden.jpg`, `Handfest-8-mehr.jpg` |
| K9 Abschlag und Schlussrechnung | erfüllt | 2 | Foto `Handfest-6-angebote.jpg`, Tests; Abschlag 10–50 % (Build 11) |
| Kein KI-Look | teilweise | 1 | Entwürfe v2 blind mit Astra und Claude abgestimmt (`entwuerfe/abstimmung.md`); der **gebaute** Stand ist nicht blind geprüft |
| Marke international, frei | teilweise | 1 | Name abgestimmt (`marke/`); Markenprüfung offen (`koordination/HUERDEN.md`) |
| 8 Sprachen + Umschalter | erfüllt | 2 | `check_strings.py` OK, Store-Fotos in 7 weiteren Sprachen |
| **Summe Soll (Ersatz)** | | **20 von 24** | **= 33,3 von 40** |

### Gesamt

**21,9 + 10,0 + 33,3 = 65,2 → etwa 65 Punkte (Schätzung, vorläufig, Fassung 3.2, Stand `369c75b6`).**
Selbst wenn sich am iPhone alle „nur im Code“-Punkte bestätigen, gibt das keine Freigabe: Freigabetest, Datenblatt-Prüfung und Vergleich bleiben Bedingungen, und ohne sie ist die Punktzahl ohnehin bei der jeweiligen Stufen-Untergrenze gedeckelt.

---

## 3. Nächste Schritte für den Bau-Chat (ohne Inhaber, nach Wichtigkeit)

1. **Soll für den neuen Zweck fertig machen** (`SOLL.md` Abschnitt 0): Pflicht, Vorsprung und Vermeiden als Tabellen mit Prüfkriterium und Belegstufe; Anspruch in einem Satz; stärkste Alternative benennen; Bedarfsblatt neu. Dazu den **Freigabetest** für „Aus Foto“: lösbare und nicht entscheidbare Fälle, Sperrfehler, Mindestzahl, Herkunft der richtigen Antworten. Danach Messlatte-Strang und Prüfer gegenzeichnen lassen.
2. **(Erledigt 17.12., Build 15, `SperrfehlerTests`; offen nur PDF-Text beim Kleinunternehmer und Mail-Anhang, beide nutzen dieselben `totals`.)** **Sperrfehler der Rechnung kostenlos mit Tests absichern:** Ein unbestätigter Vorschlag darf nie in CSV, Erinnerungs-Mail, Storno und Mail-Anhang landen (PDF, XML und Summe sind schon getestet). Kleinunternehmer nie mit Umsatzsteuer, weder im PDF noch im XML. Nummer nie doppelt nach Storno oder Löschen. Gemischte Steuersätze mit Rabatt und Teilzahlung.
3. **Datenblatt-Test für Handfest** nach dem Muster der anderen Apps (`DataSheetTests`): kein Aufruf vor der Zustimmung, keiner nach Ablehnung, nur die Felder aus `APP.md` im Kontext. Kern nicht ändern.
4. **(Erledigt: Hinweis seit Build 12, MwSt.-Anzeige beim Kleinunternehmer seit Build 15.)** **Sicherheitshinweis in „Aus Foto“ anzeigen** (Strom, Gas, Statik, Asbest aus `RepairAnalysis.hazard`), wie `SOLL.md` Abschnitt 0 verlangt. In der Vorschlagsliste beim Kleinunternehmer kein „19 % MwSt.“ zeigen (`PhotoSuggestionView`: `isSmallBusiness: false` ist fest eingetragen).
5. **`STORE.md` berichtigen:** Der Hinweis an die Apple-Prüfung stimmt nicht. Beispiel-Ergebnisse gibt es nur ohne Proxy-Adresse (`AnalysisClient.analyzeDetailed`); ist der Proxy gesetzt und das Guthaben leer, schlägt „Aus Foto“ beim Prüfer fehl. Außerdem „30 % Abschlag“ in allen 8 Sprachen an „10–50 %“ anpassen.
6. **(Erledigt 17.12.: Hauptknopf Build 16, Umbruch Build 17; Bezahlseite gehört zum Kern, dort scrollbar – kein App-Fehler.)** **Kleine Befunde von den Fotos beheben:** Hauptknopf auf „Senden“ nicht unter der Menüleiste, Umbruch „(19 % / 7 %)“ auf „Ihr Betrieb“, halb verdecktes drittes Element auf der Bezahlseite prüfen.
7. **A2:** Am Ende des Fragebogens („Ihr Betrieb“) „3 Dokumente gratis, danach Metriva Plus“ mit dem Preis aus dem App Store nennen.
8. **Belegfotos nach der Messlatte** am neuen Stand unter `docs/qualitaet/Handfest/`: Zustimmung, Kamera mit Datenschutz-Satz, ganzes Ergebnis „Aus Foto“, Vorschlag korrigieren, Profil mit „Abo kündigen“ (`-shotScrollTo subscription`), Bezahlseite, dunkel und größte Schrift für Start, Rechnung und Senden.
9. **Automatischen Technik-Rundgang** (Stufe 1) für Handfest anstoßen, falls der Workflow die App kennt; Befunde eintragen.
10. **Fotosatz „Entwicklung“** für „Aus Foto“ vorbereiten (mindestens 20 Fotos echter Handwerksarbeiten plus Fallen: unscharf, falsches Motiv, Strom offen, Gas). Beim Test-Strang den verdeckten Freigabesatz anfragen. Bezahlter Lauf erst nach Guthaben und Budget-Prüfung (Nr. 19, Deckel 50 € im Monat).
11. **Messanleitung für den Vergleich** schreiben (Nr. 36c, kostenloser Teil): „Rechnung an bekannten Kunden senden“ und „Angebot → Rechnung“, Tipper und Zeit in Metriva gegen einen neuen ChatGPT-Chat und gegen eine kostenlose Vorlage. So kann der Inhaber am iPhone in 10 Minuten messen.
12. **Meldungen an andere Stränge:** an den Kern, dass der Zustimmungs-Bildschirm duzt und die App siezt (Anrede je App einstellbar); an den Messlatte-Strang, dass Teil B für eine Rechnungs-App Ersatzpunkte braucht. Probelauf „Abschalten“ (Nr. 16) als Ablauf aufschreiben.

## 4. Was nur der Inhaber kann

- **App Store Connect:** App „Metriva“ anlegen (Bundle `com.nielspiter.handfest`), Abo-Gruppe mit `handfest.premium.monthly` und `.yearly`, Preise festlegen (Vorschlag 12,99 € / 134,99 €; die Bildschirmfotos zeigen noch Beispielpreise), 7 Tage Test nur beim Jahresabo, Datenschutz-Angaben (Vorschlag in `APP.md`), Altersfreigabe.
- **Datenschutz- und Hilfeseite:** Name, Anschrift und E-Mail in `docs/handfest/privacy.html` (Platzhalter in Zeile 5) und auf der Hilfeseite eintragen.
- **Markenprüfung „Metriva“:** DPMA, EUIPO, USPTO, App-Store-Suche (`koordination/HUERDEN.md` Zeile 18).
- **OpenAI-Guthaben** aufladen: für die Gegenprüfung durch Astra und damit „Aus Foto“ echte Ergebnisse liefert. Dazu entscheiden, mit welchem Modell veröffentlicht wird (Nr. 25, Nr. 36d).
- **iPhone-Test der Testversion 1.0.0 (11)**, besser gleich Build 12 vom Freigabe-Stand: frische Installation und Fragebogen; 3 Dokumente gratis, dann Bezahlseite; Testkauf, Abbrechen, Wiederherstellen, Kündigen; „Aus Foto“ mit Zustimmen und mit „Nicht jetzt“; Rechnung per Mail senden; PDF und XML öffnen; größte Schrift, VoiceOver, dunkel, Sprache wechseln.
- **Entscheidungen:** Werbung mit „E-Rechnung“ (`HUERDEN.md` Zeile 19); Vergleich am iPhone **oder** Ausnahme „Marktversuch, Vorsprung ungeprüft“ nach Nr. 12; am Ende das Ja zum Einreichen.


## Nachtrag 17.12.2026 11:20 Wien
- Pflicht, Anspruch, stärkste Alternative und Freigabetest stehen jetzt in `SOLL.md` Abschnitt 0 (P1–P8).
- Datenblatt-Prüfung im Code: `DataSheetTests` (2 Tests) grün in Lauf 50023988209 (49 Tests gesamt).
- Sicherheitshinweis bei „Aus Foto“ eingebaut (Build 12); STORE.md korrigiert (Abschlag 10–50 %, Prüfer-Hinweis).
- Weiter offen: iPhone-Freigabetest (10 Abläufe), Testkauf, Technik-Rundgang am Gerät, Vergleich mit Invoice Simple/sevdesk, KI-Fallen-Test (OpenAI-Guthaben).
