# Bildschirm-Katalog aus Videos: Baukasten

Grundlage: 42 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme gegen die Einzel-Auswertungen prüfen.

**Lesehilfe zu den Belegen.** Im Ordner liegen drei Reihen mit eigener Nummerierung; gleiche Nummern kommen mehrfach vor. Darum steht vor jeder Video-Nummer ein Buchstabe:

| Kürzel | Reihe (Kopf der Datei) | Dateien | Programme |
| :--- | :--- | :--- | :--- |
| **K01** | Baukasten-Kern | video-01-_cIkGgg3z2I.md | Lexware premium Warenwirtschaft 2012 |
| **A01–A41** | Baukasten-Apotheke (34 Dateien) | video-01-FFtGoJJSkS4.md … video-41-S0u818MqeyM.md | WINAPO (CGM LAUER), Apoware Onlineshop, IXOS (PHARMATECHNIK), PT Mobiler Wareneingang, Kunden-App „Meine Apotheke“, awintaONE, aHelp, callmyApo |
| **F01–F07** | Baukasten-Friseur (7 Dateien) | video-01-3Cx79GV72r0.md … video-07-jb1id0DsNr4.md | Salonized (Web-Verwaltung und Online-Buchungsformular) |

Zeitmarken (mm:ss) stammen aus den maschinellen Auswertungen. Ohne eigene Bildschirme (nur Gespräch, Werbung oder unscharf): A01–A06, A10, A11 (nur mündlich), A32, A35, A36, A37 (größtenteils), A38, A39, F02. Was dort gesagt wird, steht nur, wo es einen Bildschirm ergänzt.

---

## Übersicht

| Nr. | Programm | Name | Zweck in 1 Satz | Erreichbar über | Belege |
| :--- | :--- | :--- | :--- | :--- | :--- |
| B1 | Lexware Warenwirtschaft | Startseite „Warenwirtschaft“ | Einstieg mit acht Beleg-Kacheln, Direktlinks und Statuszeile. | Programmstart | K01 (00:00) |
| B2 | Lexware Warenwirtschaft | Bestellung erzeugen – Seite 1 von 2 „Auswahl“ | Lieferant für eine Bestellung wählen, auf Bedarf filtern. | B1 Kachel „Bestellung“ oder Menü „Extras“ → „Bestellwesen“ → „Bestellung“ | K01 (00:12–01:15) |
| B3 | Lexware Warenwirtschaft | Bestellung erzeugen – Seite 2 von 2 „Bestellung“ | Bestellmengen je Artikel eintragen und Bestellung speichern. | B2 „Weiter >“ | K01 (01:17–01:52) |
| B4 | Lexware Warenwirtschaft | Beleg-Ausgabe (Ausgabe-Dialog, Zielgerät, Vorschau) | Gespeicherten Beleg drucken, exportieren, ansehen oder überspringen. | Nach „Speichern“ in B3 oder B7 | K01 (02:02–03:45, 06:21–06:38, 07:14) |
| B5 | Lexware Warenwirtschaft | Aufträge Einkauf | Liste der Einkaufsbelege mit Aktionen. | Menü „Verwaltung“ → „Aufträge Einkauf“ | K01 (03:52–04:39) |
| B6 | Lexware Warenwirtschaft | Bestelleingang buchen – Seite 1 von 2 „Auswahl“ | Offene Bestellung für den Wareneingang wählen. | Menü „Extras“ → „Bestellwesen“ → „Bestelleingang“ | K01 (05:05–05:21, 06:42–06:51, 07:28) |
| B7 | Lexware Warenwirtschaft | Bestelleingang buchen – Seite 2 von 2 „Bestelleingang“ | Gelieferte Menge buchen, auch Teillieferungen. | B6 „Weiter >“ | K01 (05:24–05:57, 06:54–07:11) |
| B8 | Lexware Warenwirtschaft | Artikel verwalten – Reiter „Lagerjournal“ | Lückenloser Verlauf aller Bestell- und Lagerbuchungen eines Artikels. | B1 Direktlink „Artikel verwalten“ → Artikel → Reiter „Lagerjournal“ | K01 (07:35–07:48) |
| B9 | WINAPO | Benutzer-Anmeldung | Mitarbeiter per Fingerabdruck anmelden. | Programmstart | A07 (02:58–03:00) |
| B10 | WINAPO | Warenwirtschaft – Artikel-Info | Artikeldaten und Klassifikationen nachschlagen. | Reiter „Artikel Info“ | A07 (00:16–00:17) |
| B11 | WINAPO | Kunden-Dossier mit Verlaufsgraph | Messwerte eines Kunden im Zeitverlauf zeigen. | Kundenverwaltung | A07 (00:34) |
| B12 | WINAPO | DosiCare – Dosierraster | Einnahmezeiten für Heimbewohner festlegen. | Modul DosiCare, Patient wählen | A07 (01:51) |
| B13 | WINAPO | Rezeptur-Taxation – „Methadon-Zubereitung“ | Zubereitung mengenmäßig berechnen. | Rezeptur-Taxation | A07 (02:04–02:05) |
| B14 | WINAPO | Kasse „Abverkauf“ | Artikel und Rezepte erfassen und kassieren. | Modul Kasse | A07 (02:19), A08 (04:03–04:55) |
| B15 | WINAPO | Kasse – Overlay „Drucken“ | Druck des Kassenzettels wählen und Verkauf abschließen. | Automatisch beim Abschluss in B14 | A07 (02:19–02:22) |
| B16 | WINAPO | Dialog „E-Rezepte bearbeiten“ | Vom Server geholte E-Rezept-Daten prüfen und übernehmen. | QR-Code des E-Rezepts in B14 scannen | A08 (03:54–04:27) |
| B17 | WINAPO | „Arzneimittel-Auswahl gemäß Rahmenvertrag“ | Abzugebenden (Rabatt-)Artikel wählen. | B16 „Übernehmen“ | A08 (04:29–04:40) |
| B18 | WINAPO | Modul „E-Rezepte“ (Listen, Quittung) | Abgegebene E-Rezepte quittieren, verbesserbare nacharbeiten. | Modul „E-Rezepte“ | A08 (05:54–06:06, 07:20–07:33) |
| B19 | WINAPO | „E-Rezept Management“ – „Verordnung übertragen“ | Rezepte stapelweise signieren und zur Abrechnung senden. | Modul „E-Rezept Management“ | A08 (06:26–06:50) |
| B20 | WINAPO | M·I·S (Management-Informations-System) | Umsatz- und Geschäftsentwicklung als Grafiken. | nicht gezeigt | A07 (03:13–03:25) |
| B21 | Apoware Onlineshop | Startseite | Einstieg in den Geschäftskunden-Shop. | Webadresse | A09 (03:37–07:38, 12:25) |
| B22 | Apoware Onlineshop | Artikelliste / Kategorie | Treffer sortieren, filtern, als Kacheln oder Liste zeigen. | Suche, Kachel oder Menü „Alle Artikel“ | A09 (10:25–12:13, 17:34, 19:14–19:24) |
| B23 | Apoware Onlineshop | Produktdetailseite | Artikeldetails und Mengenrabatt sehen, in Warenkorb oder Merkliste legen. | Klick auf Artikel in B22 | A09 (22:05–23:59) |
| B24 | Apoware Onlineshop | Warenkorb | Mengen ändern, Artikel entfernen, Merkliste übernehmen. | Knopf „WARENKORB“ | A09 (20:03, 21:19, 24:45) |
| B25 | Apoware Onlineshop | Kasse (Checkout) | Adresse, Zahlungsart, Prüfung, Pflichtangaben, Kauf auslösen. | B24 „ZUR KASSE“ | A09 (22:25–23:09, 24:14–26:13) |
| B26 | Apoware Onlineshop | Bestellbestätigung | Abschluss der Bestellung bestätigen. | B25 „JETZT KAUFEN“ | A09 (23:20, 26:20) |
| B27 | Apoware Onlineshop | Registrierung (2 Stufen) und Anmeldung | Kundenkonto anlegen, bestätigen, anmelden. | „Mein Konto“ | A09 (08:05–13:55) |
| B28 | Apoware Onlineshop | Mein Konto | Login-Protokoll, persönliche Daten, Adressen. | Symbol „Mein Kundenkonto“ | A09 (20:00–20:32) |
| B29 | Apoware Onlineshop | Meine Bestellungen | Bestellverlauf mit Status und „Erneut kaufen“. | „Mein Konto“ → „Meine Bestellungen“ | A09 (23:55, 24:53) |
| B30 | IXOS | Hauptmenü (Reiter mit Kachelraster) | Zentrale Navigation in alle Module. | Programmstart | A13 (01:17), A16 (00:21), A25 (02:22), A26 (01:19–01:37), A27 (06:52), A28 (03:08), A29 (04:36) |
| B31 | IXOS | Kasse | Verkauf erfassen und abschließen. | B30 „VERKAUF“ → „Kasse“ | A12 (01:14–02:40), A14 (01:54–04:38), A16 (00:21–03:33), A27 (01:44–04:50), A29 (01:44), A31 (02:14, 03:21) |
| B32 | IXOS | Fenster „Abholung/Lieferung“ | Abholung, Bote oder Post festlegen, Lieferdaten und Tour. | B31 „Total“ | A12 (01:22), A16 (00:37–03:27) |
| B33 | IXOS | Fenster „Offene Posten“ | Offene Vorgänge eines Kunden (Vorablieferungen, Abholungen) in die Kasse holen. | B31 „Abholung F5“ oder automatisch bei Kundenwahl | A12 (02:20–02:34), A14 (04:01–04:31) |
| B34 | IXOS | „Heutige Aufgaben“ / IXOS Notes | Eingegangene App-Bestellungen als Aufgabe melden und abarbeiten. | Erscheint automatisch bei Bestelleingang | A12 (00:53–01:35), A13 (01:06) |
| B35 | IXOS | Faktura mit „Auftragsdetails“ | Aufträge, Lieferscheine, Rechnungen, Mahnungen verwalten. | Modul Faktura | A14 (03:03–03:29) |
| B36 | IXOS | Warenlogistik (Reiter-Übersicht) | Bestellungen, Lieferungen, Retouren und Archiv verwalten. | B30 „SORTIMENT“ → „Warenlogistik“ | A21 (00:20–02:08), A22 (01:28–02:19), A24 (06:38–07:39) |
| B37 | IXOS | Auftragsdetails Lieferung (Rabatte) | Artikel- und Auftragsrabatte erfassen. | B36 Lieferung wählen → „F5 Bearbeiten“ | A21 (00:54–01:44) |
| B38 | IXOS | „Lieferscheindaten erfassen“ | Kopfdaten eines Lieferscheins ohne Bestellbezug anlegen. | B36 „Lieferungen“ → „F3 Neu“ oder MSV3-Barcode scannen | A22 (02:19–02:51, 04:30–04:49), A24 (07:39–07:59) |
| B39 | IXOS | „Wareneingang Artikel erfassen“ | Gelieferte Packungen scannen und gegen Erwartung prüfen. | B36 „F12 Waren-eingang“ oder nach B38 | A22 (01:44–05:37), A24 (06:42–07:18), A28 (01:35–02:04) |
| B40 | IXOS | „Wareneingang buchen“ / „Wareneingang wertbuchen“ | Wareneingang mit Rechnungsdaten kaufmännisch abschließen. | „F12 Buchen“ bzw. „F12 Wertbuchen“ | A21 (00:43, 01:44–02:04), A22 (02:03, 03:57), A24 (07:18, 08:20), A28 (03:03) |
| B41 | IXOS | „securPharm-Status anzeigen“ | Ergebnis der Echtheitsprüfung im Wareneingang. | Beim Buchen in B39 (einstellbar) | A28 (02:07–03:01) |
| B42 | IXOS | „Manuell securPharm-Daten erfassen“ | Packungsdaten von Hand eingeben, wenn der Code nicht lesbar ist. | B39 „Strg+F3 securPharm manuell“ | A28 (01:47–01:57) |
| B43 | IXOS | „Packungsinformationen erfassen“ (mit Quarantäne-Abfrage) | Prüfpflichtige Packungen im Verkauf nachscannen, Verdachtsfälle aussondern. | Automatisch bei „Total“ in B31 | A27 (02:48–04:56) |
| B44 | IXOS | „securPharm-Verwaltung“ | Verlauf aller Packungsprüfungen mit Status und Protokoll. | B30 „SORTIMENT“ → „securPharm-Verwaltung“ | A27 (06:54–07:19) |
| B45 | IXOS | Artikeldetails – Reiter „ABDA-Vertriebsinfo“ | Prüfpflicht-Angaben eines Artikels. | Artikelverwaltung | A27 (05:58–06:05) |
| B46 | IXOS | Firmenstamm | Stammdaten der Apotheke, securPharm-Zertifikat, Logos. | B30 „SYSTEMPFLEGE“ → „Firmenstamm“ bzw. „BÜRO“ → „Firmenstamm“ | A13 (02:55–03:20), A25 (02:25–03:08), A26 (01:38–01:48) |
| B47 | IXOS | Systemeinstellungen | Verhalten einzelner Module einstellen. | B30 „SYSTEMPFLEGE“ → „Systemeinstellungen“ / „System pflegen“ | A13 (01:26–02:39), A28 (03:10–04:02), A29 (03:32–03:49, 08:05), A31 (02:17–03:00) |
| B48 | IXOS | „GDNPD und Kassen-Nachschau“ | Kassendaten für Prüfer exportieren. | B30 „BÜRO“ → „GDNPD und Kassen-Nachschau“ | A29 (04:40–04:58) |
| B49 | IXOS | „Auswahl Abschluss-/Summenbon“ | Z-Bon erstellen. | Kasse | A29 (07:04–07:08) |
| B50 | IXOS | Kassenbon mit TSE-Daten (Bon-Vorschau) | Beleg mit Sicherheitsdaten oder Ausfallhinweis. | Nach Verkaufsabschluss | A29 (01:58–02:17) |
| B51 | IXOS | IXOS Assistent (nur mündlich beschrieben) | Fragen zur Software per KI beantworten, sonst an Support weiterleiten. | Knopf unten rechts | A11 (01:04–04:30) |
| B52 | IXOS | „Datenübernahme Fremdsystem“ | Daten aus Altsystemen übernehmen. | Bei der Installation (Hersteller) | A32 (01:07) |
| B53 | IXOS | Kundenanzeige | Zweiter Bildschirm für Kunden mit App-Hinweis. | Läuft an der Kasse mit | A37 (03:05) |
| B54 | IXOS | DMS (Dokumentenablage, nur Animation) | Belege ablegen und wiederfinden. | aus IXOS heraus | A33 (00:31–01:55) |
| B55 | PT Mobiler Wareneingang | Startseite Handgerät | Wahl zwischen Wareneingang und Inventur. | App-Start | A23 (01:37), A24 (00:29) |
| B56 | PT Mobiler Wareneingang | Einstellungen (mit Unterseiten) | WLAN, Server und Geräte-Nummer einrichten. | Seitenmenü → „Einstellungen“ | A23 (03:17–05:58) |
| B57 | PT Mobiler Wareneingang | „Verbindungsstatus“ und Fernwartung | Verbindung prüfen, Fernzugriff für Support freigeben. | Einstellungen bzw. Seitenmenü → „Fernwartung“ | A23 (06:43–07:31) |
| B58 | PT Mobiler Wareneingang | Lieferschein anlegen und Lieferant zuordnen | Lieferschein-Nummer erfassen, Lieferant wählen. | B55 „Mobiler Wareneingang“ → „Wareneingang“ | A24 (00:40–01:25) |
| B59 | PT Mobiler Wareneingang | Artikel erfassen | Packungen scannen, Verfall und Menge erfassen. | nach B58 | A24 (01:30–02:57) |
| B60 | PT Mobiler Wareneingang | Lieferscheinbearbeitung | Zwischenstand sehen, korrigieren, Lieferschein abschließen. | „Zurück“ aus B59 | A24 (03:03–05:35) |
| B61 | Meine Apotheke (App, Stand 2018) | Artikelsuche / Produktdetail | Artikel suchen und in den Warenkorb legen. | App | A12 (00:41–00:44), A13 (00:53–00:56, 02:31) |
| B62 | Meine Apotheke (App, Stand 2018) | Warenkorb | Bestellung an die Apotheke senden. | Warenkorb-Symbol | A12 (00:46–00:47), A13 (02:39) |
| B63 | Meine Apotheke (App, Stand 2018) | „Meine offenen Bestellungen“ | Bestellstatus und Historie. | nicht gezeigt | A12 (01:38) |
| B64 | Meine Apotheke (App, Stand 2022) | Startseite | Einstieg mit drei Kacheln und Apothekenstatus. | App-Start | A31 (04:45) |
| B65 | Meine Apotheke (App, Stand 2022) | „REZEPTE EINLÖSEN & VERWALTEN“ | E-Rezept scannen oder Rezept fotografieren. | B64 „Rezept einlösen“ | A31 (05:00) |
| B66 | Meine Apotheke (App, Stand 2022) | „MEIN BEREICH & VERWALTEN“ | Postfach, Konto, Apotheke, Rechtliches. | Tab „Konto“ | A31 (05:12–05:21) |
| B67 | Meine Apotheke (Web) | „MEIN BEREICH“ | Mitteilungen, Dokumente und Bestellstatus im Browser. | Web-Anwendung | A31 (05:34–05:46) |
| B68 | PHARMATECHNIK Website | Formular „Jetzt TSE-Paket sichern:“ | Zusatzgerät für Kassenvorschrift bestellen. | pharmatechnik.de | A29 (01:34) |
| B69 | awintaONE | Startseite | Menü links, zuletzt genutzt in der Mitte, Neuigkeiten rechts. | Programmstart | A40 (00:35, 01:28–01:52, 02:03) |
| B70 | aHelp (awinta) | Hilfe-Fenster | Frage eingeben, Antwort oder Lösungswege bekommen. | Knopf „aHelp®“ | A40 (01:56), A41 (00:24–00:32) |
| B71 | callmyApo | Rezept fotografieren | Papierrezept per Foto an die Apotheke senden. | App | A40 (01:15–01:16) |
| B72 | callmyApo | „EINSTELLUNGEN“ | Schutz, Login, Datenschutz. | App | A40 (01:18) |
| B73 | Salonized (Stand 2018) | Dashboard | Startseite mit Kennzahlen und Guthaben. | Anmeldung | F01 (00:09) |
| B74 | Salonized | „Rooster“ (Dienstplan) | Öffnungszeiten und Arbeitszeiten je Mitarbeiter. | Menü „INSTELLINGEN“ → „Rooster“ | F01 (00:11–01:33) |
| B75 | Salonized | Pop-up „Beheer dagrooster“ | Arbeitszeit, Wiederholung und Pause eines Tages festlegen. | Klick auf Tag in B74 | F01 (00:46–01:30) |
| B76 | Salonized | „Agenda“ (Kalender) | Termine je Mitarbeiter und Warteliste. | Menü „Agenda“ | F01 (01:38), F03 (00:41), F05 (00:12), F06 (00:33) |
| B77 | Salonized | Marketing – „Overzicht“ | Wirkung der Marketing-Werkzeuge in Zahlen. | Menü „Marketing“ | F03 (00:11–00:25), F04 (00:14) |
| B78 | Salonized | Marketing – „Wachtlijst“ | Warteliste mit Übergabe in den Kalender. | B77 Reiter „Wachtlijst“ | F03 (00:34–00:41) |
| B79 | Salonized | Marketing – „E-mail“ / Einstellungen „Uitnodiging nieuwe afspraak“ | Automatische Einladungs-Mail ein- und einstellen. | B77 Reiter „E-mail“ → „Instellingen“ | F03 (00:59–01:09) |
| B80 | Salonized | Marketing – „Filters“ (Segmentliste) | Gespeicherte Kundengruppen, Start einer Mail. | B77 Reiter „Filters“ | F03 (01:12), F04 (00:19–01:03) |
| B81 | Salonized | Pop-up „Filter een segment“ | Kundengruppe aus Bedingungen bauen und speichern. | B80 „Filter een segment“ | F03 (01:14–01:17), F04 (00:22–00:59) |
| B82 | Salonized | „Klanten“ (Kundenliste mit Filtern) | Kundenkartei live filtern. | Menü „Klanten“ | F05 (00:19–00:47) |
| B83 | Salonized | Overlay „Bericht“ | Art der Nachricht an die gefilterten Kunden wählen. | B82 „Verstuur bericht“ | F05 (00:50–00:54) |
| B84 | Salonized | E-Mail-/Newsletter-Editor | Mailing gestalten, Empfängerzahl sehen. | B83 „Nieuwsbrief ontwerpen“ oder B80 „E-mailen“ | F04 (01:04–01:12), F05 (00:56–00:57) |
| B85 | Salonized | Instellingen – „Communicatie“ | Texte der automatischen Mails mit Platzhaltern anpassen. | Menü „Instellingen“ → „Communicatie“ | F06 (00:13–01:48) |
| B86 | Salonized | Instellingen – „Bedrijfsinformatie“ | Firmendaten, Logo, Social-Media-Konten. | Menü „Instellingen“ → „Bedrijfsinformatie“ | F06 (01:34–01:37) |
| B87 | Salonized Buchungs-Widget | „Choose services“ | Kunde wählt Leistungen. | Knopf „Book appointment“ auf der Salon-Website | F07 (00:12–00:13), F03 (00:46) |
| B88 | Salonized Buchungs-Widget | Mitarbeiter und „Choose appointment“ | Kunde wählt Mitarbeiter, Tag und Uhrzeit. | B87 „Choose time“ | F07 (01:24), F03 (00:50–00:54), F01 (01:48) |
| B89 | Salonized Buchungs-Widget | „Your details“ | Kunde gibt Kontaktdaten ein und bestätigt. | Uhrzeit in B88 | F07 (01:27) |
| B90 | Salonized Buchungs-Widget | „See you soon!“ | Buchungsbestätigung. | B89 „Confirm appointment“ | F07 (01:33) |

---

## Bildschirme

### B1: Lexware Warenwirtschaft – Startseite „Warenwirtschaft“
* **Zweck:** Zentrale Arbeitsfläche; zeigt den Belegfluss als Kacheln.
* **Inhalt von oben nach unten:**
  1. Titelleiste: `"Lexware premium - Sound and More - Supervisor - [Warenwirtschaft]"` (Programm, Firma der Musterdatenbank, angemeldeter Benutzer, Modul).
  2. Menüleiste: `"Datei"`, `"Bearbeiten"`, `"Ansicht"`, `"Berichte"`, `"Verwaltung"`, `"Extras"`, `"Fenster"`, `"?"` (Hilfe).
  3. Navigationszeile: `"Hauptnavigation [F12]"`, `"Startseite"`, `"Recherche"`, `"eCRM"`, `"Kundenmanager"`, rechts `"Arbeitsseite"`, `"Service Center"`.
  4. Überschriften `"Warenwirtschaft"` (links) und `"Info Center"` (rechts).
  5. Neun Kacheln (Auswertung nennt „acht“, zählt aber neun auf): oben `"Angebot"`, `"Auftragsbestätigung"`, `"Bestellung"`; Mitte `"Kunde"`, `"Lieferant"`, `"Wareneingang"`; unten `"Rechnung"`, `"Lieferschein"`, `"Eingangsrechnung"`.
  6. Direktlinks: `"Artikel verwalten"`, `"Lohnleistungen"`, `"Projekte"`, `"Abo/Wartung"`, `"Mahnwesen starten"`, `"Zahlungsverkehr"`, `"Kataloge"`, `"Berichtsseite"`, `"Statistik"`, `"Stapelverarbeitung"`, `"Weitere Funktionen"`.
  7. Statuszeile: links `"Probleme (0) & Hinweise (1)"`, rechts `"Business Cockpit"`.
* **Eingaben → Verarbeitung → Ausgaben:** keine eigene Verarbeitung; Verteiler zu den Belegarten. Berichte (`"Berichte"`, `"Berichtsseite"`, `"Statistik"`) sind vorhanden, aber nicht geöffnet.
* **Knöpfe:** Kachel `"Bestellung"` → B2; Direktlink `"Artikel verwalten"` → B8; Menü `"Extras"` → `"Bestellwesen"` → `"Bestellung"`/`"Bestellanfragen"`/`"Bestelleingang"`; Menü `"Verwaltung"` → `"Aufträge Einkauf"` → B5.
* **Weg dorthin:** Programmstart (Benutzer bereits angemeldet).
* **Belege:** K01 (00:00, 00:12–00:20, 07:35). Störend: Einblendung `"Lexware News"` während der Arbeit (02:05).

### B2: Lexware Warenwirtschaft – Bestellung erzeugen, Seite 1 von 2 „Auswahl“
* **Zweck:** Lieferant wählen, für den bestellt wird.
* **Inhalt von oben nach unten:** Titel `"Bestellung erzeugen Seite 1 von 2"`, Bereich `"Auswahl"`; Lieferantenliste (Beispiel `"Musikgroßhandel Müller"`); Kästchen `"Artikel, deren Mindestbestand unterschritten ist"`; Kästchen `"bereits bestellte Ware berücksichtigen"`; Knopf `"Weiter >"`.
* **Eingaben → Verarbeitung → Ausgaben:** Lieferant + Filter → System zeigt nur Lieferanten mit Bedarf (Mindestbestand unterschritten) und rechnet offene Bestellmengen heraus → Artikelvorschlag auf B3.
* **Knöpfe:** `"Weiter >"` → B3.
* **Weg dorthin:** B1 Kachel `"Bestellung"` (1 Klick) oder `"Extras"` → `"Bestellwesen"` → `"Bestellung"`.
* **Belege:** K01 (00:34–01:15).

### B3: Lexware Warenwirtschaft – Bestellung erzeugen, Seite 2 von 2 „Bestellung“
* **Zweck:** Bestellmengen festlegen.
* **Inhalt von oben nach unten:** Titel `"Bestellung erzeugen Seite 2 von 2"`, Bereich `"Bestellung"`; Artikeltabelle (Beispiel `"Carrie Underwood - Blown Away"`, Bestand `0`, Mindestbestand `100`) mit Spalten u. a. `"Bestellmenge"` und `"Bestellen"` (Kästchen); unten rechts `"Speichern"`.
* **Eingaben → Verarbeitung → Ausgaben:** Bestellmenge (z. B. `500`) + Haken `"Bestellen"` → erst dann wird `"Speichern"` aktiv → Beleg `"Bestellung Nr. 1"`, Eintrag „Bestellung“ im Lagerjournal (B8), Ausgabe-Dialog B4.
* **Knöpfe:** `"Speichern"` (ausgegraut, bis mindestens ein Haken gesetzt ist).
* **Weg dorthin:** B1 → B2 → `"Weiter >"`.
* **Belege:** K01 (01:17–01:52).

### B4: Lexware Warenwirtschaft – Beleg-Ausgabe
* **Zweck:** Nach jedem Speichern den Beleg ausgeben.
* **Inhalt von oben nach unten:**
  1. Dialog `"Bestellung Nr. 1: Musikgroßhandel Müller"` mit Kästchen `"Soll der Auftrag ausgedruckt werden?"` (vorbelegt aktiv), Knöpfe `"Übergehen"`, `"OK"`.
  2. Fenster `"Einstellung: Wählen Sie das Zielgerät und die Formularvariante aus."` mit Wahl `"Drucker"` (Adobe PDF) oder `"Export"` (PDF, MS Word, PDF-Datei, Datei); Knöpfe `"Vorschau"`, `"Abbrechen"`.
  3. Druckvorschau des Belegs; Linksklick vergrößert; `"Seitenansicht beenden"`.
* **Eingaben → Verarbeitung → Ausgaben:** gespeicherter Beleg + Ausgabeziel → Druck, PDF/Word-Datei oder Vorschau. Gleicher Ablauf für `"Wareneingang Nr. 1"`.
* **Knöpfe:** `"Übergehen"` überspringt die Ausgabe; `"OK"` → Zielgerät; `"Vorschau"`; `"Abbrechen"`.
* **Weg dorthin:** automatisch nach `"Speichern"` in B3 oder B7.
* **Belege:** K01 (02:02–03:45, 06:21–06:38, 07:14). Auswertung wertet die Kette mehrerer Pflichtfenster als Schwäche.

### B5: Lexware Warenwirtschaft – Aufträge Einkauf
* **Zweck:** Einkaufsbelege finden und weiterbearbeiten.
* **Inhalt von oben nach unten:** Auswahlfenster für die Auftragsart (gewählt `"Bestellung"`, `"OK"`); Zeilenliste der Belege; rechte Seitenleiste `"Aktionsliste einkaufen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Auftragsart → gefilterte Belegliste → Aktion auf einem Beleg.
* **Knöpfe:** Seitenleiste oder Rechtsklick: `"Auftrag bearbeiten"`, `"duplizieren"`, `"löschen"`, `"drucken"`.
* **Weg dorthin:** Menü `"Verwaltung"` → `"Aufträge Einkauf"` → Auftragsart → `"OK"`.
* **Belege:** K01 (03:52–04:39).

### B6: Lexware Warenwirtschaft – Bestelleingang buchen, Seite 1 von 2 „Auswahl“
* **Zweck:** Offene Bestellung wählen, deren Ware eingetroffen ist.
* **Inhalt:** Titel `"Bestelleingang buchen - Seite 1 von 2"`, Bereich `"Auswahl"`, Liste offener Bestellungen je Lieferant, `"Weiter >"`.
* **Eingaben → Verarbeitung → Ausgaben:** Auswahl der Bestellung → Positionen auf B7. Teilweise gelieferte Bestellungen bleiben hier gelistet; vollständig gelieferte verschwinden.
* **Knöpfe:** `"Weiter >"` → B7.
* **Weg dorthin:** `"Extras"` → `"Bestellwesen"` → `"Bestelleingang"`.
* **Belege:** K01 (05:05–05:21, 06:42–06:51, 07:28).

### B7: Lexware Warenwirtschaft – Bestelleingang buchen, Seite 2 von 2 „Bestelleingang“
* **Zweck:** Tatsächlich gelieferte Menge buchen.
* **Inhalt:** Titel `"Bestelleingang buchen - Seite 2 von 2"`, Bereich `"Bestelleingang"`; Positionen mit Bestellmenge (`500`) und Spalte `"Zugang"`; Kästchen `"Bestellung als erledigt kennzeichnen"`; `"Speichern"`.
* **Eingaben → Verarbeitung → Ausgaben:** Zugang `400` statt `500` → System nimmt den Haken „erledigt“ automatisch weg, Bestellung bleibt offen → Beleg `"Wareneingang Nr. 1"`. Beim zweiten Aufruf schlägt das System die Restmenge `100` vor und setzt den Haken wieder → Bestellung erledigt, Bestand steigt. Ausgabe über B4.
* **Knöpfe:** `"Speichern"`.
* **Weg dorthin:** B6 → `"Weiter >"`.
* **Belege:** K01 (05:24–05:57, 06:54–07:11).

### B8: Lexware Warenwirtschaft – Artikel verwalten, Reiter „Lagerjournal“
* **Zweck:** Bericht über alle Bewegungen eines Artikels.
* **Inhalt:** Artikelauswahl; unterer Reiter `"Lagerjournal"`; Tabelle mit `"Datum/Uhrzeit"`, `"Vorgang"` (z. B. `"Bestellung <BE>"`, `"Wareneingang <WE1>"`), `"Beleg-Nr."`, `"Menge"`, `"Bestellt"` (noch offen), `"Bestand"`, `"Bediener"`.
* **Eingaben → Verarbeitung → Ausgaben:** keine Eingabe; Ausgabe: chronologischer Verlauf Bestellung 500 → Eingang 400 → Eingang 100 → Bestand 500, mit Benutzer.
* **Weg dorthin:** B1 Direktlink `"Artikel verwalten"` → Artikel wählen → Reiter `"Lagerjournal"`.
* **Belege:** K01 (07:35–07:48).

### B9: WINAPO – Benutzer-Anmeldung
* **Zweck:** Schnelle Anmeldung ohne Passwort.
* **Inhalt von oben nach unten:** oben links `"Benutzer-Anmeldung"`; oben rechts Symbol des Fingerabdruck-Lesers `"WINAPO® IDent-Test"`; Kachelraster mit Fotos und Namen (z. B. `"Frau Koc"`, `"Frau Hirdina"`, `"Frau Mayer"`, `"Frau Prestel"`, `"Frau Nadine Harscher"`, `"Herr Michael Bentz"`).
* **Eingaben → Verarbeitung → Ausgaben:** Finger auf USB-Leser → Erkennung → Arbeitsfläche öffnet sich, oben rechts Bild des angemeldeten Benutzers.
* **Weg dorthin:** Programmstart.
* **Belege:** A07 (02:58–03:00).

### B10: WINAPO – Warenwirtschaft, Artikel-Info
* **Zweck:** Artikel nachschlagen.
* **Inhalt von oben nach unten:** Systemleiste `"Arbeitsplatz"`, `"Artikel"`, `"Archiv"`, `"Finanzen"`, `"Partner"`, `"Dienste"`, `"System"`; Reiter `"Analyse"`, `"Auskunft"`, `"Artikel-Info"`, `"Bestellung"`, `"Rezeptur"`, `"Zusatzfunktionen"`, `"Einstellungen"`, `"Fenster"`; Schnellknöpfe `"Kontextsuche"`, `"Generische Suche"`, `"Alternative Artikel"`, `"Artikel Info"`, `"*** Suchkriterien"`, `"Auskunft Artikel"`, `"Wawi-Technologie"`, `"Beratung"`, `"Spez. Beratung"`, `"Kondit.-Filter"`, `"Kunden-Anteil"`, `"Favoriten"`; Artikeldetails (Beispiel `"ASPIRIN 0.5 Tab"`).
* **Eingaben → Verarbeitung → Ausgaben:** Artikel → Detailanzeige; Tipp auf `"Abdata-Klassen"` zeigt Klassifikationen und Wirkstoffe.
* **Weg dorthin:** Reiter `"Artikel Info"` (Touch).
* **Belege:** A07 (00:16–00:17). Ergänzend mündlich: Großhandels-Verfügbarkeit abfragen (A01, 00:54), „Homöopathie-Assistent“ (A02 00:43, A03 00:20) – nicht gezeigt.

### B11: WINAPO – Kunden-Dossier mit Verlaufsgraph
* **Zweck:** Beratung mit Kundenhistorie.
* **Inhalt:** Fenster `"Kunden-Dossier"`, Overlay mit Verlaufsgraph medizinischer Messwerte (z. B. Blutzucker über Zeit).
* **Eingaben → Verarbeitung → Ausgaben:** gespeicherte Messwerte → Kurve.
* **Weg dorthin:** Kundenverwaltung (Klickweg nicht gezeigt).
* **Belege:** A07 (00:34–00:35).

### B12: WINAPO – DosiCare, Dosierraster
* **Zweck:** Heimversorgung und Verblisterung planen.
* **Inhalt:** Patientenliste (Beispiel `"Herr Testlogo, Alpin"`); Wochenraster mit Spalten morgens, mittags, abends, nachts.
* **Eingaben → Verarbeitung → Ausgaben:** Patient + Antippen der Felder → Einnahmeplan (4–5 Tipps geschätzt).
* **Weg dorthin:** Modul DosiCare (nicht im Einzelnen gezeigt).
* **Belege:** A07 (01:51).

### B13: WINAPO – Rezeptur-Taxation, „Methadon-Zubereitung“
* **Zweck:** Rezepturpreis bzw. Zubereitung berechnen.
* **Inhalt:** Bildschirm-Zifferntastatur; Fenster `"Methadon-Zubereitung"` mit Einzeldosis (z. B. `"120"` mg) und Gesamtmenge; Knopf `"Übernehmen"` unten rechts.
* **Eingaben → Verarbeitung → Ausgaben:** Dosis + Menge → Berechnung → Übernahme in den Vorgang.
* **Weg dorthin:** Rezeptur-Taxation (nicht im Einzelnen gezeigt).
* **Belege:** A07 (02:04–02:05).

### B14: WINAPO – Kasse „Abverkauf“
* **Zweck:** Verkauf und E-Rezept-Abgabe.
* **Inhalt von oben nach unten:** grüne Leiste mit `"WINAPO"`-Logo, Modul (`"Abverkauf"` bzw. `"E-Rezepte"`), `"Vorgang erfassen"`, Benutzer (z. B. `"Pharmacie, Test"`, `"Murmann, Gabi"`), Uhrzeit, Zahnrad (unsicher), rotes `"X"`; Erfassungszeile `"Vorgang erfassen"`; Kundenzeilen (Name, Kundennummer, Krankenkasse); Tabelle `"Pos."`, `"Artikelbezeichnung"`, `"Menge"`, `"Zuzahlung"`, `"Preis"`; rechts `"Infobereich"` mit u. a. `"E-Rezept bearbeiten"`, `"Storno"`, `"Drucken"` (unsicher); unten große Summe (z. B. `"17,66 €"` rot, `"0,00 €"` grün) und farbige F-Tasten-Kacheln. In A07 Beispiel Kunde `"Herr Michael Bentz"`, Summe `"2,51 €"`.
* **Eingaben → Verarbeitung → Ausgaben:** Artikel, Rezept-QR-Code (Sammelcode oder Einzelcodes je Verordnung), Kunde → Abgabe nach Rahmenvertrag (B16, B17) → Kassenliste, Zuzahlung, Bon (B15). Mobiler „Notdienst-Scanner“ überträgt gescannte Codes automatisch hierher.
* **Knöpfe:** `"E-Rezept bearbeiten"` (Kunden-/Verordnerdaten digital korrigieren); Abschluss öffnet B15.
* **Weg dorthin:** Modul Kasse.
* **Belege:** A07 (02:19), A08 (01:21–04:55, 08:12–08:32). Mündlich: Fehlbedienung löst Abfrage „Wollen Sie es wirklich machen?“ aus (A01, 00:35).

### B15: WINAPO – Kasse, Overlay „Drucken“
* **Zweck:** Druckumfang beim Abschluss wählen.
* **Inhalt:** Kästchen `"Kassenzettel drucken"`, `"PZN ausdrucken"`; Knöpfe `"Drucken"`, `"Kein Druck"`.
* **Eingaben → Verarbeitung → Ausgaben:** Druckwahl → Bon gedruckt, Verkauf abgeschlossen.
* **Weg dorthin:** öffnet sich automatisch beim Abschluss in B14.
* **Belege:** A07 (02:19–02:22).

### B16: WINAPO – Dialog „E-Rezepte bearbeiten“
* **Zweck:** Abgerufene E-Rezept-Daten anzeigen.
* **Inhalt:** Daten der Verordnung vom TI-Server; grüner Knopf mit Haken `"Übernehmen"` unten rechts.
* **Eingaben → Verarbeitung → Ausgaben:** gescannter QR-Code → Abruf vom Server → Anzeige → Übernahme führt zu B17.
* **Weg dorthin:** QR-Code in B14 scannen.
* **Belege:** A08 (03:51–04:27).

### B17: WINAPO – „Arzneimittel-Auswahl gemäß Rahmenvertrag“
* **Zweck:** Abzugebenden Artikel nach Vertragsregeln bestimmen.
* **Inhalt:** Auswahlliste (Rabattpartner-Artikel), grüner Knopf `"Übernehmen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Auswahl → Artikel steht in der Kassenliste von B14.
* **Weg dorthin:** B16 `"Übernehmen"`.
* **Belege:** A08 (04:29–04:42).

### B18: WINAPO – Modul „E-Rezepte“ (Listen und Quittung)
* **Zweck:** Pflichtschritte nach der Abgabe.
* **Inhalt:** Liste `"Nicht quittierte E-Rezepte gematik"`; Reiter `"Verbesserbare E-Rezepte"`; Kontextmenü `"Quittung anfordern"`; Dialog `"Verordnungen werden bei der gematik quittiert"` mit grünem Haken; Ladebalken `"Noch 1 gematik-Quittung(en) abholen... 0%"`.
* **Eingaben → Verarbeitung → Ausgaben:** Rezept wählen (Rechtsklick) → Quittung bei der gematik holen (Frist: bis Ende des Folgetags, 05:43) → Rezept wechselt aus der Liste (ins Archiv bzw. zu den abrechenbaren Posten). Verbesserbare Rezepte → in die Kasse laden (`"Vorgang erfassen"`), korrigieren, neu signieren, erneut senden.
* **Knöpfe:** Rechtsklick → `"Quittung anfordern"`; grüner Haken bestätigt.
* **Weg dorthin:** Modul `"E-Rezepte"` öffnen.
* **Belege:** A08 (05:31–06:06, 07:20–07:33).

### B19: WINAPO – „E-Rezept Management“, „Verordnung übertragen“
* **Zweck:** Kontrollierte Rezepte signieren und an das Abrechnungszentrum senden.
* **Inhalt:** Knopf `"Verordnung übertragen"`; auf dem Kartenterminal PIN-Abfrage, danach `"PIN erfolgreich verifiziert!"` und blauer Fortschrittsbalken.
* **Eingaben → Verarbeitung → Ausgaben:** Rezeptauswahl + PIN → Stapelsignatur (bis zu 50 Rezepte mit einer PIN) → Übertragung an das Rechenzentrum; Rückmeldungen erscheinen später als „verbesserbar“ in B18.
* **Weg dorthin:** Modul `"E-Rezept Management"`.
* **Belege:** A08 (06:26–06:50).

### B20: WINAPO – M·I·S
* **Zweck:** Bericht zur wirtschaftlichen Entwicklung.
* **Inhalt:** Titel `"M·I·S"`, farbige 3D-Balken mit Prozentwerten (`"3%"` bis `"51%"`), ansteigende Kurven. Laut Video auch mobil auf Smartphone/iPad abrufbar (03:19).
* **Eingaben → Verarbeitung → Ausgaben:** Verkaufs- und Umsatzdaten → Grafiken. Einzelne Kennzahlen nicht lesbar.
* **Weg dorthin:** nicht gezeigt.
* **Belege:** A07 (03:13–03:25). Werbefilm A06 nennt das Modul `"Meine WINAPO Auswertungen"` (00:37) ohne Bildschirm.

### B21: Apoware Onlineshop – Startseite
* **Zweck:** Einstieg in den Shop für Apotheken (Verbrauchsmaterial, Hardware-Zubehör).
* **Inhalt von oben nach unten:** grüne Leiste `"Kauf auf Rechnung"`, `"Kostenloser Versand ab 100 € netto"`, `"Bis 12 Uhr bestellt, Versand am gleichen Tag"`; Kopf mit Logo `"CGM CompuGroup Medical"` (führt zur Startseite), Suche `"Produkte suchen..."`, Symbole `"Mein Kundenkonto"`, `"Merkliste"`, Knopf `"WARENKORB"` mit Betrag; Menü `"Start"`, `"Alle Artikel"`, `"Service"`; Banner `"Der neue Apoware®-Online-Shop!"` und `"Herzlich Willkommen im Apoware®-Shop!"` mit `"JETZT ANMELDEN!"` (Newsletter); Kachel-Karussell `"APOWARE®-KATALOG"`, `"Verbrauchsmaterial für Ihren Kassenbondrucker"`, `"Etiketten für DYMO-Drucker"`, `"Etiketten und Transferfolie für ZEBRA-Drucker"`, `"Verbrauchsmaterial für Epson TM C3500"`, `"Tinte für Ihren EPSON Bonducker"`; Bestseller-Karussell (Bild, Name, „ab XX,XX €“, grüner Warenkorb-Knopf); Bereich „Apoware® Basics“; Fuß: `"Rechtliches"`, `"Mein Konto"` (`"Meine Daten"`, `"Meine Bestellungen"`, `"Meine Adressen"`, `"Meine Merklisten"`), `"UNSERE VISION BEI CGM"`.
* **Eingaben → Verarbeitung → Ausgaben:** Suchbegriff (mit Vorschlägen beim Tippen), Kachel oder Menü → B22.
* **Weg dorthin:** Webadresse.
* **Belege:** A09 (03:37–07:38, 12:25). Tipp: Support nur über das Kontaktformular unter `"Service"` (05:53).

### B22: Apoware Onlineshop – Artikelliste / Kategorie
* **Zweck:** Treffer eingrenzen.
* **Inhalt:** Sortierung (`"Neu im Shop"`, `"Beliebtheit"`, `"Preis auf-/absteigend"`), `"Artikel pro Seite"`, Umschalter `"Kachelansicht"`/`"Listenansicht"` (Liste zeigt Beschreibung und Kompatibilität direkt); Kategorien z. B. `"Stempel und -zubehör"`.
* **Eingaben → Verarbeitung → Ausgaben:** Suchwort (z. B. `"Patrone Epson"`) oder Kategorie + Sortierung → Trefferliste.
* **Weg dorthin:** Suche, Kachel (z. B. Zebra-Etiketten mit Gerätebildern) oder `"Alle Artikel"`.
* **Belege:** A09 (10:25–12:13, 17:34–17:48, 19:14–19:24, 21:13).

### B23: Apoware Onlineshop – Produktdetailseite
* **Zweck:** Artikel prüfen und auswählen.
* **Inhalt:** Kompatibilitätsliste, Herstellernummer, Maße; Tabelle `"Kaufen Sie mit Mengenrabatt"`; Mengenfeld mit +/-; Knöpfe `"IN DEN WARENKORB"`, `"AUF DIE MERKLISTE"`.
* **Eingaben → Verarbeitung → Ausgaben:** Menge → Preis wird bei Erreichen der Staffel sofort angepasst → Artikel im Warenkorb oder auf der Merkliste.
* **Weg dorthin:** Klick auf Artikel in B22.
* **Belege:** A09 (22:05–23:59). Beispielpreise: Trodat Printy 17,90 € (22:36), Kassenrollen ab 0,52 € (13:30).

### B24: Apoware Onlineshop – Warenkorb
* **Zweck:** Bestellung vorbereiten.
* **Inhalt:** Artikelliste mit änderbaren Mengen und `"entfernen"`; darunter Merkliste; `"Liste in den Warenkorb legen"`; `"ZUR KASSE"`.
* **Eingaben → Verarbeitung → Ausgaben:** Mengen, Merkliste → Summe → B25. Versand frei ab 100,00 € netto bzw. bei Kassenrollen ab 200 Stück (21:21).
* **Weg dorthin:** Knopf `"WARENKORB"`.
* **Belege:** A09 (20:03, 21:19–21:21, 24:45).

### B25: Apoware Onlineshop – Kasse (Checkout)
* **Zweck:** Bestellung abschließen.
* **Inhalt (Schritte):** 1. Rechnungs- und Lieferadresse wählen, `"WEITER"`; 2. Versandart (automatisch Standard); 3. Zahlungsart – nur `"Rechnung"` aktiv, `"WEITER"`; 4. Auftrag prüfen (alle Artikel); Pflichtfeld `"USt-IdNr."` oder `"Betriebsstättennummer"`; Kästchen AGB/Datenschutz; `"JETZT KAUFEN"`.
* **Eingaben → Verarbeitung → Ausgaben:** Adresse, Zahlungsart, Steuer-/Betriebsstättennummer, Zustimmung → Bestellung angelegt → B26, Eintrag in B29.
* **Weg dorthin:** B24 `"ZUR KASSE"`.
* **Belege:** A09 (22:25–23:09, 24:14–26:13).

### B26: Apoware Onlineshop – Bestellbestätigung
* **Inhalt:** `"Ihre Bestellung ist abgeschlossen – Vielen Dank für Ihre Bestellung"`.
* **Weg dorthin:** B25 `"JETZT KAUFEN"`.
* **Belege:** A09 (23:20, 26:20).

### B27: Apoware Onlineshop – Registrierung und Anmeldung
* **Zweck:** Geschäftskundenkonto anlegen.
* **Inhalt:** Stufe 1: Anrede, Titel, Vorname, Nachname, E-Mail, Passwort, Kästchen Unternehmerstatus, AGB, Newsletter. Stufe 2: Steuernummer, Name der Einrichtung, Straße/Hausnummer, PLZ/Ort, Land, Telefon. Hinweis `"Bitte registrieren Sie sich neu. Ihre alten Benutzerdaten können nicht mehr verwendet werden."`. Anmeldung über `"Mein Konto"` → `"Anmelden"`; Link `"Ich habe mein Passwort vergessen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Daten (Passwort mind. 10 Zeichen, je 1 Groß-, Kleinbuchstabe, Ziffer, Sonderzeichen) → Bestätigungs-Mail `"Bestätigen Sie Ihre E-Mail-Adresse"` → Konto aktiv. Im Video hing die Bestätigung: `"Opt-in ausstehend... Ihre E-Mail-Bestätigung ist noch ausstehend"` (13:05).
* **Weg dorthin:** `"Mein Konto"`.
* **Belege:** A09 (08:05–09:44, 11:00, 13:05–13:55).

### B28: Apoware Onlineshop – Mein Konto
* **Inhalt:** `"Ihre letzten Loginversuche"` (Datum, Uhrzeit, Status `"erfolgreich"` grün / `"fehlerhaft"` rot); `"Ihre persönlichen Daten"` (Anrede, Titel, E-Mail, Passwort maskiert, Vorname, Nachname, `"Kunden-Nr."`); `"Ihre aktuellen Rechnungs- und Lieferadressen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Anzeige; Ausgabe Sicherheitsprotokoll der Anmeldungen.
* **Weg dorthin:** Symbol `"Mein Kundenkonto"`.
* **Belege:** A09 (20:00–20:32).

### B29: Apoware Onlineshop – Meine Bestellungen
* **Inhalt:** Tabelle `"Bestellnummer"`, `"Bestelldatum"` (mit Uhrzeit), `"Bestellstatus"` (z. B. `"Neu"`), `"Gesamtbetrag"`; `"Details anzeigen"`; `"Erneut kaufen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Bestellverlauf; `"Erneut kaufen"` kopiert eine frühere Bestellung in den Warenkorb.
* **Weg dorthin:** `"Mein Konto"` → `"Meine Bestellungen"`.
* **Belege:** A09 (23:55, 24:53).

### B30: IXOS – Hauptmenü
* **Zweck:** Zentrale Navigation.
* **Inhalt von oben nach unten:** Kopfzeile mit Apothekenname, Versionszeile (z. B. `"IXOS 2019.2.0.273 | INTERN_DEV0120 | KAS106 | Di, 30.10.2018 14:19 Uhr"`) und Benutzer (`"Hänel, Rommy"`); Reihe runder Hauptreiter `"AM-Herstellung"`/`"AM-BESTELLUNG"`, `"REZEPTUR/LABOR"`, `"KOOPERATION"`, `"VERKAUF"`, `"SORTIMENT"`, `"BERATUNG"`, `"BÜRO"`, `"SYSTEMPFLEGE"`; darunter Kachelraster des gewählten Reiters; unten F-Tasten-Leiste (z. B. `"F1 Speichern"`, `"F5 Auswählen"`, `"F8 Drucken"`, `"F12 Daten exportieren"`).
* **Kacheln je Reiter (soweit gezeigt):**
  * `"VERKAUF"`: `"Kasse"`, `"Faktura"`, `"Offline-Posten"`, `"Botendienst"` u. a. (A13 01:17).
  * `"SORTIMENT"`: `"Artikelverwaltung"`, `"Warenlogistik"`, `"Kontakte"`, `"RX 4.0 Sortimentssteuerung"`, `"Lagerausgleich"`, `"Inventur"`, `"Kommissionierung"`, `"A+V Hilfsmittelvertragsdatenbank"`, `"Pricer ESL"`, `"securPharm-Verwaltung"` (A27 06:54; ähnlich A26 01:19, A28 03:08).
  * `"BÜRO"`: links `"Cockpit"`, `"Dokumentationsverwaltung"`, `"Online-Support"`, Excel, Outlook, Word, Taschenrechner; Mitte `"REPORTS"`, `"DATEV"`, `"Pharmatechnik Webshop"`, `"Pharmatechnik Akademie Dr. Graessner"`, `"IXOS Live"`; rechts `"Mitarbeiterübersicht"`, `"GDNPD und Kassen-Nachschau"`, `"Kassenbuch"`, `"Payback"`, `"Zahlungsverkehr"`, `"Internet Explorer"` (A29 04:36).
  * `"SYSTEMPFLEGE"` (4×5 Kacheln): `"Änderungsdienst"`, `"Systemeinstellungen"`, `"Angebotslisten verwalten"`, `"Artikelklassifikationen"`, `"Couponmodelle"`, `"Druckformulare"`, `"electronic-cost-declaration"`, `"Fakturierungseinstellungen"`, `"Feiertage & Notdienst"`, `"Firmenstamm"`, `"Gebührenpflege"`, `"Kontaktklassifikationen"`, `"Kundenbonusmodelle"`, `"Kundenrabattmodelle"`, `"Lagerorte"`, `"Preise und Kalkulation"`, `"Währungen"`, `"Warendeich-Optimierung"` (unsicher), `"Arbeitsplatzschutz"` (unsicher), `"Mein Profil"` (A25 02:22).
* **Eingaben → Verarbeitung → Ausgaben:** Verteiler; die Kacheln `"REPORTS"` und `"Cockpit"` deuten Berichte an, werden aber nicht geöffnet.
* **Unterschiede:** Zahl und Reihenfolge der Hauptreiter schwanken je Video (5 in A26/A27, 6 in A25/A29, 7 in A13/A16/A28), wohl wegen Fassung, Lizenz oder Bildausschnitt.
* **Weg dorthin:** Programmstart.
* **Belege:** A13 (01:17), A16 (00:21), A25 (02:22), A26 (01:19–01:37), A27 (06:52–06:54), A28 (03:08), A29 (04:36–04:42).

### B31: IXOS – Kasse
* **Zweck:** Verkauf erfassen und abschließen; Drehscheibe für Abholung, Vorablieferung, Bote und Prüfungen.
* **Inhalt von oben nach unten:** Kopf `"IXOS 2021.5.0.48.17 | Gloria Apotheke"`, Arbeitsplatz, Datum, Uhrzeit; Bediener-Reiter (z. B. `"Buchmann"`, `"Reuter"`, `"Römer"` … bzw. farbig `"Charly"`, `"Dagobert"` …); gelbes Hinweisband (z. B. `"Sendezeit für Bestellung bald erreicht…"`); Verkaufsart-Reiter `"Normal"` (bzw. `"Kasse"`), `"Rezept"`, `"Privat"`, `"grünes Rp."`, `"Total"` mit Beträgen; links Felder `"Kunde"`, `"Status"`, großes Betragsfeld (bei Vorablieferung rosa Hand-Symbol); Tabelle `"NL"`, `"Artikelbezeichnung"`, `"DAR"`, `"Einheit"`, `"Mg"`, `"Abg"`, `"VK"`, `"Gesamt"`; Zusatzfelder `"1/D Art"`, `"Bon"`, `"Gebühr"`, `"Lade"`, `"Menge"`, `"Sonder"`, `"Sonder-PZN"`; rechts `"Mein Arbeitsplatz"` mit `"Verkaufsvorgänge"` und Ziffernblock; F-Tasten u. a. `"Suchen F2"`, `"Löschen F4"`, `"Abholung F5"`, `"Mitteilung senden F7"`, `"Vorablieferung F9"`, `"Rezeptschuld Strg+F9"`, `"Kasse F11"`, `"Total F12"`/`"Parken/Rechnung F12"`. Fassung 2022.11: `"Zuzahl."` (F1), `"Zubeh."` (F2), `"Gutschein"` (F3), `"Löschen"` (F4), `"WWS"` (F5), `"Stornieren"` (F6), `"Artikelfoto"` (F7), `"Risiko-Check"` (F8), `"Warenkorb"` (F9), `"Rabatt-Info"` (F10), `"Packungs-Gr."` (F11), `"Kredit/Zahlung"` (F12).
* **Eingaben → Verarbeitung → Ausgaben:**
  * Kunde (Suchwort, z. B. `"musterarzt"`) → Popup `"Verkaufsart auswählen"` (z. B. `"4 Sprechstundenbedarf"`, `"OK F12"`); bei offenen Posten öffnet sich B33 automatisch.
  * Artikel per PZN, Name oder 2D-Code → bei Code Echtheitsprüfung im Hintergrund; bei Eingabe per Name öffnet `"Total"` B43.
  * `"Vorablieferung F9"` → Modus Vorablieferung (keine Mischung mit Normalverkauf: `"Kombinationen sind nicht möglich!"`, A14 01:35) → Zahlungsart `"Vorablieferung"`, `"Drucken F12"` → Lieferschein ohne Preise mit Fußtext `"Bitte denken Sie an die Verordnungen."`.
  * `"Total"` → B32 (Abholung/Lieferung) → Zahlungsart z. B. `"Bei Abholung"`, `"Bei Lieferung"` → Bon (B50), Botenauftrag an Modul Botendienst.
  * Ab 2022.11: Hinweis-Symbole, wenn ein anderer Lieferant günstiger oder schneller ist (A31 03:34–03:59).
* **Knöpfe:** F-Tasten wie oben; `"F7 Mitteilung senden"` schickt Freitext als Push-Nachricht an die Kunden-App (A12 01:48–01:58).
* **Weg dorthin:** B30 `"VERKAUF"` → `"Kasse"`.
* **Belege:** A12 (01:14–02:40), A14 (01:54–04:38), A16 (00:21–03:33), A27 (01:44–04:50), A29 (01:44), A31 (02:14, 03:21–03:59). Mündlich: Abruf des E-Rezepts durch Stecken der Gesundheitskarte ins Terminal, „den Rest macht IXOS“ (A35 00:19–00:23).

### B32: IXOS – Fenster „Abholung/Lieferung“
* **Zweck:** Übergabeart und Botentour festlegen.
* **Inhalt:** linke Spalte `"Lieferung erwünscht"` mit `"Abholung"`, `"per Bote"`, `"per Post"`; `"Lieferzeitpunkt"` (Dropdown `"Keine Angabe"`/`"ab"`, Kalender, Uhrzeit); Benachrichtigung (`"SMS Benachrichtigung"`/`"e-Mail Benachrichtigung"`, Adresse aus Dropdown); Freitext. Rechte Spalte `"Lieferadresse"` (Adressat, Straße, PLZ/Ort, Land, Entfernung z. B. `"ca. 0,57 km"`), Google-Symbol (bunt = Adresse gefunden, grau = unklar) mit Karte zum Setzen des Punkts; `"Für Tour einplanen"` (Vorschlag z. B. `"Vormittags-Tour"`, `"Aktuelle Anzahl Tourstationen: 2"`); `"F12 OK"`.
* **Eingaben → Verarbeitung → Ausgaben:** Übergabeart, Zeit, Benachrichtigung, Adresse (aus Kundenkartei vorbelegt) → Geokodierung, Tourvorschlag → Auftrag für Modul Botendienst; Zahlungsart springt auf `"Bei Abholung"` bzw. `"Bei Lieferung"`. Pflichtfelder für Routenplanung: Straße, Hausnummer, PLZ, Ort. SMS/E-Mail nur bei Touren mit digitaler Lieferliste (U5 Bote).
* **Weg dorthin:** B31 `"Total"`.
* **Belege:** A12 (01:22–01:31), A16 (00:37–03:33).

### B33: IXOS – Fenster „Offene Posten“
* **Zweck:** Offene Vorgänge eines Kunden abrechnen oder ausgeben.
* **Inhalt:** Reiter `"Vorablieferungen (9)"`, `"Fehlende Rezepte (0)"`, `"Nachlieferungen (0)"`, `"Faktura-Lieferungen (0)"`, `"Einzahlungen (0)"`; Zeilen je Posten (App-Bestellungen mit kleinem rotem App-Symbol); Spalte `"Abzurechnen"`; blauer Knopf `"Übernehmen F12"`.
* **Eingaben → Verarbeitung → Ausgaben:** Auswahl + Menge in `"Abzurechnen"` (Teilmengen möglich, z. B. 3 → 1) → Übernahme in die Kasse zu tagesaktuellem Preis → Rest bleibt offen; Teilabrechnungen erscheinen in B35.
* **Weg dorthin:** B31 `"Abholung F5"` oder automatisch beim Aufruf eines Kunden mit offenen Vorablieferungen.
* **Belege:** A12 (02:20–02:34), A14 (04:01–04:38).

### B34: IXOS – „Heutige Aufgaben“ / IXOS Notes
* **Zweck:** Eingegangene App-Bestellungen nicht übersehen.
* **Inhalt:** Popup `"Heutige Aufgaben"` mit Aufgabe `"Bestellung: Mustermann, Max"`, Zuständigkeit (`"Berg Apotheke"`), Zeitstempel; Knopf `"Aufgaben öffnen"`; Detailansicht `"Notes"` mit `"F12 Ausführen"`; Ordner `"Aufgaben: Erledigt"`.
* **Eingaben → Verarbeitung → Ausgaben:** Bestellung aus der Kunden-App → automatische Aufgabe → `"Ausführen"` übergibt die Bestellung an die Kasse (B31) → Aufgabe nach „Erledigt“, Kunde erhält Push „liegt zur Abholung bereit“ (B63). Chat-Nachrichten aus der App landen ebenfalls in den Notes (A31 05:21).
* **Weg dorthin:** erscheint automatisch, wenn in B47 `"Bestellung beim Eintreffen erinnern"` für den Arbeitsplatz aktiv ist.
* **Belege:** A12 (00:53–01:35), A13 (01:06, 01:35–01:40).

### B35: IXOS – Faktura mit „Auftragsdetails“
* **Zweck:** Kaufmännische Belege verwalten.
* **Inhalt:** Reiter `"Aufträge"`, `"Lieferscheine"`, `"Rechnungen/Kredite"`, `"Mahnungen"`; Vorablieferungen blau mit rosa Hand-Symbol; Fenster `"Auftragsdetails"` mit Reitern `"Auftrag"`, `"Lieferschein"`, `"Rechnung"`, `"Zahlungsinfo"`; Bereich `"Diese Vorablieferungsposition wurde in folgenden Vorgängen abgerechnet:"` (Datum, Vorgangsart, Belegnummer, Menge).
* **Eingaben → Verarbeitung → Ausgaben:** Anzeige; Ausgabe: Nachweis, welche Teilmengen wann abgerechnet wurden.
* **Weg dorthin:** Modul Faktura (Pfad nicht gezeigt).
* **Belege:** A14 (03:03–03:29).

### B36: IXOS – Warenlogistik
* **Zweck:** Einkauf und Wareneingang.
* **Inhalt von oben nach unten:** Titel `"Warenlogistik"` mit Symbolen (Drucker, Paket, Hilfe); Reiter `"Merkzettel"`, `"Warenkorb"`, `"Bestellungen"`, `"Lieferungen"`, `"Retouren"`, `"Archiv"`; links Symbolleiste; Tabelle (Reiter `"Bestellungen"`: `"Name"`, `"Abruf"`, `"Bestellschluss"`, `"Tag"`, `"Anlagedatum"`, `"A-Art"`, `"Pos"`, `"Wert"`; Reiter `"Lieferungen"`: `"Name"`, `"Lieferdatum"`, `"Belegnummer"`, `"A-Art"`, `"Pos"`, `"Wert"`); Kasten `"Buchungen/Wertinformationen"` (`"Zeitpunkt"`, `"Mitarbeiter"`); F-Tasten `"F1 Details"`, `"F3 Neu"`, `"F4 Suchen"`, `"F5 Bearbeiten"`, `"F12 Wertbuchen"` bzw. `"F12 Waren-eingang"`, `"Strg+F7 Lieferung einlesen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Bestellung wählen → `"F12 Waren-eingang"` (B39); Lieferung wählen → `"F12 Wertbuchen"` (B40) oder `"F5 Bearbeiten"` (B37); `"F3 Neu"` → B38; MSV3-Barcode des Lieferscheins scannen → B38 vorausgefüllt. Nach dem Wertbuchen wandert der Vorgang von `"Lieferungen"` ins `"Archiv"` (mit Buchungs- und Belegdatum).
* **Weg dorthin:** B30 `"SORTIMENT"` → `"Warenlogistik"`.
* **Belege:** A21 (00:20–02:08), A22 (01:28–02:19, 04:30), A24 (06:38–07:39).

### B37: IXOS – Auftragsdetails Lieferung (Rabatte)
* **Zweck:** Rabatte aus der Rechnung erfassen.
* **Inhalt:** Kopf `"Warenlogistik > Lieferung"`; Artikelliste mit Kästchen links und Spalte `"Netto-EK"`; `"F10 Rabatt erfassen"` → Overlay `"Artikelspezifische Rabatte"` (Feld `"Rabatt"`, Kästchen `"Für alle gewählten Artikel übernehmen"`); `"F10 Auftrags-rabatt"` → grünes Overlay `"Rabatte Lieferung"`; `"F12 Wertbuchen"`.
* **Eingaben → Verarbeitung → Ausgaben:** markierte Artikel + Rabatt (z. B. 10 %) und/oder Auftragsrabatt (z. B. 25 %) → sofortige Verrechnung im `"Netto-EK"` → Wertbuchung (B40).
* **Weg dorthin:** B36 `"Lieferungen"` → Auftrag → `"F5 Bearbeiten"`.
* **Belege:** A21 (00:54–01:44).

### B38: IXOS – „Lieferscheindaten erfassen“
* **Zweck:** Lieferung ohne Bestellbezug anlegen.
* **Inhalt:** `"Lieferant"`; `"Erfassungsart"` (`"Einzelerfassung"`, `"Lieferavis gegenscannen"`, `"Mobiler Scanner"`); `"Nr."` mit Auswahlknopf `"..."`; `"Belegdaten"`: `"Belegnummer"`, `"Belegdatum"`, `"Lieferwert"`, `"Anzahl der Positionen"`, `"Anzahl der Packungen"`; `"F12 OK"`.
* **Eingaben → Verarbeitung → Ausgaben:** Kopfdaten von Hand, oder MSV3-Barcode (alles vorausgefüllt), oder Lieferschein vom Handgerät (Lieferant und Belegdaten füllen sich) → B39. IXOS verknüpft die Artikel im Hintergrund mit offenen Bestellungen desselben Lieferanten.
* **Weg dorthin:** B36 `"Lieferungen"` → `"F3 Neu"`, oder MSV3-Barcode scannen.
* **Belege:** A22 (01:03, 02:19–02:51, 04:30–04:49), A24 (07:39–07:59).

### B39: IXOS – „Wareneingang Artikel erfassen“
* **Zweck:** Ware gegen Lieferschein/Bestellung erfassen.
* **Inhalt von oben nach unten:** Kopf `"Warenlogistik"` / `"Wareneingang Artikel erfassen"`; Zeile `"Name"` (z. B. `"Großhandel 1"`), Erstell- und Buchungszeit, Bearbeiter, Wert (`"147,92"`); Tabelle `"Artikelbezeichnung"`, `"DAR"`, `"Einheit"`, `"NP"`, `"PZN"`, `"Offen"`, `"Menge"`, `"Nara"`, `"EK"`, `"Verfall"`; bei Lieferavis Status-Symbole je Zeile (grüner Haken `"vollständig erfasst"`, gelb teilweise (unsicher), rotes Minus `"noch nicht erfasst"`) und Filter-Kästchen darüber; Summen `"Lieferung"`, `"Menge"`, `"Positionen"`, `"Bestand"`, Netto/Steuer/Gesamt; Blöcke `"Abholungen"` (Kunde, Menge) und `"Terminbestellungen"`; F-Tasten `"F1 Speichern"`, `"Strg+F3 securPharm manuell"`, `"Strg+F4 Alle löschen"`, `"F11 Details"`, `"F12 Buchen"`, `"Strg+F7 Lieferung einlesen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Scan oder Eingabe (z. B. `"5/03821022"`) bzw. Einlesen vom Handgerät (Dialog mit `"Mobiler Scanner"`, Auswahl `"..."`, Mengen und Verfall werden übernommen) → Abgleich; bei prüfpflichtigen Packungen Echtheitsprüfung im Hintergrund, Verfall aus dem 2D-Code → `"F12 Buchen"` → Differenzliste `"Muss-Differenzen"` („keine Lieferung“, „zu wenig geliefert“) mit `"F6 Fehlmengen bearbeiten"` (auf anderen Lieferschein verschieben) → ggf. B41 → B40.
* **Weg dorthin:** B36 `"Bestellungen"` → Auftrag → `"F12 Waren-eingang"`, oder nach B38.
* **Belege:** A22 (01:44–05:37), A24 (06:42–07:18), A28 (01:03–02:04).

### B40: IXOS – „Wareneingang buchen“ / „Wareneingang wertbuchen“
* **Zweck:** Kaufmännischer Abschluss.
* **Inhalt:** `"Rechnungsnummer"`, `"Rechnungsdatum"` (Kalender), optional `"Gebühren"`, `"Skonto"`, `"Valuta"`; `"F12 Buchen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Rechnungsdaten (beim mobilen Wareneingang schon eingetragen) → Buchung → Bestand, Archiv-Eintrag in B36.
* **Weg dorthin:** B36 `"F12 Wertbuchen"` (ohne Rabatte direkt), B37 `"F12 Wertbuchen"`, B39 `"F12 Buchen"`, nach B41 `"F12 OK"`.
* **Belege:** A21 (00:43, 01:44–02:04), A22 (02:03, 03:57, 05:37), A24 (07:18–07:22, 08:20), A28 (03:03).

### B41: IXOS – „securPharm-Status anzeigen“
* **Zweck:** Bericht der Echtheitsprüfung vor dem Buchen.
* **Inhalt:** Kopf mit Zählern und Filtern: grüner Haken (z. B. `10`), gelbes Warnsymbol (`0`), rotes Kreuz (`3`), Summe (`13`); Tabelle wie B39 plus `"Seriennummer"`, `"Status"` (`"Zurückgerufen"`, `"Unbekannt"`, `"Abgabebereit"`); Tooltip beim roten Symbol (z. B. `"Die Packung wurde zurückgerufen"`); `"F12 OK"`.
* **Eingaben → Verarbeitung → Ausgaben:** Prüfergebnisse → gefilterte Liste → Bestätigung → B40. Tipp: nicht abgabebereite Packungen gleich aussortieren.
* **Weg dorthin:** öffnet sich beim Buchen in B39; Verhalten in B47: `"Immer, falls mind. ein Artikel verifikationspflichtig ist"` / `"Ja, falls Abfrage noch nicht abgeschlossen oder Verifikationsstatus negativ ist"` (Standard) / `"Nie"`.
* **Belege:** A28 (02:07–03:01, 03:34–04:02).

### B42: IXOS – „Manuell securPharm-Daten erfassen“
* **Inhalt:** Pflichtfelder `"PZN*"`, `"Produktcode*"`, `"Seriennummer*"`, `"Charge*"`, `"Verfalldatum*"` (`"MM/JJJJ*"`, `"TT"`).
* **Eingaben → Verarbeitung → Ausgaben:** Handeingabe der Codedaten → Prüfung wie bei Scan.
* **Weg dorthin:** B39 `"Strg+F3 securPharm manuell"`.
* **Belege:** A28 (01:47–01:57).

### B43: IXOS – „Packungsinformationen erfassen“ mit Quarantäne-Abfrage
* **Zweck:** Prüfpflichtige Packungen im Verkauf vor der Abgabe prüfen.
* **Inhalt:** Liste der Artikel mit Status am Matrixcode: grüner Haken `"Abgabebereit"`, rotes Ausrufezeichen `"nicht abgabebereit"`, gelbes Fragezeichen `"Packungsidentität noch nicht eindeutig festgestellt"`; Tooltip z. B. `"Prüfung nicht erfolgreich. ... Separieren Sie die Packung."`; `"Packungsinfo. entfernen F4"`; Dialog `"Möchten Sie die Packungsinformationen des Artikels nur entfernen oder zusätzlich die Packung... als Fälschungsverdachtsfall separieren (Quarantäne)?"` mit `"Entfernen und Quarantäne"`; `"Schließen & Zurück Esc"`.
* **Eingaben → Verarbeitung → Ausgaben:** Scan je Packung → Anfrage an den securPharm-Server → Status; bei Fehler Quarantäne-Buchung mit Bestandskorrektur, Ersatzpackung scannen → beim Abschluss der Kasse wird die Packung ausgebucht (Status `"Verkauft"` in B44).
* **Weg dorthin:** öffnet sich automatisch bei `"Total"` in B31, wenn Artikel ohne Code erfasst wurden.
* **Belege:** A27 (02:48–05:33).

### B44: IXOS – „securPharm-Verwaltung“
* **Zweck:** Verlauf und Nachweis aller Packungsprüfungen.
* **Inhalt:** Tabelle `"PZN"`, `"Artikelbezeichnung"`, `"Produktcode"`, `"Seriennummer"`, `"Ch.-B."`, `"Verfall"`, `"Status"` (`"Verkauft"`, `"Quarantäne"`, `"Abgabebereit"`); unten Reiter `"Protokoll"` mit Serverantwort (z. B. `"Die Packung wurde erfolgreich deaktiviert. Status: INACTIVE..."`).
* **Weg dorthin:** B30 `"SORTIMENT"` → `"securPharm-Verwaltung"`.
* **Belege:** A27 (06:52–07:19).

### B45: IXOS – Artikeldetails, Reiter „ABDA-Vertriebsinfo“
* **Inhalt:** Kasten `"Sonstiges"` mit `"Hochladedatum"`, `"Verfalldatum Pflichtbetrieb"`, `"Verifikationspflicht"` (Ja/Nein), `"securPharm-Pilot"` (Ja/Nein).
* **Eingaben → Verarbeitung → Ausgaben:** Artikelstammdaten steuern, ob die Prüfung (B43, B41) greift.
* **Weg dorthin:** Artikelverwaltung → Artikel (genauer Pfad nicht gezeigt).
* **Belege:** A27 (05:58–06:05).

### B46: IXOS – Firmenstamm
* **Zweck:** Stammdaten der Apotheke und Anbindungen.
* **Inhalt:** linke Reiter `"Stammdaten"` (Unterpunkte `"Finanzen"`, `"FiveRx Vorprüfung"`, `"securPharm"`), `"Logos"`, `"Öffnungszeiten"`, `"Anschriften"`, `"Kundendisplay"`, `"Kommunikation"`, `"MMR-Daten"`, `"DMS"` (unsicher). Bereich `"securPharm"`: `"Zertifikat"` mit Status-Symbol (rot mit Minus = nicht bereit, grün mit Haken = gültig; Tooltip `"Status der Validierung des Zertifikates"`), `"Benutzername"`, `"Ablaufdatum"`, `"Betriebsart"`, Kästchen `"Packungen verifizieren"`; Knopf `"Neues Zertifikat"` (F3) → Dialog `"N-Ident Zertifikat herunterladen"` (`"Benutzername"`, `"Passwort"`, `"Betriebsart"` = `"Produktion"`, `[?]`, `"OK"`/F12). Bereich `"Logos"`: `"Großes Logo für .Connect"`, `"Kleines Logo für .Connect"`, `"Großes Logo für App 'Meine Apotheke'"` (Dateidialog `"Bitte Bilddatei auswählen"`, `"F5 Auswählen"`, `"F1 Speichern"`).
* **Eingaben → Verarbeitung → Ausgaben:** Zugangsdaten aus dem externen N-Ident-Portal (ngda.de, `"Jetzt registrieren"`, 24 Monate gültig) → Zertifikat wird geladen, Felder füllen sich (z. B. Ablauf `"22.08.2020"`), Symbol wird grün; Haken `"Packungen verifizieren"` schaltet die Prüfung in Verkauf und Wareneingang scharf. Bild hochladen → erscheint als Apothekenbild in der Kunden-App.
* **Weg dorthin:** B30 `"SYSTEMPFLEGE"` → `"Firmenstamm"` (A25, A26) bzw. `"BÜRO"` → `"Firmenstamm"` (A13).
* **Belege:** A13 (02:55–03:20), A25 (01:19–01:30, 02:25–03:08), A26 (01:00–01:48). securPharm-Funktionen und mobile Scanner-Anbindung sind laut Video kostenpflichtige Zusatzfunktionen (A26 01:00–01:11, A24 08:44).

### B47: IXOS – Systemeinstellungen
* **Zweck:** Modulverhalten je Arbeitsplatz oder Apotheke einstellen.
* **Inhalt:** Symbolleiste der Bereiche `"Verkauf"`, `"Kooperation"`, `"Beratung"`, `"Sortiment"`, `"Büro"`, `"Systempflege"`, `"PT"`, `"AM-Herstellung"` (A31); Feld `"Gültigkeitsbereich"` (Arbeitsplatz, z. B. `"APL003"`). Gezeigte Seiten:
  * `"Kooperation"` → `"Notes"`: `"Bestellung beim Eintreffen erinnern"` (A13 01:29–01:40).
  * `"System pflegen"` → `"App Meine Apotheke"`: `"Lagerstatus anzeigen"`, `"Botenlieferung erlauben"` (beide anfangs aus; wirken sofort in der App) (A13 02:07–02:39).
  * `"Sortiment"` → `"Warenlogistik"` → Reiter `"Systemparameter"` → `"Wareneingang"`: `"securPharm-Statusfenster vor dem Buchen anzeigen"` (drei Werte, siehe B41) (A28 03:10–04:02).
  * `"Sortiment"` → `"Warenlogistik"` → Reiter `"Online-Anfrage/Bestellung"`: `"Hinweis-Icon (falls günstiger) anzeigen"` mit Schwellen (z. B. `"0,30 €"`, `"2,00 %"`) (A31 02:17–03:00).
  * `"Verkauf - Kasse"`: linke Reiter `"Allgemeines zum Abverkauf"`, `"Automatische Artikelsuchen"`, `"Bedienung"`, `"Druckmöglichkeiten"`, `"Erfassung von Artikeln"`, `"Hinweise/Abfragen"`, `"Hinweistexte"`, `"KS-System"`, `"Verkaufsverwaltung"`, `"Kassenabschluss"`; Parameter `"Automatischer Bondruck"` (`"Ja"`, `"Ja, falls Bonsumme ungleich 0"`); `"Autom. Kassenabschluss erstellen"` (mit Tooltip zur 15-Minuten-Regel) (A29 03:32–03:49, 08:05–08:08).
* **Eingaben → Verarbeitung → Ausgaben:** Schalter und Werte → geändertes Verhalten in Kasse, Wareneingang, Notes und Kunden-App.
* **Weg dorthin:** B30 `"SYSTEMPFLEGE"` → `"Systemeinstellungen"` bzw. `"System pflegen"`; in A31 über das Hauptmenü-Symbol unten links.
* **Belege:** A13, A28, A29, A31 wie oben.

### B48: IXOS – „GDNPD und Kassen-Nachschau“
* **Zweck:** Kassendaten für Prüfer ausgeben.
* **Inhalt:** linker Reiter `"Kassen-Nachschau"`; Option `"für Kassen-Nachschau"`; `"Zeitraum von..."`, `"bis einschließlich..."`; `"Verschlüsselung: Passwort"`; `"F12 Exportieren"` (unsicher); Titel bei aktiver TSE `"Datenexport für Kassen-Nachschau nach DSFinV-K"`.
* **Eingaben → Verarbeitung → Ausgaben:** Zeitraum + Passwort → verschlüsselte Exportdatei im Format `"DSFinV_K"` (automatisch nach TSE-Installation).
* **Weg dorthin:** B30 `"BÜRO"` → `"GDNPD und Kassen-Nachschau"`.
* **Belege:** A29 (04:40–04:58).

### B49: IXOS – „Auswahl Abschluss-/Summenbon“
* **Inhalt:** Liste mit `"Z-Bon erstellen"`; `"OK (F12)"`.
* **Eingaben → Verarbeitung → Ausgaben:** Auswahl → Z-Bon (Tagesabschluss); ein Schicht-Bon (`"S-Bon-Erstellung"`) erzeugt Z-Bons für alle registrierten Kassenplätze mit.
* **Weg dorthin:** an der Kasse (Pfad nicht gezeigt).
* **Belege:** A29 (07:04–07:53).

### B50: IXOS – Kassenbon mit TSE-Daten (Bon-Vorschau)
* **Inhalt:** Bereich `"TSE-Transaktionsdaten"` (Start, Ende, Signaturzähler), optional `"2D-Code"`; im Fehlerfall `"- Keine TSE konfiguriert -"` oder `"- TSE nicht erreichbar -"`.
* **Eingaben → Verarbeitung → Ausgaben:** jeder Kassiervorgang, auch abgebrochene, wird als Transaktion signiert → Beleg (gedruckt oder elektronisch). Tipps gegen Abbruch-Transaktionen: Preisauskunft in der `"Artikelverwaltung"`, Rezeptprüfung in `"Rezeptmanagement Profi"`, in der `"Verkaufsverwaltung"` nur bei echter Änderung `"F5 Bearbeiten"`.
* **Weg dorthin:** Verkaufsabschluss in B31.
* **Belege:** A29 (01:58–02:17, 05:36–07:03).

### B51: IXOS – IXOS Assistent (nur mündlich beschrieben)
* **Zweck:** Hilfe zur Software ohne Programmwechsel.
* **Inhalt (laut Gespräch):** Knopf `"IXOS Assistent"` unten rechts; Chatfenster; Antwort bleibt rechts eingeblendet, links läuft die Kasse weiter.
* **Eingaben → Verarbeitung → Ausgaben:** Frage (Beispiel „Wie geht PDL Blutdruck?“) → KI sucht in Online-Hilfe und gelösten Supportfällen → Kurzanleitung in ca. 5 Sekunden; reicht sie nicht, Weiterleitung an den Support („digitaler Support“/„e-Call Support“); gelöste Fälle fließen am Folgetag in die Wissensbasis.
* **Weg dorthin:** Knopf unten rechts im Hauptfenster.
* **Belege:** A11 (01:04–04:30). Kein Bildschirm im Video.

### B52: IXOS – „Datenübernahme Fremdsystem“
* **Inhalt:** Liste der Altsysteme (z. B. `"PROKAS"`, `"JUMP"`, `"ASYS"`, `"WINAPOSQL_POS"`), Knopf `"Übernahme starten"`.
* **Eingaben → Verarbeitung → Ausgaben:** Altsystem wählen → Datenübernahme, vom Hersteller vor der Auslieferung durchgeführt.
* **Weg dorthin:** nur in der Geschäftsstelle des Herstellers gezeigt.
* **Belege:** A32 (01:07). A37 (01:20) beschreibt dieselbe Vorab-Migration ohne lesbaren Bildschirm.

### B53: IXOS – Kundenanzeige
* **Inhalt von oben nach unten:** `"Herzlich Willkommen"`; `"Ihre Apotheke online - Hier erhältlich!"` mit QR-Code und Smartphone-Grafik; Symbole App Store und Google Play.
* **Eingaben → Verarbeitung → Ausgaben:** keine; wirbt für die Kunden-App.
* **Weg dorthin:** separater Kundenmonitor an der Kasse.
* **Belege:** A37 (03:05–03:08).

### B54: IXOS – DMS (nur Animation)
* **Inhalt:** Suchzeile; farbige Reiter/Schlagworte am Dokumentrand.
* **Eingaben → Verarbeitung → Ausgaben:** Scan oder Ablage aus IXOS, elektronische Lieferscheine vom Lieferanten → verschlüsselt in „deutsche Cloud“, revisionssicher, bis 30 Jahre → Suche (z. B. `"Rechnung"` + `"August"`) → Dokument; Freigabe an Steuerberater.
* **Weg dorthin:** nicht gezeigt.
* **Belege:** A33 (00:31–02:07). Kein echter Bildschirm.

### B55: PT Mobiler Wareneingang – Startseite Handgerät
* **Inhalt von oben nach unten:** Statuszeile: Menüsymbol, `"Verbindung aktiv"` (oder `"Offline"`), `"GID:007"`, WLAN, Akku `"100%"`, Uhrzeit, Version `"1.0.1.5"`; Logo `"P PHARMATECHNIK"`; Knöpfe `"Mobiler Wareneingang >"` und `"Jahresinventur >"`.
* **Weg dorthin:** App-Start auf dem Handscanner (Xplore DT4100, Android).
* **Belege:** A23 (01:37, 03:17), A24 (00:29–00:35).

### B56: PT Mobiler Wareneingang – Einstellungen
* **Inhalt:** Seitenmenü `"Startseite"`, `"Einstellungen"`, `"Zuletzt erfasst"` (A24) bzw. `"Einstellungen"`, `"Fernwartung"` (A23); Liste `"Host-Konfiguration"`, `"Geräte-ID"`, `"WLAN-Konfiguration"`, `"Verbindungsstatus"`, `"App(s) verwalten"`, `"Techniker-Bereich"`, erledigte Punkte mit grünem Haken. Unterseiten: WLAN-Liste (z. B. `"PTMOBWARENAPP"`), `"Passwort"`, `"Passwort anzeigen"`, `"Lock single network"` (dt. nur dieses Netz), `"Verbinden"`; `"Automatisch bestimmen"` oder `"Host (IP oder Name)"`, Disketten-Symbol, Meldung „Der Host... wurde erfolgreich gespeichert“; Feld `"Geräte-ID"` mit Zifferntastatur.
* **Eingaben → Verarbeitung → Ausgaben:** WLAN-Schlüssel, Server-Adresse (automatisch oder von Hand), Geräte-Nummer → Verbindung zur Warenwirtschaft, grüne Haken. Mindestens zwei Balken WLAN nötig.
* **Weg dorthin:** Menüsymbol oben links → `"Einstellungen"`.
* **Belege:** A23 (03:17–05:58), A24 (05:06–05:13).

### B57: PT Mobiler Wareneingang – „Verbindungsstatus“ und Fernwartung
* **Inhalt:** WLAN aktiviert, Host-IP, Host-Port (8080), SSID, Signal (`"ausreichender Empfang (3/5)"`); Fehlerfall rot `"Verbindung: inaktiv"`, `"Fehler: NetworkError: 99"` mit Liste von fünf möglichen Ursachen; `"Fernwartungsassistent"` mit Seriennummer und Zugangscode (z. B. `"8014"`).
* **Eingaben → Verarbeitung → Ausgaben:** Diagnose der Verbindung; Code für Support-Fernzugriff.
* **Weg dorthin:** Einstellungen → `"Verbindungsstatus"`; Seitenmenü → `"Fernwartung"`.
* **Belege:** A23 (06:43–07:31).

### B58: PT Mobiler Wareneingang – Lieferschein anlegen und Lieferant zuordnen
* **Inhalt:** Ladebild `"PT Wareneingang"`; Kachel `"Wareneingang"`; Knopf `"Scan Lieferschein-Nr."`, Feld `"Lieferschein"`, `"Anlegen"`; Liste der Lieferanten mit offenen Bestellungen, Filterfeld `"Lieferant"`, `"Zuordnen"`; Liste `"In Bearbeitung"` für offene Lieferscheine.
* **Eingaben → Verarbeitung → Ausgaben:** Lieferschein-Nummer (Scan oder Hand) + Lieferant → neuer Lieferschein-Entwurf auf dem Gerät → B59.
* **Weg dorthin:** B55 `"Mobiler Wareneingang >"` → `"Wareneingang"`.
* **Belege:** A24 (00:40–01:25, 03:43).

### B59: PT Mobiler Wareneingang – Artikel erfassen
* **Inhalt:** Knopf `"Scan nächste Packung"`; Raster für Verfalldatum (oben Monat 1–12, unten Jahr; blaue Schrift = relatives Verfalldatum), Haken `"✓"`, `"X"` mit Abfrage `"Möchten Sie diesen Artikel ohne Verfalldatum speichern?"`; Feld `"Menge"`; Zahlenfeld für PZN/EAN mit `"Enter"`; Feld `"Abholungen (1)"` (Wischen zeigt Kunde und Menge); beim Herunterscrollen Lagerort, Status, Bestand, Hinweis (z. B. `"Trocken lagern!"`).
* **Eingaben → Verarbeitung → Ausgaben:** Scan + Verfall + Menge → Position im Entwurf; Hinweis auf wartende Kundenbestellung.
* **Weg dorthin:** nach B58.
* **Belege:** A24 (01:30–02:57).

### B60: PT Mobiler Wareneingang – Lieferscheinbearbeitung
* **Inhalt:** `"Erfasste Artikel: 3"`, `"Erfasste Packungen: 5"`; `"Erfasste Artikel"` (Liste, Löschen per Wischen); Bearbeiten, Zurücksetzen, Löschen des Lieferscheins; `"Lieferschein abschließen"` mit Abfrage `"Möchten Sie diesen Lieferschein wirklich abschließen?..."` (`"Ja"`) und Meldung `"Die Lieferschein-Erfassung wurde erfolgreich abgeschlossen. Zur weiteren Verarbeitung wechseln Sie bitte in die Warenwirtschaft!"`.
* **Eingaben → Verarbeitung → Ausgaben:** Abschluss → Lieferschein liegt für die Warenwirtschaft bereit (Einlesen in B39 oder B38 mit Erfassungsart `"Mobiler Scanner"`).
* **Weg dorthin:** in B59 Pfeil `"Zurück"`.
* **Belege:** A24 (03:03–05:35).

### B61: Meine Apotheke (App, 2018) – Artikelsuche / Produktdetail
* **Inhalt von oben nach unten:** Kopf `"<"`, `"≡"`, Haus-Symbol, Lupe, Warenkorb mit Summe (z. B. `"18,45 €"`); Suchfeld `"Medikament / PZN / Symptom"` mit Mikrofon; Produkt `"ASPIRIN PLUS C 40St"`, `"BAYER SELBSTMED"`, `"EUR 10,45 Sonderpreis"`, `"Verfügbar"`; `"Menge"` mit `"-"`, `"1"`, `"+"`; aufklappbar `"Wichtige Informationen"`, `"Zusammensetzung"`; `"In den Warenkorb"`.
* **Eingaben → Verarbeitung → Ausgaben:** Suche → Artikel; Lagerstatus nur, wenn in B47 `"Lagerstatus anzeigen"` aktiv.
* **Belege:** A12 (00:41–00:44), A13 (00:53–00:56, 02:31).

### B62: Meine Apotheke (App, 2018) – Warenkorb
* **Inhalt:** Warenkorbsumme (z. B. 10,45 €), Option `"Botendienst"` (Ja/Nein, nur wenn erlaubt), grüner Knopf `"Bestellung senden"`, Popup „Vielen Dank für Ihre Bestellung...“ mit `"OK"`.
* **Eingaben → Verarbeitung → Ausgaben:** Bestellung → Aufgabe in IXOS (B34); bezahlt wird bei Abholung.
* **Belege:** A12 (00:46–00:47), A13 (02:39).

### B63: Meine Apotheke (App, 2018) – „Meine offenen Bestellungen“
* **Inhalt:** grüner Punkt `"Status: Ihre Bestellung liegt zur Abholung bereit."`; Liste `"Historie meiner Bestellungen"` (z. B. `"04. Okt. 2018"`).
* **Eingaben → Verarbeitung → Ausgaben:** Statuswechsel aus IXOS → Anzeige und Push-Nachricht.
* **Belege:** A12 (01:38).

### B64: Meine Apotheke (App, 2022) – Startseite
* **Inhalt von oben nach unten:** `"Willkommen, Herr Arnold"`; Suche `"Suchbegriff, PZN oder Name..."` mit Kamera (Barcode) und Lupe; Kacheln `"Rezept einlösen"`, `"Neue Bestellung"`, `"Mein Einnahmeplan"`; `"Wir sind für Sie da"` mit Logo, `"Aktuell geöffnet"`, `"Details >"`; Tab-Leiste `"Apotheke"`, `"Shop"`, `"Rezept"`, `"Konto"`, `"Warenkorb"`.
* **Weg dorthin:** App-Start.
* **Belege:** A31 (04:45).

### B65: Meine Apotheke (App, 2022) – „REZEPTE EINLÖSEN & VERWALTEN“
* **Inhalt:** `"E-Rezept scannen"`, `"Rezept fotografieren"`; Bereich `"Im Warenkorb"` mit Rezeptpositionen (z. B. `"LERCANIDIPIN Omniapharma 10 mg Filmtabletten"`) und Verfügbarkeit.
* **Eingaben → Verarbeitung → Ausgaben:** Scan des E-Rezept-Codes → automatisch ausgelesen → Positionen im Warenkorb (2 Tipps).
* **Weg dorthin:** B64 `"Rezept einlösen"`.
* **Belege:** A31 (04:59–05:00).

### B66: Meine Apotheke (App, 2022) – „MEIN BEREICH & VERWALTEN“
* **Inhalt:** `"MEIN POSTFACH"` (chronologisch, z. B. `"Bestellung Nr. 59347651"`, `"Kassenbon 161879..."`); `"Mein Konto"`; `"Apotheke"` (Nachricht, Anruf, Route); `"Rechtliches"`. Aus einer Bestellung heraus Chat mit der Apotheke.
* **Eingaben → Verarbeitung → Ausgaben:** Chat-Nachricht → IXOS Notes (B34). Ausgaben: Bestellungen und Kassenbons als Dokumente.
* **Belege:** A31 (05:12–05:21).

### B67: Meine Apotheke (Web) – „MEIN BEREICH“
* **Inhalt:** Kopf: Logo, `"MEIN BEREICH"`, `"SHOP"`, `"REZEPT EINLÖSEN"`; rechts `"Postfach"`, Benutzername, `"Warenkorb"`, `"Abmelden"`; Reiter `"Alle"`, `"Mitteilungen"`, `"Dokumente"`; Bestellstatus (z. B. `"Abholbereit im Abholterminal"`, `"Bereitgestellt am..."`) und Gesamtbetrag.
* **Belege:** A31 (05:34–05:46).

### B68: PHARMATECHNIK Website – Formular „Jetzt TSE-Paket sichern:“
* **Inhalt:** `"Anrede"`, `"Vorname*"`, `"Nachname*"`, `"E-Mail-Adresse*"`, `"Apothekenname*"`, `"PLZ"`, `"Ort*"`, `"Telefonnummer*"` (unsicher), `"Kundennummer*"` (unsicher), Datenschutz-Kästchen, roter Knopf `"Senden"`.
* **Eingaben → Verarbeitung → Ausgaben:** Kontaktdaten → Bestellung des TSE-Zusatzgeräts (Fremd-TSE ist nicht anschließbar, 02:50).
* **Belege:** A29 (01:34).

### B69: awintaONE – Startseite
* **Inhalt:** linke Leiste: Apothekenname (`"Antonius Apotheke"`), Bild und Name des Benutzers (`"Ralf Zander"`, vor Anmeldung `"Gast"`), Symbole Sprechblase (unsicher), Zahnrad, `"i"`; Suchfeld; Menü `"Abverkauf"`, `"Artikelinformation"`, `"Warenkreislauf"`, `"Verwaltung"`, `"Geschäftsverbindungen"`, `"Fakturierung"`, `"Kassennachschau"`, `"Zentralmodule"`. Mitte `"Zuletzt verwendet"` (Kacheln z. B. `"Artikelinformation"`, `"Automatisierung..."`, `"Kassennachschau"`, `"Abverkauf"`). Rechts `"Neuigkeiten"` (Datum + Text, z. B. `"POS-Update..."`).
* **Eingaben → Verarbeitung → Ausgaben:** Suchbegriff (z. B. `"simvast"`) → Trefferliste beim Tippen → Detailkarte `"Artikelinformation"` (Preise, Bestände). Finger auf USB-Leser → Benutzerwechsel von `"Gast"` zu Mitarbeiter.
* **Weg dorthin:** Programmstart.
* **Belege:** A40 (00:35, 01:28–01:30, 01:52, 02:03). A39 zeigt nur Entwürfe (`"ENTWURF"`) und das Schichtenbild `"ONE DB"`, `"ONE App Server"`, `"ONE Service"`, `"ONE Client"` (01:55).

### B70: aHelp – Hilfe-Fenster
* **Inhalt:** roter Knopf `"aHelp®"`; weißes Eingabefenster mit rotem `"X"`; Antwortbereich `"Antwort von aHelp®"` (mit `"§"`-Zeichen); in awintaONE links drei Stufen `"1 Kategorie auswählen"`, `"2 Suchbegriff eingeben"`, `"3 Mögliche Lösungen"` (z. B. `"Bildschirmkasse - Belege für Bareinlage..."`).
* **Eingaben → Verarbeitung → Ausgaben:** Frage (z. B. `"Aktuelles BTM?"`) → Online-Wissensbasis (täglich gespeist aus Mitarbeitern, Live-Chat, Hotline) → Antwort bzw. Lösungswege.
* **Weg dorthin:** Knopf am Bildschirmrand.
* **Belege:** A40 (01:56), A41 (00:24–01:03).

### B71: callmyApo – Rezept fotografieren
* **Inhalt:** Bereich `"MÖCHTEN SIE... BESTELLEN?"` mit Kamera-Symbol; Kamerabild mit Auslöser und `"abbrechen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Foto des Papierrezepts → Übermittlung an die gewählte Apotheke (Bestätigung nicht gezeigt).
* **Belege:** A40 (01:15–01:16).

### B72: callmyApo – „EINSTELLUNGEN“
* **Inhalt:** `"EXTRA-SCHUTZ"`, `"callmyApo App Login"`, `"Über callmyApo"`, `"Datenschutz"`.
* **Belege:** A40 (01:18).

### B73: Salonized (2018) – Dashboard
* **Inhalt von oben nach unten:** Kopf: Logo `"salonized"`, Suche, Benachrichtigungen, Profil. Linke Leiste mit Gruppen `"ALGEMEEN"` (dt. Allgemein: `"Dashboard"`, `"Kassa"` = Kasse), `"BEDRIJF"` (Unternehmen: `"Klanten"` = Kunden, `"Facturen"` = Rechnungen, `"Producten"`, `"Diensten"` = Dienstleistungen), `"INSTELLINGEN"` (Einstellungen: `"Agenda & afspraken"`, `"Online afspraken maken"`, `"Bedrijfsgegevens"`, `"Medewerkers"`, `"Rooster"`, `"Klanten & marketing"`, `"Kassa & facturatie"`, `"Integraties"`), `"VERKOOP"` (Verkauf), `"Feedback"`. Widgets: `"Abonnement"` mit `"Sponsor een salon"`; `"Facturen"` mit `"Er zijn nog geen facturen"` (Es gibt noch keine Rechnungen); `"SMS credits"` `"0"` mit `"Credits opwaarderen"` (Guthaben aufladen); Kennzahlen `"Aantal klanten"` `"10"`, `"Aantal facturen"` `"31"`, `"Aantal afspraken"` `"39"`; Banner `"Nodig een collega uit voor Salonized en ontvang €25!"` (Kollegen einladen, 25 € erhalten).
* **Eingaben → Verarbeitung → Ausgaben:** Ausgabe: Zählerstände Kunden, Rechnungen, Termine.
* **Unterschiede:** Neuere Fassung (2022, F03–F06) hat stattdessen eine schmale Symbolleiste: `"S"`-Logo, `"Agenda"`, `"Klanten"`, `"Kassa"`, `"Marketing"`, `"Rapporten"` (Berichte, unsicher), `"Instellingen"`; F05 zeigt zusätzlich `"Berichten"` (Nachrichten) mit Zähler, Stern (Bewertungen, unsicher) und Hilfe-Symbol.
* **Weg dorthin:** Anmeldung (nicht gezeigt).
* **Belege:** F01 (00:09); neuere Leiste F03 (00:11), F04 (00:14), F05 (00:12), F06 (00:33).

### B74: Salonized – „Rooster“ (Dienstplan)
* **Inhalt:** Datumsfeld oben rechts; oberste Zeile Salon-Öffnungszeiten (`"Jennifers nails"`); darunter je Mitarbeiter eine Zeile (`"Celine"`, `"Charissa"`, `"Iris"`, `"Jennifer"`, `"Liliane"`); grau schraffiert = übernimmt Salonzeiten; grüner Block = eigene Zeit (z. B. `"10:00 - 18:00"`).
* **Eingaben → Verarbeitung → Ausgaben:** Klick auf Tag → B75 → Ergebnis wirkt in Agenda (buchbar weiß, nicht buchbar grau) und im Online-Buchungsformular (nur diese Zeiten frei).
* **Weg dorthin:** Menü `"INSTELLINGEN"` → `"Rooster"`; in neuer Fassung `"Instellingen"` → `"Bedrijf"` → `"Rooster"`.
* **Belege:** F01 (00:11–01:48), F06 (00:36).

### B75: Salonized – Pop-up „Beheer dagrooster“ (Tagesplan verwalten)
* **Inhalt:** Zeitfelder (vorbelegt `"10:00"`–`"18:00"`); grünes `"+"` für weiteren Zeitabschnitt; `"Herhaal"` (Wiederholen) mit `"uitgeschakeld"` (aus), `"wekelijks"` (wöchentlich), `"tweewekelijks"` (zweiwöchentlich); `"Einde herhaling"` (Ende der Wiederholung, Standard `"geen"` = keins); grüner Knopf `"Opslaan"` (Speichern).
* **Eingaben → Verarbeitung → Ausgaben:** Zeiten, Wiederholung, Enddatum; zwei Abschnitte (z. B. 10:00–12:30 und 13:00–18:00) → Lücke = Pause → grüner Block in B74, Erfolgssymbol (Daumen hoch).
* **Weg dorthin:** Klick auf graues Feld in B74.
* **Belege:** F01 (00:43–01:33).

### B76: Salonized – „Agenda“ (Kalender)
* **Inhalt:** `"Agenda"`, `"Vandaag"` (Heute), Pfeile, Zeitraum (z. B. `"28 mrt. - 3 apr. 2022"`); Dropdowns `"Week"`, `"Medewerkers"` (Mitarbeiter), `"Toon alles"` (Alle anzeigen), Standort (`"Demo NL"`); `"Zoeken"` (Suchen); blauer Knopf `"+ Afspraak toevoegen"` (+ Termin hinzufügen); Wochenraster mit farbigen Terminen (z. B. `"Anti-aging massage"`, `"Walk-in Baard trimmen"`, `"Aroma Therapie"`); rechts Spalte `"Wachtlijst"` (Warteliste).
* **Eingaben → Verarbeitung → Ausgaben:** Termine anlegen oder verschieben; aus der Warteliste kommend Anweisung `"Klik op een tijd of sleep een afspraak om een afspraak te maken voor Frankie (Annuleer)"` (Klicke auf eine Zeit oder ziehe einen Termin, um einen Termin für Frankie zu machen; Abbrechen).
* **Weg dorthin:** Menü `"Agenda"`.
* **Belege:** F01 (01:38), F03 (00:41), F05 (00:12), F06 (00:33).

### B77: Salonized – Marketing „Overzicht“ (Übersicht)
* **Zweck:** Bericht über die Wirkung der Marketing-Werkzeuge.
* **Inhalt von oben nach unten:** Reiter `"Overzicht"`, `"Wachtlijst"`, `"Korting"` (Rabatt), `"E-mail"`, `"Filters"`; Banner `"Welkom bij de Premium Marketing omgeving!"` (Willkommen in der Premium-Marketing-Umgebung) mit `"Demonstratie"` und `"Zet aan"` (Einschalten); Zeitfilter `"Deze week"`, `"Deze maand"` (Standard), `"Dit jaar"`; `"Marketing in cijfers"` (Marketing in Zahlen): `"Online boekingen"` mit `"395 Online boekingen totaal"`, Ringe `"1% Geboekt met korting"`, `"100% 5 online kortingscodes"`, `"0% Last-minute kortingen"` (F04 zusätzlich `"Niet-tijdige annuleringen"` = verspätete Absagen); `"Uitnodiging nieuwe afspraak"` mit `"53 E-mails verzonden"`, `"81% 43 e-mails geopend"`, `"8% 4 geklikt op knop"`, `"42% 22 afspraken gemaakt"`; `"Wachtlijst registraties"` `"21 registraties"`; `"Marketing campagnes"` (z. B. `"Nieuwsbrieven verstuurd"`, Öffnungsraten); rechts `"Tips voor doelgerichte marketing"` mit `"Maak en verstuur aantrekkelijke nieuwsbrieven"`, `"Stuur automatische herinneringen voor het maken van een nieuwe afspraak"`, `"Maak klantsegmenten om specifieke doelgroepen te bereiken"`, `"Vul lege plekken op met last-minute kortingen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Zeitraum → Kennzahlen aus Online-Buchungen, Rabatten, Mails, Warteliste.
* **Weg dorthin:** Menü `"Marketing"` (Megafon).
* **Belege:** F03 (00:11–00:25), F04 (00:14). Bereich gehört zum `"PRO plan"`; Hinweis `"Test de Marketing Omgeving 14 dagen gratis"` (14 Tage gratis testen) (F03 00:08, 01:20).

### B78: Salonized – Marketing „Wachtlijst“
* **Inhalt:** Tabelle wartender Kunden; je Zeile `"..."` mit `"Afspraak toevoegen"` (Termin hinzufügen).
* **Eingaben → Verarbeitung → Ausgaben:** Kunde wählen → Sprung in B76 mit Platzierungsanweisung → Termin.
* **Weg dorthin:** B77 Reiter `"Wachtlijst"`.
* **Belege:** F03 (00:34–00:41).

### B79: Salonized – Marketing „E-mail“, Einstellungen „Uitnodiging nieuwe afspraak“
* **Inhalt:** Punkt `"Uitnodiging nieuwe afspraak"` mit `"Instellingen"`; links Schalter `"Ingeschakeld"` (Eingeschaltet), Inhalt, Versandzeitpunkt, Empfängerkreis; rechts Live-Vorschau; blauer Knopf `"Opslaan"`.
* **Eingaben → Verarbeitung → Ausgaben:** Einschalten + Regeln → automatische Einladung zu neuem Termin → Zahlen in B77.
* **Weg dorthin:** B77 Reiter `"E-mail"` → `"Instellingen"`.
* **Belege:** F03 (00:59–01:09).

### B80: Salonized – Marketing „Filters“ (Segmentliste)
* **Inhalt:** blauer Knopf `"Filter een segment"`; Tabelle `"NAAM"` (Name), `"GEBRUIKTE FILTERS"` (Zahl der Bedingungen); je Zeile `"..."` mit `"E-mailen"`.
* **Eingaben → Verarbeitung → Ausgaben:** Segment wählen → `"E-mailen"` → B84 mit dieser Empfängergruppe.
* **Weg dorthin:** B77 Reiter `"Filters"`.
* **Belege:** F03 (01:12), F04 (00:19, 00:36–01:03).

### B81: Salonized – Pop-up „Filter een segment“
* **Inhalt:** Feld `"NAAM*"`; `"+Filter toevoegen"` (+ Filter hinzufügen) mit Kriterien u. a. `"Diensten"` (Dienstleistungen), `"Geslacht"` (Geschlecht), `"Leeftijd"` (Alter), `"Laatste afspraak"` (Letzter Termin), daneben laut Auswertung Geburtstage, Treuepunkte, Umsatz, No-Shows, Produkte; Unterfenster `"Filter op: diensten"` mit `"CATEGORIE"` und `"DIENSTEN"`, `"OK"`, `"Toevoegen"`; Schieberegler Alter (z. B. `"13 tot 24"`); `"Selecteer aantal dagen"` (Zahl der Tage, z. B. `"42"`); `"Opslaan"`.
* **Eingaben → Verarbeitung → Ausgaben:** Name + verknüpfte Bedingungen (UND) → gespeichertes Segment in B80.
* **Weg dorthin:** B80 `"Filter een segment"`.
* **Belege:** F03 (01:14–01:17), F04 (00:22–00:59).

### B82: Salonized – „Klanten“ (Kundenliste mit Filtern)
* **Inhalt:** `"Resultaat: 106"`; grüner Knopf `"+ Filter toevoegen"`; Pop-ups `"Filter op: laatste afspraak"` (`"Selecteer aantal dagen"`, Feld vor `"dag(en) geleden"`) und `"Filter op: geslacht"` (`"Vrouw"`), jeweils `"Toevoegen"`; aktive Filter als graue Knöpfe (z. B. `"Geslacht: Vrouw"`), `"Verwijder filters"` (Filter löschen); blauer Knopf `"Verstuur bericht"` (Nachricht senden).
* **Eingaben → Verarbeitung → Ausgaben:** Bedingungen (z. B. letzter Termin vor 60 Tagen, Frau) → Liste schrumpft sofort → Weitergabe der Gruppe an B83/B84. Laut Sprecher auch zum Herunterladen einer Kundenliste nutzbar (00:13).
* **Weg dorthin:** Menü `"Klanten"`.
* **Belege:** F05 (00:13–00:50).

### B83: Salonized – Overlay „Bericht“
* **Inhalt:** Frage `"Wat voor type bericht wil je versturen?"` (Welche Art Nachricht willst du senden?); Knopf `"Nieuwsbrief ontwerpen"` (Newsletter entwerfen).
* **Weg dorthin:** B82 `"Verstuur bericht"`.
* **Belege:** F05 (00:52–00:54).

### B84: Salonized – E-Mail-/Newsletter-Editor
* **Inhalt:** links Einstellungen: `"Wie ontvangt het"` (Wer erhält es) mit `"Filter klantenbestand"` (Kundenbestand filtern) aktiv, Schalter `"Afbeelding"` (Bild) mit Upload, Feld Titel (z. B. `"Korting op Mannen Knippen"` = Rabatt auf Herrenschnitt); unten links Empfängerzahl (z. B. `"3 klanten ontvangen deze e-mail"` = 3 Kunden erhalten diese Mail; `"0 klanten…"` im leeren Demokonto); rechts Vorschau `"ZO GAAT JOUW E-MAIL ERUIT ZIEN"` (So wird deine Mail aussehen).
* **Eingaben → Verarbeitung → Ausgaben:** Empfängergruppe aus B82 oder B80 + Bild + Text → Vorschau und Empfängerzahl vor dem Versand. Versand selbst nicht gezeigt.
* **Weg dorthin:** B83 `"Nieuwsbrief ontwerpen"` oder B80 `"..."` → `"E-mailen"`.
* **Belege:** F04 (01:04–01:12), F05 (00:56–00:57).

### B85: Salonized – Instellingen „Communicatie“ (Kommunikation)
* **Inhalt:** zweite Menüspalte der Einstellungen: `"Algemeen"` (`"Algemene instellingen"`, `"Data exporteren"` = Daten exportieren, `"Medewerkersaccounts"`), `"Bedrijf"` (`"Bedrijfsinformatie"`, `"Afwezigheden"` = Abwesenheiten, `"Communicatie"`, `"Medewerkers"`, `"Ruimtes en apparaten"` = Räume und Geräte, `"Rooster"`), `"Agenda"` (`"Agenda en afspraak instellingen"`, `"Diensten"`, `"Producten"`), `"Klanten"` (`"Instellingen"`, `"Formulieren"`), `"Verkoop"` (`"Facturen"`, `"BTW tarieven"` = Umsatzsteuersätze, `"Spaarpunten"` = Treuepunkte). Mitte: Vorlagenliste (z. B. `"Afspraakbevestiging"` = Terminbestätigung, `"Afspraakherinnering"` = Terminerinnerung, `"Digitale factuur"`, `"Feedbackverzoek"`, ganz unten `"Email onderschrift"` = Mail-Signatur). Rechts Texteditor (Betreff, Text), grüner Knopf `"Opslaan"`, darunter `"BESCHIKBARE VARIABELEN"` (Verfügbare Platzhalter, z. B. `{first_name}`, `{company_social}`).
* **Eingaben → Verarbeitung → Ausgaben:** Text + Platzhalter → automatische Mails werden je Kunde/Termin befüllt; Signatur hängt unter jede Mail. `"Digitale factuur"` und `"Feedbackverzoek"` haben festes Layout (`"vaste opmaak"`). Kein automatisches Speichern.
* **Weg dorthin:** Menü `"Instellingen"` → `"Bedrijf"` → `"Communicatie"`.
* **Belege:** F06 (00:13–01:48).

### B86: Salonized – Instellingen „Bedrijfsinformatie“ (Unternehmensinformationen)
* **Inhalt:** `"LOGO"` mit `"Uploaden"`/`"Verwijderen"` (Löschen); `"POSTCODE"`, `"STAD"`, `"ADRES"`, `"KVK-NUMMER"` (Handelsregister), `"BTW-NUMMER"` (USt-ID); `"KOPPEL SOCIALE MEDIA"` (Facebook, Twitter, Instagram).
* **Eingaben → Verarbeitung → Ausgaben:** Firmendaten und Social-Media-Namen → über `{company_social}` als Symbole in den Mails.
* **Weg dorthin:** `"Instellingen"` → `"Bedrijfsinformatie"`.
* **Belege:** F06 (01:34–01:43).

### B87: Salonized Buchungs-Widget – „Choose services“
* **Zweck:** Online-Buchung durch Endkunden, Schritt 1.
* **Inhalt:** Kopf mit Flagge (Sprachwahl), `"Choose services"` (Leistungen wählen), `"X"`; Kategorien `"Coupes"`, `"Barbe"`, `"Coupe de cheveux"`; Leistungen mit Dauer und Preis (z. B. `"Coupe de cheveux"` 60 minutes, €30.00; `"Taille de Barbe"` 30 minutes, €20.00), rotes Häkchen bei Auswahl; Fuß `"Total €30,00"`, roter Knopf `"Choose time"`.
* **Eingaben → Verarbeitung → Ausgaben:** Leistungen → Summe, Dauer → B88.
* **Weg dorthin:** schwebender roter Knopf `"Book appointment"` (Termin buchen) auf der Salon-Website (Demo „Young Barbershop“).
* **Belege:** F07 (00:12–00:13), F03 (00:46, Smartphone: `"Nail Art"` 50,00 €).

### B88: Salonized Buchungs-Widget – Mitarbeiter und „Choose appointment“
* **Inhalt:** Mitarbeiterwahl (z. B. Iris); `"Choose appointment"` (Termin wählen) mit Tagesleiste; `"Available times on Friday, Nov 21"` (Freie Zeiten am Freitag, 21. Nov.) mit Zeitraster; bei Rabatt lila Banner `"-20% korting voor boekingen binnen 3 dagen"` (-20 % für Buchungen innerhalb von 3 Tagen).
* **Eingaben → Verarbeitung → Ausgaben:** Mitarbeiter + Tag → freie Zeiten aus Dienstplan (B74) und Agenda → Auswahl → B89; Last-Minute-Rabatt wird angezeigt.
* **Weg dorthin:** B87 `"Choose time"`.
* **Belege:** F07 (01:24), F03 (00:50–00:54), F01 (01:48, Vorschau aus dem Profilmenü `"Promotie"`).

### B89: Salonized Buchungs-Widget – „Your details“
* **Inhalt:** `"*Required"` (Pflichtfeld); `"First name"`, `"Last name"`, `"Email address"`, `"Phone phone"` (Beschriftungsfehler, mit Ländervorwahl), `"Comments"`; Zusammenfassung (Termin, Dauer, Betrag); Kästchen `"Save my information for the next time I make an appointment"` (Daten für nächstes Mal speichern), `"I would like to receive newsletters"` (Newsletter erhalten); roter Knopf `"Confirm appointment"`.
* **Eingaben → Verarbeitung → Ausgaben:** Kontaktdaten + Einwilligungen → Termin gebucht → B90; das Formular meldet die Buchung als Ereignis an die umgebende Website (`salonized_booking_Submitted` mit Name, Mail, Telefon, Leistung, Preis).
* **Weg dorthin:** Uhrzeit in B88.
* **Belege:** F07 (01:27, 03:37–03:41).

### B90: Salonized Buchungs-Widget – „See you soon!“
* **Inhalt:** rotes Häkchen, `"See you soon!"` (Bis bald!); Termin, Uhrzeit, Mitarbeiter (z. B. `"dan"`); `"Add to calendar"` (Zum Kalender hinzufügen), `"Book another appointment"` (Weiteren Termin buchen); `"Powered by Salonized"`.
* **Weg dorthin:** B89 `"Confirm appointment"`.
* **Belege:** F07 (01:33).

---

## Wege

### Weg 1: Bestellung anlegen (Lexware)
1. **B1:** Kachel `"Bestellung"` (1 Klick).
2. **B2:** Lieferant markieren, ggf. Filter `"Mindestbestand unterschritten"`, `"Weiter >"` (2–3 Klicks).
3. **B3:** Bestellmenge eintragen, Haken `"Bestellen"`, `"Speichern"`.
4. **B4:** `"OK"` → Zielgerät → `"Vorschau"` oder `"Übergehen"`.
5. Kontrolle in **B5** (`"Verwaltung"` → `"Aufträge Einkauf"`).
* **Ergebnis:** Beleg `"Bestellung Nr. 1"`, Eintrag „Bestellt“ im Lagerjournal B8.

### Weg 2: Wareneingang mit Teillieferung (Lexware)
1. **B6** (`"Extras"` → `"Bestellwesen"` → `"Bestelleingang"`): Bestellung wählen, `"Weiter >"`.
2. **B7:** `"Zugang"` 400 statt 500 → Haken „erledigt“ fällt automatisch weg → `"Speichern"` → **B4**.
3. Später erneut **B6** → **B7:** Rest 100 vorgeschlagen, Haken wieder gesetzt → `"Speichern"` → **B4** `"Übergehen"`.
4. **B8:** Lagerjournal zeigt 500 bestellt, 400 + 100 eingegangen, Bestand 500.

### Weg 3: E-Rezept an der Kasse (WINAPO)
1. **B14:** QR-Code (Sammel- oder Einzelcode) scannen.
2. **B16:** Daten prüfen, `"Übernehmen"`.
3. **B17:** Rabattartikel wählen, `"Übernehmen"`.
4. **B14:** ggf. `"E-Rezept bearbeiten"`; abschließen → **B15** Druckwahl.
5. Bis Ende des Folgetags: **B18** `"Quittung anfordern"`; danach **B19** `"Verordnung übertragen"` mit PIN (Stapel bis 50). Rückläufer über **B18** `"Verbesserbare E-Rezepte"` → **B14** korrigieren → **B19**.

### Weg 4: Einkauf im Apoware Onlineshop
**B21** → Suche/Kachel/`"Alle Artikel"` → **B22** → **B23** (Menge, `"IN DEN WARENKORB"`) → **B24** `"ZUR KASSE"` → **B25** (Adresse → Rechnung → Prüfen → USt-IdNr./Betriebsstättennummer → AGB → `"JETZT KAUFEN"`) → **B26** → Verlauf in **B29**. Voraussetzung: Konto aus **B27**.

### Weg 5: App-Bestellung bis Abholung (Meine Apotheke + IXOS)
1. **B61:** `"In den Warenkorb"` → **B62:** `"Bestellung senden"`, `"OK"` (2 Tipps).
2. **B34:** Popup `"Heutige Aufgaben"` → `"Aufgaben öffnen"` → `"F12 Ausführen"`.
3. **B31:** reservierter Artikel → `"F12 Total"` → **B32:** `"Abholung"`, `"F12 OK"` → Zahlungsart `"Bei Abholung"`.
4. **B63:** Kunde sieht `"Ihre Bestellung liegt zur Abholung bereit."` (Push).
5. Abholung: **B31** `"F5 Abholung"` → **B33** (Eintrag mit App-Symbol) → `"F12 Übernehmen"` → **B31** `"F12 Total"` → Bezahlung.
* Voraussetzung: in **B47** `"Bestellung beim Eintreffen erinnern"` (je Arbeitsplatz), optional `"Lagerstatus anzeigen"`, `"Botenlieferung erlauben"`; Bild aus **B46** `"Logos"`.

### Weg 6: Vorablieferung anlegen und abrechnen (IXOS)
1. **B31:** Kunde (`"musterarzt"`) → `"Verkaufsart auswählen"` → `"Vorablieferung F9"` (rosa Hand) → Artikel → `"Total F12"` → `"Drucken F12"` (Lieferschein ohne Preise). Ca. 8 Tipps.
2. **B35:** Vorgang blau mit Hand-Symbol.
3. Später **B31:** Kunde aufrufen → **B33** öffnet sich → Reiter `"Vorablieferungen"` → `"Abzurechnen"` anpassen → `"Übernehmen F12"` → **B31** `"Total F12"` (aktueller Preis). Ca. 8 Tipps.
4. **B35** `"Auftragsdetails"`: Nachweis der Teilabrechnungen.

### Weg 7: Botenauftrag an der Kasse (IXOS)
**B30** `"VERKAUF"` → `"Kasse"` → **B31:** Kunde, Artikel, `"Total"` → **B32:** `"per Bote"`, Lieferzeitpunkt, Benachrichtigung, Adresse/Karte prüfen, Tour → `"F12 OK"` → **B31:** Zahlungsart `"Bei Lieferung"` → Übergabe an Modul Botendienst. Ca. 15–18 Tipps.

### Weg 8: Wareneingang mit Rabatten wertbuchen (IXOS)
**B36** `"Lieferungen"` → Auftrag → `"F5 Bearbeiten"` → **B37:** Artikel markieren → `"F10 Rabatt erfassen"` → ggf. `"F10 Auftrags-rabatt"` → `"F12 Wertbuchen"` → **B40:** Rechnungsnummer, -datum → `"F12 Buchen"` → **B36** `"Archiv"`. Ohne Rabatt: **B36** `"F12 Wertbuchen"` → **B40** `"F12 Buchen"`.

### Weg 9: Wareneingang ohne Bestellbezug (IXOS)
* **Einzelerfassung:** **B36** `"Lieferungen"` → `"F3 Neu"` → **B38** (Lieferant, Belegdaten, `"F12 OK"`) → **B39** (scannen, `"F12 Buchen"`, `"Muss-Differenzen"`, ggf. `"F6 Fehlmengen bearbeiten"`) → **B40** `"F12 Buchen"`.
* **Mit Lieferavis (MSV3):** Barcode des Lieferscheins in **B36** scannen → **B38** vorausgefüllt (`"Lieferavis gegenscannen"`) → **B39** gegenscannen (Ampel, Filter) → `"F12 Buchen"`.
* **Mit Bestellbezug:** **B36** `"Bestellungen"` → Auftrag → `"F12 Waren-eingang"` → **B39** → `"F12 Buchen"` → **B40**.

### Weg 10: Mobiler Wareneingang (Handgerät + IXOS)
1. Einmalig **B56** (WLAN, `"Automatisch bestimmen"`, Geräte-ID), Kontrolle in **B57**.
2. **B55** `"Mobiler Wareneingang >"` → **B58** (Lieferschein-Nr., `"Anlegen"`, Lieferant, `"Zuordnen"`) → **B59** (`"Scan nächste Packung"`, Verfall, Menge; wiederholen) → **B60** `"Lieferschein abschließen"` → `"Ja"` → `"OK"`.
3. Am PC: **B36** `"F12"` → `"Strg+F7 Lieferung einlesen"` → `"Mobiler Scanner"` → Lieferschein wählen → **B39** (Mengen und Verfall übernommen) → **B40** `"F12 Buchen"` (Nummern schon eingetragen). Alternativ **B36** `"F3 Neu"` → **B38** Erfassungsart `"Mobiler Scanner"`.

### Weg 11: securPharm einrichten und nutzen (IXOS)
1. Extern: N-Ident-Zugang auf ngda.de beantragen.
2. **B30** `"SYSTEMPFLEGE"` → `"Firmenstamm"` → **B46** `"securPharm"` → `"Neues Zertifikat"` (F3) → Benutzername, Passwort, `"Produktion"` → `"OK"` (F12) → Symbol grün.
3. **B46:** Haken `"Packungen verifizieren"`.
4. Verkauf: **B31** Packung per Code scannen (Prüfung unsichtbar) → `"Total"`; bei Eingabe per Name öffnet **B43** → Packungen scannen → bei rotem Status `"Packungsinfo. entfernen F4"` → `"Entfernen und Quarantäne"` → Ersatzpackung → `"Schließen & Zurück Esc"`.
5. Wareneingang: **B39** jede Packung einzeln scannen (sonst `"Strg+F3"` → **B42**) → `"F12 Buchen"` → **B41** → `"F12 OK"` → **B40**.
6. Nachweis: **B44** mit `"Protokoll"`.

### Weg 12: Kassenvorschrift (TSE) einrichten und Daten ausgeben (IXOS)
**B68** TSE-Paket bestellen → **B47** `"Verkauf - Kasse"` → `"Automatischer Bondruck"` = `"Ja"`; Reiter `"Kassenabschluss"` → `"Autom. Kassenabschluss erstellen"` → laufend **B50** (TSE-Daten auf dem Bon) → regelmäßig **B49** `"Z-Bon erstellen"` → bei Prüfung **B30** `"BÜRO"` → **B48** (Zeitraum, Passwort, Export DSFinV-K).

### Weg 13: Rezept in der Kunden-App einlösen (Meine Apotheke 2022)
**B64** `"Rezept einlösen"` → **B65** `"E-Rezept scannen"` → Positionen erscheinen `"Im Warenkorb"` (2 Tipps). Verlauf und Chat in **B66**, im Browser **B67**. Vergleich awinta: **B71** Papierrezept fotografieren.

### Weg 14: Dienstplan einstellen und prüfen (Salonized)
**B73** → `"Rooster"` → **B74** (Datum wählen) → Tag des Mitarbeiters anklicken → **B75** (Zeiten, `"Herhaal"` = `"wekelijks"`, `"+"` für Pause, `"Opslaan"`) → **B74** grüner Block → **B76** Agenda (buchbar weiß, Pause grau) → Profilmenü `"Promotie"` → **B88** (Widget-Vorschau zeigt genau diese Zeiten). 4 Tipps im Video.

### Weg 15: Zielgruppe bilden und anschreiben (Salonized)
* **Über die Kundenliste:** **B82** → `"+ Filter toevoegen"` (z. B. letzter Termin 60 Tage, Frau) → `"Verstuur bericht"` → **B83** `"Nieuwsbrief ontwerpen"` → **B84** (Empfängerzahl „3 klanten…“).
* **Über gespeicherte Segmente:** **B77** → `"Filters"` → **B80** `"Filter een segment"` → **B81** (Name, Bedingungen, `"Opslaan"`) → **B80** `"..."` → `"E-mailen"` → **B84** (Bild, Titel).

### Weg 16: Warteliste in Termin umwandeln (Salonized)
**B77** → `"Wachtlijst"` → **B78** `"..."` → `"Afspraak toevoegen"` → **B76** mit Anweisung „Klik op een tijd…“ → Zeit anklicken (2 Klicks bis zum Kalender).

### Weg 17: Automatische Mails anpassen (Salonized)
**B85** (`"Instellingen"` → `"Communicatie"`) → Vorlage wählen → Text ändern → Platzhalter aus `"BESCHIKBARE VARIABELEN"` einfügen → `"Opslaan"` (sonst Verlust) → `"Email onderschrift"` einmal anlegen → **B86** Social Media eintragen → `{company_social}` in Vorlagen. Automatische Einladungs-Mail separat in **B79** einschalten.

### Weg 18: Online-Buchung durch Endkunden (Salonized)
Salon-Website `"Book appointment"` → **B87** Leistungen, `"Choose time"` → **B88** Mitarbeiter, Tag, Zeit (ggf. Last-Minute-Rabatt) → **B89** Daten, `"Confirm appointment"` → **B90** `"Add to calendar"` / `"Book another appointment"`. F07 zählt für den reinen Buchungsweg 5 Tipps (Schritt 3).

---

## Lücken

1. **Bezahlseite und Preise der Software:** In keinem Video eine Preis- oder Tarifseite. Nur Hinweise: WINAPO „Testwoche“ per Telefon/Website (A03 01:17, A04 03:22, A05 01:23); Salonized `"PRO plan"` mit 14 Tagen gratis (F03 01:20) und Widget `"Abonnement"` (F01 00:09); IXOS-Zusatzfunktionen „kostenpflichtig“ ohne Betrag (A24 08:44, A26 01:00); IXOS.PDL nur „kostenloser e-Learningkurs“ (A36 00:46).
2. **Anmeldung und Konto:** Nur Fingerabdruck-Anmeldung (B9, B69) und die Shop-Registrierung (B27). Kein Login von IXOS, Lexware, Salonized, Meine Apotheke oder callmyApo; kein Mitarbeiter-Login auf dem Handgerät (nur Geräte-ID).
3. **Berichte als Bildschirm:** Lexware-Menü `"Berichte"`, `"Berichtsseite"`, `"Statistik"`, `"Business Cockpit"` (B1), IXOS `"REPORTS"`/`"Cockpit"`/`"Kassenbuch"` (B30), Salonized `"Rapporten"` (B73) und WINAPO `"Auswertungen"` werden nie geöffnet. Gezeigte Auswertungen: nur Lexware-Lagerjournal (B8), IXOS-Prüfberichte (B41, B44), Faktura-Nachweis (B35), Salonized-Marketingzahlen (B77) und WINAPO M·I·S ohne lesbare Zahlen (B20).
4. **Lexware:** Nur Bestellung und Wareneingang. Angebot, Auftragsbestätigung, Rechnung, Lieferschein, Eingangsrechnung, Mahnwesen, Zahlungsverkehr, Kunden-/Lieferantenstamm und Artikelanlage nicht gezeigt. Nur ein Video (K01) im Bereich „Kern“.
5. **IXOS-Module ohne Bildschirm:** Modul `"Botendienst"` (Tourenplanung, Lieferliste, U5 Bote), Inventur/Jahresinventur, Retouren, Merkzettel/Warenkorb der Warenlogistik, Kundenverwaltung, Beratung, IXOS.PDL (nur drei Schritte als Text: „Selektion der passenden Kunden“, „Digitale Abwicklung und Dokumentation“, „Praktische Abrechnung“, A36), KIM-Postfächer (nur mündlich, A38), Abruf per Gesundheitskarte (nur mündlich, A35), IXOS Assistent (nur mündlich, B51), DMS nur als Animation (B54).
6. **WINAPO:** Viele Module nur im Werbefilm als Würfel (A06: Kasse, Auswertungen, Warenwirtschaft, DosiCare, Rezeptur-Taxation, Personenverwaltung, LAUER-Taxe, Connect, Konfigurator, Manager, Faktura, KlinikCare, Kern `"WINAPO C4"`). KlinikCare nur Menüleiste `"Auftrag"`, `"Zeile"`, `"Drucken"`, `"Ansicht"`, `"Artikelinfo"`, `"Kundeninfo"`, `"Extras"`, `"Verzweigen"` (A07 02:47). „Mail & Sale“, WEBAPO, Bestellung und Wareneingang (A10, unscharf) ohne lesbare Bildschirme. Erfahrungsberichte A01–A05, A10 zeigen keine Oberfläche.
7. **Salonized:** Kasse (`"Kassa"`), Rechnungen, Produkte, Dienstleistungen anlegen, Reiter `"Korting"` (Rabatte einrichten), Feedback/Bewertungen und Nachrichten nicht gezeigt; Versand eines Newsletters nicht zu Ende gezeigt. F02 (Webinar Instagram) zeigt keine Salonized-Oberfläche. F07 zeigt daneben Google Tag Manager und Google Analytics (Fremdwerkzeuge); diese sind hier nicht als Bildschirme aufgenommen.
8. **Kunden-App „Meine Apotheke“:** Shop, Einnahmeplan, Konto-Anlage, Bezahlung und Rezeptfoto-Ablauf fehlen; ältere (2018) und neuere (2022) Fassung unterscheiden sich stark (Kopfmenü gegen Tab-Leiste).
9. **awinta:** awintaONE nur Startseite und Suche; A39 zeigt nur Entwürfe. callmyApo nur zwei Ausschnitte.
10. **Widersprüche und Unsicherheiten:** IXOS-Hauptreiter 5/6/7 je Video (B30). In A31 enthält die Funktionsreiterzeile der Kasse ungewöhnliche Namen (`"Schenk"`, `"Baum"`, `"Dreieck"`, `"Christl"`, `"Weis"`), vermutlich Bedienerreiter (nicht übernommen). Salonized-Seitenleiste 7 Symbole (F03, F04, F06) gegen 8 (F05). Lexware-Startseite laut Auswertung „acht“ Kacheln, aufgezählt sind neun. Die Verkaufsart-Reiter der IXOS-Kasse heißen je Fassung `"Normal"` oder `"Kasse"`. Zeitmarken in A09 reichen bis 26:20, obwohl die Länge mit 06:08 angegeben ist.
11. **Zusammenfassung im Ordner:** `ZUSAMMENFASSUNG.md` nennt 28 Auswertungen; der Ordner enthält inzwischen 42 (darunter alle Friseur- und Kern-Dateien, die dort fehlen).
