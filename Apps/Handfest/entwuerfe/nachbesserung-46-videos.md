# Nachbesserung nach 46 Videos · Metriva (intern Handfest)

Stand 16.12.2026 · Auftrag: koordination/SOLL.md Nachtrag 14.12. ca. 23:40 Nr. 2 (Nachbesserung) und docs/LEITBILD_VERFAHREN.md „Dauerregel“.
Grundlage: `docs/leitbild/videos/Handfest/BILDSCHIRME.md` und `ZUSAMMENFASSUNG.md` (46 Videos, Zweig cznay1). „V4“ = `video-04-*.md` usw.
Abgleich mit dem Code auf `claude/handfest-erechnung` (`Sources/Views/Billing/*`, `Sources/Billing/*`), jede Aussage per grep/Lesen geprüft.
Grenzen: Daten nur auf dem iPhone (kein eigener Server), ehrliche Bezahlseite, keine Rechtszusagen („GoBD“, „erfüllt die E-Rechnungspflicht“).
Nr. 1 = Invoice Simple, Nr. 2 = Invoice2go, Nr. 3 = sevDesk.

---

## 1. Funktionen und Abläufe der Marktführer gegen Metriva

| # | Funktion / Ablauf der Marktführer | Belege | Metriva | Stand im Code / Grund |
|---|---|---|---|---|
| 1 | Menüleiste unten mit zentralem Plus (Rechnungen, Angebote, Kunden, Mehr) | V4, V6, V13, V22, V14, V37 | vorhanden | `RootView.swift`: `TabShell` mit 4 Reitern + Plus „Neu“ |
| 2 | Start = Rechnungsliste mit Summe oben (Nr. 1 mobil) bzw. KPI-Übersicht offen/überfällig (Nr. 2) | V6, V19, V13, V22, V23 | vorhanden | `InvoiceListView.summary`: „Noch offen“ + Mengenleiste im Ziel/überfällig |
| 3 | Großes Finanz-Dashboard (GuV, Konto, Steuerlast, Diagramme) | V44, V45, V47, V50, V14, V37 | bewusst weggelassen | Buchhaltung ist nicht der Zweck; braucht Bankdaten (Server). Kein KI-Look: keine Kreis-Diagramme |
| 4 | Rechnungsliste mit Filter Alle/Offen/Bezahlt | V1, V13, V16, V45 | teilweise | Gruppen Überfällig/Offen/Zuletzt bezahlt; bezahlte nur die letzten 5 (`recentPaidLimit = 5`), ältere nur über die Suche |
| 5 | Suche nach Kunde/Nummer | V1, V18 | vorhanden | `.searchable` in Rechnungen, Angeboten, Kunden |
| 6 | Zeilen-Schnellaktion „Mark Paid“ (Drei-Punkte-Menü / Wischen) | V1 05:28, V2 07:04, V45 | fehlt | Kein `swipeActions`/`contextMenu` in `InvoiceListView` (grep: 0 Treffer) |
| 7 | Neue Rechnung: Nummer und Datum automatisch | V1, V4, V22 | vorhanden | `BillingStore.draft`, Nummernkreis `RE-/AN-JAHR-NNN` |
| 8 | Kunde im Formular wählen oder neu anlegen, ohne den Ablauf zu verlassen | V4, V22, V47 09:21, V50 08:38 | vorhanden | `CustomerPicker` (neu + bestehend + Suche). Schwäche: Formular „Neuer Kunde“ steht vor der Liste der bekannten Kunden |
| 9 | Artikel aus Katalog einfügen, neue Position als Artikel merken | V1 06:52, V4 00:49, V22 00:43 | vorhanden | „oder aus Artikeln“ (`ArticlePicker`), Schalter „Als Artikel merken“ (`LineItemEditor`) |
| 10 | Mehrere Artikel auf einmal wählen („Choose multiple“, Nr. 2) | V22 00:09 | fehlt | `ArticlePicker` schließt nach einem Artikel |
| 11 | Positionen mit Menge, Einheit, Preis, Steuersatz; Live-Summen | V1, V45, V15 | vorhanden | `LineItem` in Cent/Tausendsteln; 19/7/0 %, § 13b, § 19 |
| 12 | Brutto/Netto-Umschalter je Zeile | V45, V47 | fehlt | Preise nur netto; für Privatkunden später prüfen |
| 13 | Rabatt (Prozent oder Betrag) | V1, V5 | teilweise | nur ganze Prozent 0–50 (`DocumentDetailsSheet`, Stepper) |
| 14 | Zahlungsziel, Leistungsdatum | V15, V16, V45 | vorhanden | Kundenkarte „Zahlbar in“, „Angaben“ (`DocumentDetailsSheet`) |
| 15 | Notiz, Fotos, Unterschrift auf dem Beleg | V4, V9, V22 | vorhanden | `moreBlock` → Notiz, `AttachmentsSection` (Fotos + Unterschrift im PDF) |
| 16 | Zweistufiges Formular (Beträge zuerst, Zahlungswege/Fotos danach) | V22, V30 (Empfehlung 8) | vorhanden | seltene Angaben eine Ebene tiefer (`moreBlock`) |
| 17 | Layout-Vorlagen und Akzentfarben fürs PDF | V1 04:31, V23 00:27, V44 02:29 | bewusst weggelassen | eine sachliche Vorlage mit Logo (`LogoSection`); vielleicht später |
| 18 | Fremdwährung | V1, V9 | bewusst weggelassen | nur EUR (Markt DE/AT); vermeidet den Währungsfehler von Nr. 1 (V9 07:12) |
| 19 | PDF-Vorschau | V1 05:24, V16, V22 | vorhanden | „Vorschau“ oben rechts (`PDFPreviewSheet`), Mini-Blatt in `SendView` |
| 20 | Senden per E-Mail mit Kundenadresse vorausgefüllt, Status springt auf „gesendet“ | V4, V9, V22, V30, V16 | teilweise | nur Teilen-Menü (`ShareLink`): Empfänger von Hand, Status nur über Textknopf „Schon verschickt? Als gesendet markieren“ (`markSent` nur dort, grep) |
| 21 | Senden über eigenen Server, Link „Get Link“, Online-Rechnung | V1, V16 | bewusst weggelassen | eigener Server nötig; Daten nur auf dem iPhone |
| 22 | Postversand (Nr. 3, 1,12 €) | V45, V47 | bewusst weggelassen | Fremddienst mit Server; Drucken geht über das Teilen-Menü |
| 23 | E-Rechnung XRechnung (reine XML) | V15 02:13, V16 01:00, V43 | vorhanden | `XRechnung.swift` (CII, EN 16931), mit Mustang geprüft (`ergebnisse/xrechnung/`) |
| 24 | E-Rechnung ZUGFeRD (PDF mit eingebetteter XML) | V15, V16, V45 | fehlt | nur PDF + getrennte XML |
| 25 | Prüfung der Pflichtangaben vor dem Senden | V15, V16 (Nr. 3 prüft beim „Überprüfen und senden“) | vorhanden (besser sichtbar) | `Checklist` + Prüfkarte „n von m“, Hauptknopf führt zur Lücke |
| 26 | E-Rechnung je Empfänger an/aus (Nr. 3: Schalter „E-Rechnung“ im Beleg) | V15, V16 | teilweise | ein globaler Schalter `@AppStorage("handfest.sendXRechnung")`, Standard **an**: bei Privatkunden ohne Käuferreferenz ist der Hauptknopf gesperrt („Käuferreferenz eintragen“) |
| 27 | Verlauf je Beleg: erstellt, gesendet, Zahlungen | V9 01:06, V11, V31 | teilweise | Versanddatum (`sentAt`), Zahlungsliste (`PaymentsView`), Auftrags-Zeitleiste je Angebot (`JobTimelineView`); kein Verlauf je Einzelrechnung |
| 28 | Lesebestätigung „Invoice read“ (Push) | V10, V11, V20, V32 | bewusst weggelassen | braucht Zählpixel/Server beim Anbieter; widerspricht „Daten nur auf dem iPhone“ |
| 29 | Angebotsliste mit Zustand | V4 01:42, V27, V45 | vorhanden | `OfferListView`: Karte „dran“ + Liste mit Punkt + Wort |
| 30 | Summe offener Angebote | V6, V27 | fehlt | Gruppentitel zeigt nur die Anzahl |
| 31 | Angebot → Rechnung mit einem Tipp | V1 06:27, V6 00:22, V13 03:52, V27 01:23 | vorhanden | `convertToInvoice`, ohne Doppel-Abrechnung; nicht hinter der Bezahlseite (Nr. 1 sperrt das, V17, V18) |
| 32 | Teil-/Abschlags-/Schlussrechnung | V47 15:48, V50 07:31 | teilweise | Abschlag fest 30 % (`basisPoints: 3000`), Schlussrechnung zieht Abschläge ab |
| 33 | Anzahlung frei wählbar 10–50 % (Deposit) | V21 00:20, V22 01:03 | teilweise | nur 30 % fest |
| 34 | Auftragsbestätigung, Lieferschein | V44, V50 | bewusst weggelassen | Handwerker-Kern sind Angebot und Rechnung |
| 35 | Angebot angenommen/abgelehnt | V45, V47 | vorhanden | `OfferDecision`, Menü im Angebot |
| 36 | Zahlung erfassen / „Mark as paid“ in der Belegansicht | V1 05:28, V19 00:13, V30 01:31 | teilweise | vorhanden, aber unten unter „Zahlungen“ eine Ebene tiefer (`PaymentsView`) |
| 37 | Teilzahlung von Hand | V36 06:25, V49 04:03 | vorhanden | „Zahlung erfassen“ mit Betrag, Datum, Notiz (`PaymentSheet`) |
| 38 | Online-Zahlung (Stripe/PayPal, pay.invoicesimple.com) | V21, V22, V33 | bewusst weggelassen | Server und Gebühren; Überweisung per IBAN steht auf der Rechnung |
| 39 | Zahlcode (QR/GiroCode) auf der Rechnung (Nr. 3, Briefpapier-Option) | V44 02:29, V47 12:35 | fehlt | grep `qr|girocode`: 0 Treffer in `DocumentPDF.swift` |
| 40 | Automatische Zahlungserinnerungen an den Kunden (Mail vom Anbieter) | V24 00:20, V26 00:17 | bewusst weggelassen | Mail vom Server; stattdessen Erinnerungstext zum Teilen („Erinnern“ in Überfällig) |
| 41 | Hinweis an den Betrieb bei Fälligkeit (Push/Mail) | V2 05:06, V49 05:43, V50 11:20 | fehlt | keine Mitteilungen in Handfest (grep `UNUserNotification`: 0); Kern-Baustein `DueReminders` liegt ungenutzt bereit |
| 42 | Mahnstufen-Verwaltung (Nr. 3) | V44 08:40, V47 28:29 | bewusst weggelassen | eine freundliche Erinnerung reicht für 1–10 Leute; Mahnrecht = Rechtsfrage |
| 43 | Storno, Rechnungskorrektur, Gutschrift | B2 Filter „Storno“ (V45, V47); Lücke im Katalog | fehlt | kein Dokumenttyp 381/384 (grep `storno|gutschrift|381`: 0) |
| 44 | Nummernkreis sicher, keine Doppelvergabe (Beschwerde über Nr. 1) | V20 06:34 | teilweise | `Numbering.next` nimmt das Maximum; gesendete Rechnungen sind löschbar („…“ → Löschen ohne Prüfung von `sentAt`), danach wird die höchste Nummer neu vergeben |
| 45 | Nummernkreis-Start/Präfix einstellen | V31 07:05, B10 | teilweise | Nummer je Dokument änderbar (`DocumentDetailsSheet`), kein Startwert in „Mehr“ |
| 46 | Kundenliste mit offenem Betrag und Anzahl Belege | V1 01:03, V31 04:54 | vorhanden | `CustomerRow` |
| 47 | Kunden aus dem iPhone-Adressbuch übernehmen | V1, V4, V9, V17, V18, V22, V27, V31, V33 | fehlt | grep `CNContact|ContactsUI`: 0 Treffer |
| 48 | Zahlungsziel je Kunde | V31, V22 | fehlt | nur ein Firmen-Standard (`paymentDays`) |
| 49 | Kundenarten (Lieferant, Partner), Tags, CSV-Import | V44, V45, V47 | bewusst weggelassen | Buchhaltungs-Tiefe, nicht Zielgruppe |
| 50 | Artikelliste | V1 06:52, V45 05:35 | vorhanden | Mehr → Artikel (`ArticlesView`) |
| 51 | Lagerbestand | V45, V50 | bewusst weggelassen | Warenwirtschaft, nicht Zielgruppe |
| 52 | Berichte: bezahlt je Monat, je Kunde, je Artikel | V1 07:47, V13 03:19, V18 | teilweise | `OverviewView`: offen, überfällig, Jahr bezahlt, Annahmequote; keine Monatstabelle |
| 53 | Export als Tabelle (CSV) | B10 „Export as Spreadsheet“, V44, V45 | fehlt | grep `csv`: 0 Treffer |
| 54 | EÜR, UStVA, ELSTER, DATEV | V44 11:21, V45, V47, V49 | bewusst weggelassen | Rechtszusage + Server; Steuerberater-Hinweis in `SendView` |
| 55 | Firmendaten, Steuernr., USt-IdNr., Bank, Logo, § 19, Zahlungsziel | V1, V23, V44, V45 | vorhanden | `MoreView` Briefkopf, `CompanyForm`, `BankForm`, `LogoSection` |
| 56 | Standard-Kopf/Fußtext | V44, B10 | teilweise | nur automatischer § 19-Satz (`draft`), sonst Notiz je Beleg |
| 57 | Sprache | B10 | vorhanden | 8 Sprachen (`LanguageView`) |
| 58 | Konto löschen / alle Daten löschen | B10 | vorhanden | `CoreSettingsView` → `store.deleteAll()` |
| 59 | Geräteübergreifend (Web, Tablet, Cloud-Sync) | V47 33:21, SOLL 0 | fehlt (geplant) | 2. Schritt laut SOLL: iCloud des Nutzers, keine eigenen Server |
| 60 | Beleg-Scanner für Ausgaben (OCR) | V8, V37, V41, V49 | bewusst weggelassen | Ausgaben-Buchhaltung ist nicht der Zweck; eigener Foto-Nutzen ist „Aus Foto“ (Positionen vorschlagen) |
| 61 | Bank/Kassenbuch, Überweisen | V45 04:00, V46 | bewusst weggelassen | Bank-Anbindung braucht Server (finAPI) |
| 62 | Bezahlseite: Nr. 1 sperrt ab Dokument 2 sogar PDF-Export und Umwandeln | V17 02:58, V18 05:59, V20 08:24 | bewusst anders (besser) | 3 Dokumente gratis, danach Abo; bestehende Belege bleiben teil- und umwandelbar (`NewDocument.mayCreate` sperrt nur das Anlegen) |
| 63 | Testzeit (Nr. 2: 30 Tage, Nr. 3: 14 Tage) | V13, V32, V15, V47 | vorhanden | 7 Tage Test im Abo (`APP.md`) |

---

## 2. Tipps für die drei Kernaufgaben

**Geschätzt aus dem Code, nicht auf einem Gerät gezählt.** Gezählt wird jeder Fingertipp; Tippen von Text extra genannt. Annahmen: bekannter Kunde,
ein gespeicherter Artikel, Versand per Mail.

| Aufgabe | Marktführer | Metriva heute | Metriva nach Top 3 |
|---|---|---|---|
| Rechnung an bekannten Kunden schreiben und senden | Nr. 1 ca. 9 (V4, V6, V9, V19; Katalog 9–14 mit Notiz/Unterschrift), Nr. 2 6–9 (V22, V30), Nr. 3 11 Klicks Web (V15, V16). Mailadresse vorausgefüllt, Status automatisch | **11** (B2B mit vollständigen Angaben) bzw. **12** (Privatkunde, Schalter XRechnung noch an) **+ Mailadresse tippen + meist 1× Wischen** in der Kundenwahl | **9**, keine Texteingabe |
| Angebot in Rechnung umwandeln (bis gesendet) | Nr. 1 5 (V6, V9, V19, V27), Nr. 2 „ein Tipp“ nach Öffnen (V13, V27), Nr. 3 Menü + Fenster (V44 06:17) | **7** (+1, wenn das Angebot nicht die Karte „dran“ ist) + Mailadresse tippen; nur Umwandeln: **2** | **5** |
| Zahlung erfassen (ganz bezahlt) | Nr. 1 2 (V1 05:28, V19 00:13), Nr. 2 2 (V30 01:31), Nr. 3 über Bankabgleich | **3 + Scrollen** (Teilzahlung: 4 + Betrag) | **2** |

Wege in Metriva heute (aus dem Code):

1. **Rechnung:** Plus „Neu“ (1) → Karte „Rechnung“ (2) → Kundenkarte (3) → bekannter Kunde, steht unter dem Formular „Neuer Kunde“, also wischen oder suchen (4) →
   „oder aus Artikeln“ (5) → Artikel (6) → „Weiter zum Senden“ (7) → [Privatkunde: Schalter „XRechnung beilegen“ aus (8), sonst ist der Hauptknopf „Fehlende Angabe ergänzen“/„Käuferreferenz eintragen“]
   → „PDF teilen“ (9) → Mail (10) → Empfänger tippen → Senden (11) → zurück in der App „Schon verschickt? Als gesendet markieren“ (12).
   Wird Schritt 12 vergessen, bleibt die Rechnung „Entwurf“ und fehlt in „Noch offen“ (`openSummary` zählt nur gesendete).
   Weg über Kunden-Reiter: Kunden (1) → Kunde (2) → „Neue Rechnung“ (3) → dann wie oben ab Artikel: 10 bzw. 11.
2. **Angebot → Rechnung:** Reiter „Angebote“ (1) → „In Rechnung umwandeln“ auf der Karte „dran“ (2) → „Weiter zum Senden“ (3) → teilen (4) → Mail (5) → Empfänger tippen → Senden (6) → „Als gesendet markieren“ (7).
3. **Zahlung:** Rechnung in der Startliste antippen (1) → nach unten scrollen → Zeile „Zahlungen“ (2) → „Als bezahlt markieren“ (3). Teilzahlung: … „Zahlung erfassen“ (3) → Betrag → „Sichern“ (4).

---

## 3. Verbesserungen nach Nutzen (höchstens 10)

| Rang | Verbesserung | Nutzen für den Handwerker | Aufwand | Dateien | Nur auf dem iPhone? |
|---|---|---|---|---|---|
| **1 · JETZT** | **Direkt per Mail senden:** Mail-Fenster mit Kundenadresse, Betreff „Rechnung RE-…“, kurzem Text, PDF (+ XML) als Anhang; nach „Gesendet“ automatisch als gesendet markieren (Teilen-Menü bleibt als zweiter Weg, auch wenn keine Mail-App eingerichtet ist). Dazu in der Kundenwahl bekannte Kunden über das Formular „Neuer Kunde“ setzen | Rechnung 12 → 9 Tipps, keine Adresse tippen, „Noch offen“ stimmt immer (vergessenes Markieren entfällt). Belege: Nr. 1/2 senden mit vorausgefüllter Adresse und setzen den Status selbst (V4, V9, V22, V30) | M | neu `Views/Billing/MailComposer.swift` (`MFMailComposeViewController` als `UIViewControllerRepresentable`), `SendView.swift` (Hauptknopf, Erinnerung ebenfalls per Mail), `DocumentEditorView.swift` (`CustomerPicker`: Abschnitt „Bestehende Kunden“ zuerst), Texte in 8 Sprachen, Test für „gesendet nach Mail-Ergebnis“ | ja: Mail geht aus der Mail-App des Nutzers, wie heute beim Teilen; kein Server |
| **2 · JETZT** | **„Als bezahlt markieren“ eine Ebene höher:** im Rechnungs-Formular oben (wie die Angebots-Knöpfe in `offerActions`) „Offen 1.234 € · Als bezahlt markieren“ + „Teilzahlung“; in der Startliste lange drücken → „Als bezahlt markieren“ / „Erinnern“ | Zahlung 3 + Scrollen → 2 Tipps, wie Nr. 1/2 (V1 05:28, V19 00:13, V30 01:31) | S | `DocumentEditorView.swift` (neuer Kopfblock für gesendete Rechnungen, nutzt `store.markPaid`), `InvoiceListView.swift` (`contextMenu` an `LedgerRow`; `swipeActions` geht im `ScrollView` nicht), Texte | ja |
| **3 · JETZT** | **E-Rechnung je Kunde statt globalem Schalter:** XRechnung standardmäßig nur an, wenn der Beleg eine Käuferreferenz/Leitweg-ID hat oder der Kunde eine USt-IdNr. führt; Wahl je Beleg merken. Privatkunden bekommen sofort „PDF teilen“ | Kein gesperrter Hauptknopf beim ersten Privatkunden (−1 Tipp, kein Umweg in die Prüfliste); Firmenkunden behalten die E-Rechnung automatisch. Beleg: Nr. 3 schaltet E-Rechnung je Beleg (V15 02:13, V16 01:00) | S | `SendView.swift` (`@AppStorage("handfest.sendXRechnung")` ersetzen), `Billing.swift` (`BillingDocument` neues Feld **optional** `eInvoice: Bool?`, damit alte Daten laden; `Party` hat keinen eigenen Decoder, dort nichts Nicht-Optionales anfügen), Test in `BillingTests.swift` | ja |
| 4 | **Nummernschutz:** gesendete Rechnungen nicht löschen (nur Entwürfe); „…“ → Löschen nur bei `sentAt == nil`, `BillingStore.delete` prüft das auch | Keine doppelte Rechnungsnummer – genau die Beschwerde über Nr. 1 (V20 06:34). Heute vergibt `Numbering.next` nach dem Löschen der letzten gesendeten Rechnung deren Nummer neu | S | `BillingStore.swift` (`delete`), `DocumentEditorView.swift` (Menü), `BillingStoreTests.swift` | ja |
| 5 | **Zahlcode (GiroCode/EPC-QR) auf dem PDF** mit IBAN, Betrag, Rechnungsnummer | Kunde zahlt per Banking-App-Scan, ohne IBAN abzutippen → schneller Geld. Beleg: Nr. 3 Briefpapier „QR-Code/Zahlcode drucken“ (V44 02:29, V47 12:35) | S–M | neu `Billing/GiroCode.swift` (Text nach EPC069-12, Bild über CoreImage `CIQRCodeGenerator`), `DocumentPDF.swift` (`decorate`), Test für den Code-Text | ja: wird auf dem Gerät erzeugt |
| 6 | **Kunde aus dem Adressbuch** im Kundenformular und in der Kundenwahl | Neuer Kunde in 2 Tipps statt 6 Felder tippen. Beleg: Nr. 1 und Nr. 2 (V1, V4, V9, V17, V18, V22, V27, V31, V33) | S | `CustomersView.swift` (`CustomerForm`), `DocumentEditorView.swift` (`CustomerPicker`), neu `ContactPicker.swift` (`CNContactPickerViewController`, braucht keine Freigabe), Texte | ja: liest nur den gewählten Kontakt, lokal |
| 7 | **Mitteilung bei Fälligkeit** („RE-2026-005 seit heute fällig – erinnern?“), abschaltbar in „Mehr“ | Kein Geld vergessen; Nr. 1/3 melden Fälligkeiten (V2 05:06, V49 05:43, V50 11:20). Mitteilung ohne Betrag und Kundennamen auf dem Sperrbildschirm | M | neu `Billing/InvoiceReminders.swift` (nutzt Kern `DueReminders.schedule`, kein Kern-Umbau), Aufruf nach `save`/`markSent`/`addPayment`, `MoreView.swift` (Schalter), Texte | ja: lokale Mitteilung, kein Server |
| 8 | **Storno/Rechnungskorrektur** aus einer gesendeten Rechnung (Gegenrechnung mit Minusbeträgen, Verweis auf Original, XRechnung Typ 384/381 prüfen) | Fehler in gesendeten Rechnungen sauber beheben statt löschen; passt zu Nr. 4. Beleg: Nr. 3 Filter „Storno“ (V45, V47); Ablauf in keinem Video gezeigt (Lücke) | M–L | `Billing.swift` (`DocumentKind`), `BillingStore.swift`, `XRechnung.swift`, `DocumentPDF.swift`, `DocumentEditorView.swift`, Mustang-Prüfung in `ZZXRechnungExportTests` | ja |
| 9 | **Berichte: bezahlt je Monat + CSV für den Steuerberater** | Monatsumsatz auf einen Blick, Übergabe an Steuerberater ohne Abtippen. Beleg: Nr. 1 Reports Monatstabelle (V1 07:47, V18), „Export as Spreadsheet“ (B10) | M | `MoreView.swift` (`OverviewView`), neu `Billing/CSVExport.swift`, Test | ja: Datei entsteht lokal, Nutzer teilt selbst |
| 10 | **ZUGFeRD (PDF mit eingebetteter XML)** zusätzlich zur reinen XRechnung | Eine Datei, die Mensch und Buchhaltungs-Software lesen; Nr. 3 bietet beides (V15, V16, V45) | L | `DocumentPDF.swift` (PDF/A-3 mit Anhang – mit PDFKit schwierig), `XRechnung.swift` (Profil), Mustang-Prüfung | ja |

Kleinere Lücken ohne eigenen Rang (vielleicht später): Abschlag frei wählbar 10–50 % (V21, V22), mehrere Artikel auf einmal (V22), Summe offener Angebote,
alle bezahlten Rechnungen als Liste statt nur 5, Zahlungsziel je Kunde (V31), Nummernkreis-Startwert.

---

## 4. Was bleibt – bestätigt mit 46 Videos

- **Menüleiste Rechnungen · Angebote · [+ Neu] · Kunden · Mehr** – bestätigt mit 46 Videos: alle drei Marktführer nutzen mobil eine untere Leiste mit zentralem Plus (V4, V6, V13, V22, V14, V37).
- **Start = offene Rechnungen mit Geld-Band oben, kein Diagramm-Dashboard** – bestätigt mit 46 Videos: Nr. 1 startet in der Rechnungsliste mit Summe (V6, V19), Nr. 2 zeigt nur offen/überfällig (V22); das sevDesk-Dashboard ist Buchhaltung, nicht Zielgruppe.
- **Angebot → Rechnung mit einem Tipp, Abschlag + Schlussrechnung** – bestätigt mit 46 Videos: Kernstärke aller drei (V6, V13, V27, V47, V50); Metriva ist hier gleich schnell und sperrt es nicht hinter der Bezahlseite (Nr. 1 tut es, V17, V18).
- **Prüfliste der Pflichtangaben vor dem Senden** – bestätigt mit 46 Videos: Nr. 3 prüft erst beim Senden (V15, V16); unsere sichtbare Prüfkarte mit „n von m“ ist früher und klarer.
- **Seltene Angaben eine Ebene tiefer** – bestätigt mit 46 Videos: Nr. 2 teilt das Formular in zwei Seiten (V22, V30), Empfehlung 8 der Zusammenfassung.
- **Daten nur auf dem iPhone: keine Lesebestätigung, kein Online-Bezahlen, keine Bank, kein Postversand, keine Server-Erinnerungen** – bestätigt mit 46 Videos: alle diese Funktionen brauchen beim Anbieter einen Server (V10, V21, V24, V45, V46); Metriva ersetzt sie durch Teilen/Mail aus dem eigenen Telefon und lokale Hinweise.
- **Keine EÜR/UStVA/ELSTER/DATEV, kein „GoBD“-Versprechen** – bestätigt mit 46 Videos: das ist sevDesk-Buchhaltung (V44, V45, V47) und wäre eine Rechtszusage; Hinweis auf den Steuerberater bleibt.
- **Ehrliche Bezahlseite: 3 Dokumente gratis, dann Abo ohne Obergrenze, Export nie gesperrt** – bestätigt mit 46 Videos: die meisten Beschwerden betreffen Sperren und Kürzungen bei Nr. 1 (V3 03:33, V17, V20 06:05, V20 08:24).
- **Nur EUR, eine sachliche PDF-Vorlage mit Logo** – bestätigt mit 46 Videos: Vorlagenvielfalt ist Zier (V23); Währungen bringen Fehler (V9 07:12) und betreffen DE/AT nicht.
- **„Aus Foto“ (KI-Positionen mit Preisspanne) als eigener Nutzen** – bestätigt mit 46 Videos: keiner der drei schlägt Positionen aus einem Foto der Arbeit vor; Foto-Funktionen dort sind nur Beleg-Scan für Ausgaben (V37, V41, V49).
- **Name „Metriva“, Symbol, Farbwelt (Limette/Schwarz)** – bestätigt mit 46 Videos: die Videos enthalten nichts Neues zu Name oder Logo; die Marktführer nutzen Standard-Blau (V6, V22, V15), der sichtbare Abstand bleibt.
- **E-Rechnung als XRechnung (CII), mit Mustang geprüft** – bestätigt mit 46 Videos: Nr. 3 bietet XRechnung-XML genauso (V15, V16); ZUGFeRD kommt als Ergänzung (Rang 10), nicht als Ersatz.
