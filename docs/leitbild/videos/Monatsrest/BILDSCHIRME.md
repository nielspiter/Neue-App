# Bildschirm-Katalog aus Videos: Monatsrest

Grundlage: 23 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos** (Leitbild laut `docs/leitbild/videos/werkzeug/SPEC.txt`: Nr. 1 Finanzguru, Nr. 2 YNAB, Nr. 3 Money Manager; die Auswertungen tragen den Arbeitstitel „Haushaltsbuch“):
- **Nr. 1 Finanzguru (dwins GmbH):** Video 1–5, 11, 12, 14–19, 22–24 (16 Videos). Fassungen von alt nach neu: V16 und V17 (2018, 4 Reiter), V15 (um 2019/2020, 4 Reiter), V12 (Datenschutz-Stand Februar 2021), V22 (Version 2.37.0, 2022), V1 (Version 2.42.12, 2022), V5 (2022), V11 (Test 07/2024), V3 und V14 (Daten Juli 2024, Titel 2025/2026), **V2 (Version 2.70.0, neueste belegte Fassung)**. Nur Werbegrafik bzw. Website: V4 (Werbespot), V19 (Website-Bilder), V23 (Zeichentrick-Werbung), V24 (Standbild im Hintergrund eines Makler-Videos). V18 zeigt nur ein Standbild der Startseite.
- **Nr. 2 YNAB (You Need A Budget):** Video 9 (Web, Dez. 2024/Jan. 2025), Video 10 (iPhone, Okt. 2024), Video 13 (Web, Apr. 2026) (3 Videos).
- **Nr. 3 Money Manager (Realbyte):** Video 6 (iPhone, Jul. 2025), Video 7 (Android, Version 4.5.15, Jul. 2021), Video 8 (Android, Version 4.10.5, Mär. 2026) (3 Videos).
- **Aussortiert:** Video 21 („Finanzguru Vertrag kündigen“) zeigt nicht die App, sondern eine vorgelesene Antwort von Google Gemini im Browser; die genannten Wege („Einstellungen → Verträge“ auf der Website, Kündigungsfrist 1 Monat, Telefonnummer) sind durch kein anderes Video belegt und werden nicht verwendet. Video 20 fehlt im Ordner (Nummer übersprungen).

Schreibweise der Belege: „V5 (04:05)“ = Video 5, Zeitmarke 04:05. „Tipps“ zählen ab geöffneter Startseite der App, sofern nicht anders angegeben. Bei Widersprüchen gilt die neuere Fassung; ältere Stände stehen unter „Unterschiede“.

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Nr. 1 | Willkommen | Erster Bildschirm mit Maskottchen und „Weiter“. | Erster App-Start | V1, V2, V15 |
| **B2** | Nr. 1 | Einführungsseiten und Datenschutz-Versprechen | Nutzen und Sicherheit in wenigen Seiten erklären. | B1 → „Weiter“ | V1, V2, V15, V23 |
| **B3** | Nr. 1 | App-Sperre einrichten | Face ID bzw. eigenen Code als Schutz festlegen. | B2 → „Los geht's“ | V1, V2, V15, V17 |
| **B4** | Nr. 1 | Mitteilungen erlauben | Um Erlaubnis für Hinweise zu Gehalt und Verträgen bitten. | B3 → „OK“ | V15 |
| **B5** | Nr. 1 | Kontoarten wählen | Auswahl, welche Kontoarten in die Übersicht sollen. | Einrichtung (neueste Fassung) | V2 |
| **B6** | Nr. 1 | Benutzerkonto anlegen | Registrierung per E-Mail oder Apple. | Einrichtung bzw. „Konto hinzufügen“ | V1, V2, V22 |
| **B7** | Nr. 1 | Bank wählen | Bank suchen oder Bargeldkonto wählen. | „Konto hinzufügen“ | V1, V2, V4, V15, V17, V22 |
| **B8** | Nr. 1 | Bank-Anmeldung, Freigabe und Einlesen | Online-Banking-Zugang eingeben, freigeben, Daten einlesen. | B7 → Bank | V1, V2, V15, V22 |
| **B9** | Nr. 1 | Bezahlseite „Finanzguru Plus“ | Probezeit und Monatspreis anbieten. | Nach Bank-Einrichtung oder gesperrte Funktion | V2, V12, V14 (Preise: V1, V5, V18, V19, V22) |
| **B10** | Nr. 1 | Übersicht (Startseite) | Monatsrest, Budgets, Hinweise und alle Konten auf einer Seite. | Reiter „Übersicht“ | V1, V2, V3, V5, V11, V12, V14, V15, V17, V18, V19 |
| **B11** | Nr. 1 | Statistik „frei verfügbar“ | Rechnung des Monatsrests bis zum nächsten Gehalt, mit Tagesbetrag. | B10 → „Statistik“/„Zur Statistik“/„Details“ | V5, V16, V17, V19, V22 |
| **B12** | Nr. 1 | Buchungsliste | Alle Buchungen bzw. eines Kontos, mit künftigen Abbuchungen. | B10 → „Alle Buchungen“ oder Konto | V1, V5, V22 |
| **B13** | Nr. 1 | Buchung bearbeiten und Kategorie wählen | Kategorie ändern, aus Statistik ausschließen, eigene Kategorie anlegen. | B12 → Buchung | V12, V17 |
| **B14** | Nr. 1 | Bargeldkonto anlegen | Geldbeutel als Konto mit Anfangsbetrag anlegen. | B7 → „Bargeldkonto“ | V1, V5, V22 |
| **B15** | Nr. 1 | Budgets-Übersicht | Erklärung, Vorschläge und Liste der Budgets. | B10 → „+ Erstes Budget erstellen“ / „Alle anzeigen“ | V1, V2, V3 |
| **B16** | Nr. 1 | Neues Budget (Formular) | Name, Symbol, Kategorien und Filter eines Budgets. | B15 → „Neues Budget erstellen“ | V1, V2, V3 |
| **B17** | Nr. 1 | Budget-Assistent (Art, Höhe, Zeitraum) | Drei Fragen bis „Budget erstellen“. | B16 → „Speichern“ | V1, V2, V3, V22 |
| **B18** | Nr. 1 | Budget-Detail | Rest im Monat, 12-Monats-Balken, Vormonate grün/rot. | B10 → Budget-Kreis | V3, V14 |
| **B19** | Nr. 1 | Verträge | Erkannte Fixkosten mit Monatssumme und Filtern. | Reiter „Verträge“ | V1, V2, V11, V12, V14, V15, V17, V19, V22 |
| **B20** | Nr. 1 | Verträge prüfen (Ja/Nein-Fragen) | Erkannte Zahlungen nacheinander bestätigen oder verwerfen. | B10/B19 → „Verträge prüfen“ | V15 (Hinweis: V1, V2, V5, V14) |
| **B21** | Nr. 1 | Vertragsdetail und Vertrag hinzufügen | Einzelner Vertrag mit Aktionen; Vertrag von Hand anlegen. | B19 → Vertrag bzw. „+ Vertrag hinzufügen“ | V1, V12, V17, V22 |
| **B22** | Nr. 1 | Vertrag kündigen | Kündigung aus der App mit Zeitpunkt und Versandweg. | B21 → „Vertrag kündigen“ | V17 (Werbung: V4, V23) |
| **B23** | Nr. 1 | Analysen | Diagramme zu Ausgaben, Kategorien, Trends; eigene Analyse anlegen. | Reiter „Analysen“ | V1, V2, V5, V11, V12, V14, V22 |
| **B24** | Nr. 1 | Vermögen | Vermögensverlauf, Verteilung, Notgroschen. | Reiter „Vermögen“ | V2, V5, V14 |
| **B25** | Nr. 1 | Versicherung / Schutz | Erkannte Versicherungen und Empfehlungen. | Reiter „Versicherung“ | V1, V2, V14, V22, V24 |
| **B26** | Nr. 1 | Versicherungs-Bedarfscheck | 9 Fragen bis zur Empfehlung. | B25 → „Los geht's“ | V2 |
| **B27** | Nr. 1 | Tipps (Reiter, ältere Fassung) | Karten mit Spartipps und Angeboten. | Reiter „Tipps“ (2018) | V16, V17 |
| **B28** | Nr. 1 | Mehr / Einstellungen | Plus, Profil, Banken, Export, Darstellung, Hilfe. | Reiter „Mehr“ (bis 2024) bzw. Profil-Symbol (neueste) | V1, V5, V16, V17 |
| **B29** | Nr. 1 | Profil bearbeiten | Persönliche Daten und Konto löschen. | B28 → „Profil bearbeiten“ | V1, V17 |
| **B30** | Nr. 2 | Registrierung und Testzeit (Web) | Konto mit E-Mail, Apple oder Google; 34 Tage gratis. | ynab.com → „Start Your Free Trial“ | V13 (V9 kurz) |
| **B31** | Nr. 2 | Einrichtungs-Fragebogen | 10 Seiten zu Person, Ziel, Haushalt, Schulden, Fortbewegung. | Nach Registrierung | V13 |
| **B32** | Nr. 2 | Neues Budget anlegen | Name, Währung, Zahlen- und Datumsformat. | Menü → „Open Budget“ → „New“ | V9, V10 |
| **B33** | Nr. 2 | Plan-Hauptseite („Budget“/„Plan“) | „Ready to Assign“ und Kategorien mit Zugewiesen/Verfügbar. | Reiter „Budget“/„Plan“ | V9, V10, V13 |
| **B34** | Nr. 2 | Ziel festlegen („Target“) | Betrag, Rhythmus und Fälligkeit je Kategorie. | B33 → Kategorie → „Create Target“ | V9, V10, V13 |
| **B35** | Nr. 2 | Konto hinzufügen | Bank verknüpfen oder Konto von Hand mit Stand anlegen. | B33 → „Add Balance“ / „+ Add Account“ | V9, V10, V13 |
| **B36** | Nr. 2 | Geld zuweisen („Assign Money“) | Verfügbares Geld auf Kategorien verteilen, bis 0 übrig. | B33 → „Assign Money“ | V9, V10, V13 |
| **B37** | Nr. 2 | Überbuchung decken | Minus einer Kategorie aus einer anderen ausgleichen. | B33 → „Cover Overspending“ | V9, V10 |
| **B38** | Nr. 2 | Transaktion erfassen | Ausgabe oder Einnahme von Hand eintragen. | Reiter „Transaction“ (App) bzw. „+ Add Transaction“ (Web) | V9, V10, V13 |
| **B39** | Nr. 2 | Reflect (Auswertungen) | Ausgaben-Ring, Trends, Nettovermögen, Alter des Geldes. | Reiter „Reflect“ | V13 |
| **B40** | Nr. 3 | Trans. (Startseite) | Monats-Buchungsliste mit Einnahmen, Ausgaben, Saldo. | Reiter „Trans.“ | V6, V7, V8 |
| **B41** | Nr. 3 | Eingabe-Formular | Ausgabe, Einnahme oder Umbuchung erfassen. | B40 → Plus-Knopf | V6, V7, V8 |
| **B42** | Nr. 3 | Wiederholung („Rep./Inst.“) | Buchung als wiederkehrend festlegen. | B41 → „Rep./Inst.“ | V7 |
| **B43** | Nr. 3 | Stats | Ausgaben-Kreisdiagramm nach Kategorie. | Reiter „Stats“ | V8 |
| **B44** | Nr. 3 | Total-Seite mit Budget-Stand | Budget je Kategorie mit Prozent und Überschreitung. | B40 → Unter-Reiter „Total“ | V7, V8 |
| **B45** | Nr. 3 | Settings/More und Configuration | Budgets, Wiederholung, Monatsübertrag, Währung, Sicherung. | Reiter „Settings“/„More“ | V7, V8 |

---

## Bildschirme

### B1: Nr. 1 – Willkommen
- **Zweck:** Erster Bildschirm nach der Installation.
- **Inhalt von oben nach unten:** Maskottchen (Guru); Überschrift `"Hallo. Ich bin der Finanzguru."` bzw. `"Hallo, ich bin der Finanzguru"` (V2); Text `"Mit mir sind deine Finanzen magisch einfach. Damit dir mehr Zeit für das bleibt, was dir wichtig ist."` (V15); Links zu AGB und Datenschutz (V1).
- **Knöpfe und Gesten:** `"Weiter"` (unten rechts); `"Überspringen"` (unten links, V15).
- **Weg dorthin:** 0 Tipps (erster Start).
- **Belege:** V1 (02:34), V2 (00:26), V15 (01:37).

### B2: Nr. 1 – Einführungsseiten und Datenschutz-Versprechen
- **Zweck:** Nutzen und Sicherheit erklären, bevor Daten verlangt werden.
- **Inhalt (Seiten nacheinander):**
  1. Neueste Fassung (V2): Folien `"Alle Buchungen automatisch kategorisiert"` und `"Sieh genau, wofür du dein Geld ausgibst"` (mit Ringdiagramm) (V2 01:34, 01:45).
  2. Ältere Fassung (V15): `"Verknüpfe dein Bankkonto. Basierend auf deinen Buchungen erhältst du:"` mit vier Punkten (Auswertung des Einkommens, Vertragsübersicht, Kündigung, Spartipps) (V15 01:41).
  3. Sicherheitsseite: `"Kompromissloser Schutz deiner Daten."` mit `"In Kooperation mit Deutsche Bank"` und Link `"Wie deine Daten geschützt sind >"` (V1 02:38, V15 01:50). Derselbe Satz „In Kooperation mit Deutsche Bank“ steht im Abspann der Werbung (V23 00:56).
- **Knöpfe und Gesten:** `"Weiter"`; auf der Sicherheitsseite `"Los geht's"`.
- **Weg dorthin:** 1 Tipp ab B1.
- **Belege:** V1 (02:38), V2 (01:34–01:45), V15 (01:41–01:50).

### B3: Nr. 1 – App-Sperre einrichten
- **Zweck:** App mit Gerätesperre oder eigenem Code schützen.
- **Inhalt:** Ältere Fassung: `"Entsperre die App mit Face ID oder Code"` mit `"Sperre des Geräts nutzen"` und `"Eigenen Code festlegen"` (V1 02:43, V15 01:58). Neueste Fassung: `"Deine Sicherheit kommt an erster Stelle"` mit `"Face-ID nutzen"` und `"Eigenen Code festlegen"` (V2 02:18). Danach Fenster `"Schutz aktiviert"` – `"Dein Benutzerkonto ist nun geschützt und deine Daten werden verschlüsselt..."` mit `"OK"` (V15 02:02).
- **Knöpfe und Gesten:** 1 Auswahl, 1 Bestätigung. Laut V17 (Android, 2018) sperrt sich die App nach 60 Sekunden ohne Nutzung (V17 11:12).
- **Weg dorthin:** 3 Tipps ab B1 (V15).
- **Belege:** V1 (02:43), V2 (02:18), V15 (01:58–02:02), V17 (10:44–11:12).

### B4: Nr. 1 – Mitteilungen erlauben
- **Zweck:** Erlaubnis für Hinweise einholen.
- **Inhalt:** `"Lass dich benachrichtigen"` mit Erklärtext zu Vertragsverlängerungen und Kontostand-Warnungen; danach iOS-Abfrage `"Finanzguru möchte dir Mitteilungen senden"`.
- **Knöpfe und Gesten:** `"Benachrichtige mich"` oder `"Überspringen"`; System: `"Erlauben"`.
- **Weg dorthin:** 5 Tipps ab B1 (V15).
- **Belege:** V15 (02:05–02:12). In neueren Videos nicht gezeigt.

### B5: Nr. 1 – Kontoarten wählen
- **Zweck:** Festlegen, was in die Übersicht soll (nur neueste Fassung belegt).
- **Inhalt:** Überschrift `"Erstelle deine perfekte Übersicht"`; Auswahl `"Girokonto"`, `"Kreditkarte"`, `"Sparkonto"`, `"Depot"`, `"Crypto"`, `"Versicherungen"`, `"PayPal"`.
- **Knöpfe und Gesten:** Mehrfachauswahl, `"Weiter"`.
- **Weg dorthin:** im Einrichtungsablauf nach B3 (V2).
- **Belege:** V2 (02:22).

### B6: Nr. 1 – Benutzerkonto anlegen
- **Zweck:** Registrierung.
- **Inhalt:** Neueste Fassung `"Jetzt registrieren"`: Feld E-Mail, `"Weiter"`, Link `"Stattdessen anmelden"`, Knopf `"Weiter mit Apple"` (V2 02:43). Ältere Fassung `"Dein Benutzerkonto"` nur mit E-Mail und `"Weiter"` (V1 02:56). Danach Bestätigungs-Mail mit Knopf `"E-Mail-Adresse bestätigen"` (V1 05:01).
- **Knöpfe und Gesten:** 1–2 Tipps.
- **Weg dorthin:** V1: als Überlagerung `"Verknüpfe dein erstes Bankkonto."` auf der Startseite → `"Konto hinzufügen"` → B6 (1 Tipp). V2: im Einrichtungsablauf.
- **Unterschiede innerhalb Nr. 1:** Anmeldung mit Apple fehlt in V1 (2022, ausdrücklich „nicht im Video“), vorhanden in V22 (2022, mündlich „Apple ID“ oder E-Mail, 02:33) und V2 (neueste). Neuere Fassung gilt: Apple-Anmeldung vorhanden. Website-Seite mit Feldern `"Handynummer eingeben"` und `"E-Mail-Adresse eingeben"` (V11 01:22).
- **Belege:** V1 (02:56, 05:01), V2 (02:43), V22 (02:33).

### B7: Nr. 1 – Bank wählen
- **Zweck:** Bank für die Verknüpfung auswählen.
- **Inhalt von oben nach unten:** Titel `"Bank wählen"`; Suchfeld `"BLZ, BIC oder Name suchen"`; Kacheln `"Bargeldkonto"`, `"Sparkasse"`, `"Volksbank"`, `"ING"`, `"DKB"`, `"Comdirect"`, `"Deutsche Bank"`, `"Postbank"` (V22 02:37); in V2 außerdem Commerzbank, N26, UniCredit (V2 02:50); ältere Liste mit `"Weitere Banken"` (V17 03:26).
- **Knöpfe und Gesten:** Bank antippen → B8; `"Bargeldkonto"` → B14.
- **Weg dorthin:** 1 Tipp ab B10 (`"+ Konto hinzufügen"`), bzw. aus der Einrichtung.
- **Stolperstein:** Nicht jede Bank ist vorhanden (Suche „Finom“ ohne Treffer, V1 03:14; ausländische Banken, V12 08:16).
- **Belege:** V1 (03:04, 03:14, 04:55), V2 (02:50), V4 (00:23–00:27, Werbegrafik „+ Konten verbinden“ → „Konto auswählen“), V15 (02:22), V17 (03:26), V22 (02:37).

### B8: Nr. 1 – Bank-Anmeldung, Freigabe und Einlesen
- **Zweck:** Bankzugang eingeben und Daten holen.
- **Inhalt nacheinander:**
  1. Anmeldemaske der Bank (z. B. `"Postbank-ID"`, `"Passwort"`, `"Einloggen"` in V1; `"Anmeldename"`, `"PIN"`, Häkchen, `"Einloggen"` in V15); neueste Fassung Knopf `"Konto verknüpfen"` (V2 03:09).
  2. `"Bestätige die Verknüpfung deines Kontos wie folgt:"` – Freigabe in der Banking-App bzw. pushTAN (V1 03:33, V2 03:12).
  3. Ladebildschirm mit Schritten `"Verknüpfe Konto"`, `"Anonymisiere Daten"`, `"Magische Analyse"` (V2 03:20).
  4. Danach direkt weitere Konten oder Depots möglich (V2 03:38).
- **Weg dorthin:** 1 Tipp ab B7.
- **Stolpersteine:** Bei manchen Banken muss man von Hand aktualisieren und eine TAN eingeben (V1 04:01–04:07); nach Passwortwechsel `"Zugang erneuern"` nötig (V1 04:21); dauerndes Sync-Problem durch Zwei-Faktor-Abfrage (V19 11:43); Bedenken, dass die PIN in der App hinterlegt bleibt (V15 04:59).
- **Belege:** V1 (03:30–03:33), V2 (03:09–03:38), V15 (02:26), V22 (02:40–02:47).

### B9: Nr. 1 – Bezahlseite „Finanzguru Plus“
- **Zweck:** Plus-Abo verkaufen.
- **Inhalt:** Produktname `"Finanzguru Plus"`; Werbesatz `"Sieh schon heute, was du morgen auf dem Konto hast"` (V2 04:01); `"7 Tage kostenlos testen"`, `"Danach 2,99 € / Monat"` (V2); Knöpfe `"Jetzt 7 Tage kostenlos testen"` und `"Nein danke"` (V2). Ältere Abo-Seite mit `"7 TAGE KOSTENLOS TESTEN"`, `"Kauf wiederherstellen"`, `"Hilfe"`, `"Nutzungsbedingungen"` (V12 07:24–08:39).
- **Wann:** direkt nach der Bank-Einrichtung (V2 04:01) und beim Antippen gesperrter Funktionen, z. B. `"Kostenlos testen"` in Analysen (V14 02:29) oder erweiterte Analysen (V2 09:18).
- **Gratis-Grenze (neueste Angaben):** Konten verknüpfen, Vertragsübersicht und 1 Budget gratis (V2); Plus: mehr Budgets, unbegrenzte Analysen bzw. Historie über 3 Monate hinaus, Prognosen, Export nach Excel (V1, V18, V19 09:31).
- **Unterschiede innerhalb Nr. 1:** V17 (2018): App komplett kostenlos, Geld über Vermittlung (z. B. Stromwechsel) (08:09–08:26). V22 (2022): Stufen „Basis“ kostenlos, „Plus“ 2,99 €/Monat, „Card“ 3,99 €/Monat (07:13–07:45). V11 sagt, Budgets seien nur in Plus; V1, V19 und V2 (neuer bzw. genauer) belegen 1 Gratis-Budget. Ein Wochenabo kommt in keinem Video vor.
- **Weg dorthin:** 0 Tipps (automatisch nach Einrichtung) bzw. 2 Tipps (Reiter „Analysen“ → `"Kostenlos testen"`).
- **Belege:** V2 (04:01, 09:18), V12 (07:24–08:39), V14 (02:29–02:37, 05:04–05:13); Preise mündlich/als Grafik: V1 (01:41), V5 (05:32), V18 (02:41), V22 (07:33).

### B10: Nr. 1 – Übersicht (Startseite)
- **Zweck:** Monatsrest, Budgets, Hinweise und alle Konten auf einen Blick.
- **Inhalt von oben nach unten (neueste Fassung V2, Version 2.70.0, ergänzt um V14):**
  1. Kopf: Titel `"Übersicht"`; oben rechts Lupe und Profil-/Einstellungs-Symbol (V2 05:00, V14 00:00).
  2. Banner `"Plus"` / `"Statistik"` mit grünem Knopf `"Freischalten"` (V2 05:00) – im Gratis-Konto ohne Monatsrest-Zahl; die Vorschau auf das künftige Konto wird nur auf der Bezahlseite beworben (V2 04:01).
  3. Bereich `"Budgets"`: Knopf `"+ Erstes Budget erstellen"` bzw. waagerechte Reihe runder Budget-Kreise mit `"Alle anzeigen >"` (V2 05:00, V3 00:00/04:22, V14 00:00).
  4. Bereich `"Tipps"`: Karten wie `"Doppelte Abbuchung erkannt!"`, `"Änderung an deinem Vertrag..."` (V2 05:15); Bewertung `"Wie hilfreich fandest du diesen Tipp?"` mit drei Smileys und `"Überspringen"` (V3 00:00).
  5. Bereich `"Tägliche Konten"`: `"Alle Buchungen"` mit Summe, darunter `"Girokonto"`, `"Verrechnungskonto"`, `"PayPal"` (`"Jetzt hinzufügen"`), `"Weitere Konten"` (V2 05:29).
  6. Bereich `"Sparkonten"`: `"Depot"`, `"Gesamtsumme"` (V2 05:30).
  7. Knöpfe `"+ Konto hinzufügen"` und `"Anordnen"` (V2 05:36, V14).
  8. Fuß: `"Letzte Aktualisierung: Heute"` und `"Schutz vor Betrug aktiv"` (V2 05:36, V14).
- **Monatsrest-Karte (Fassungen 2018–2024, bei Plus):** dunkelblaue Karte mit Ring bzw. Halbkreis; links `"21 Tage bis zum Gehalt"` bzw. `"18 Tage bis zum Gehalt >"`; groß `"488 € vom Gehalt verfügbar"` / `"702 € vom Gehalt verfügbar"` / `"952 € vom Gehalt verfügbar"`; rechts `"Zur Statistik >"` bzw. `"Details"`; lila Marke `"Plus Statistik"` (V5 04:05, V11 01:23, V12 01:38, V15 02:41, V17 01:46). V18 zeigt `"340 €"` mit `"0,17 € pro Tag"` und `"Details"` (02:06); V19 (Website) `"952 €"` `"noch frei verfügbar"` mit Haken `"mit Gehalt verknüpft"` (03:32). V1 (2022): Karte `"Aktueller Monat"` mit `"frei verfügbar"`, Knopf `"Statistik"`, `"1 Tag bis Monatsende"` (03:50).
- **Knöpfe und Gesten:** Konto oder `"Alle Buchungen"` → B12; Statistik → B11; Budget-Kreis → B18; `"Verträge prüfen"` → B20; `"+ Konto hinzufügen"` → B7.
- **Leerer Zustand:** `"Verknüpfe dein erstes Bankkonto. Verwalte alle deine Konten in einer App und erhalte hilfreiche Analysen."` mit `"Konto hinzufügen"` und `"Bestehendes Benutzerkonto anmelden"` (V15 02:14).
- **Weg dorthin:** 0 Tipps.
- **Unterschiede innerhalb Nr. 1:** V1 (2022) mit Glühbirne (Tipps) und Plus oben rechts, Hinweis-Banner `"Steigende Energiepreise"`, Zeile `"Bargeld"` mit Plus, `"Konten sortieren"` (03:50–08:03). Menüleisten siehe Abschnitt „Menüleisten im Vergleich“.
- **Belege:** V1 (00:03, 03:50–08:03), V2 (05:00–05:36), V3 (00:00, 04:22), V5 (02:37–04:05), V11 (01:23), V12 (01:38), V14 (00:00–01:34), V15 (02:14–04:13), V17 (01:46–02:01), V18 (02:06), V19 (03:32).

### B11: Nr. 1 – Statistik „frei verfügbar“
- **Zweck:** Zeigt, wie der Monatsrest bis zum nächsten Gehalt entsteht.
- **Inhalt von oben nach unten (V16, 2018, am vollständigsten):**
  1. Kopf `"Zurück"`, Titel `"Statistik"`, `"Hilfe"`.
  2. Bogen mit `"31 Tage bis zum Gehalt"` und `"vom Gehalt verfügbar"`.
  3. Monatswähler `"Aktueller Monat"` mit Zeitraum `"03.09. - 01.10."` und Pfeilen.
  4. Aufklappbare Zeilen `"Einnahmen"`, `"Fixkosten"` (aufgeteilt in bereits gebucht und `"Erwartete Buchungen"`), `"Sparen"`, `"Sonstige Ausgaben"` (darin `"Bargeld"`), `"Frei verfügbar"` mit Gesamtbetrag und `"Ø 38 € pro Tag"`.
  5. Erklärtext `"Die Berechnung erfolgt anhand deiner Einnahmen und Ausgaben vom letzten bis zum nächsten erwarteten Gehalt. Nicht mit einbezogen werden deine Sparkonten und Depots."`
  6. `"Von Statistik ausgeschlossen / 0 Buchungen >"`.
  7. Nach Pfeil links: Balken der Vormonate, gewählter Monat hell, mit `"Überschuss"` und `"Ø 14 € sonstige Ausgaben pro Tag"` (V16 01:30).
- **Neuere Fassungen:** V22 (2022): `"Aktueller Monat"` `"26.04. - 25.05."`, grüner Balken `"Einnahmen"`, roter Balken `"Ausgaben"`, Fortschrittsbalken `"frei verfügbar"` mit `"bis zum nächsten Gehalt in 1 Tag"`, Abschnitt `"Im Detail"` mit `"Einnahmen"`, `"Verträge"`, `"Sparen"`, `"Budgets"`, `"Sonstige Ausgaben"` (03:46). V5 (2022): `"Einnahmen"`, `"Verträge"`, `"Sparen"`, `"Budgets"`, `"Sonstige Ausgaben"`, `"Frei verfügbar"` (04:13). V17: `"Frei verfügbar"` `487,50 €` bzw. `23,22 € pro Tag` (02:10). V19 (Website): mehrfarbiger waagerechter Balken, `"Noch frei verfügbar"` `"340 €"`, `"17 € / Tag"` (04:13).
- **Knöpfe und Gesten:** Pfeil links/rechts wechselt den Monat (1 Tipp, V16 01:28); `"< Zurück"`.
- **Weg dorthin:** 1 Tipp ab B10.
- **Unterschiede:** Nr. 2 hat bewusst keine Vorschau („keine Einkommensprognose“, V10 02:19) und zeigt stattdessen „Ready to Assign“ (B33). Nr. 3 zeigt nur Einnahmen, Ausgaben, Saldo (B40).
- **Belege:** V5 (04:12–04:20), V16 (00:15–01:30), V17 (02:10), V19 (04:13), V22 (03:46).

### B12: Nr. 1 – Buchungsliste
- **Zweck:** Alle Buchungen eines Kontos bzw. aller Konten, auch künftige.
- **Inhalt von oben nach unten:** Kopf `"Zurück"`, Titel `"Alle Buchungen"`, Lupe, lila Knopf `"Plus"`; Abschnitt `"Morgen"` mit Marke `"Vertrag | Lohn/Gehalt"`; Zeile `"Buchung vormerken"`; Datumsköpfe (`"21.05. Sa"`) mit Händler-Logo, Name, Kategorie, Betrag (V22 02:57). Verträge in der Liste mit Zusatz `"Vertrag"` (z. B. `"Spotify - Vertrag Streaming & Pay-TV"`, V5 03:21).
- **Knöpfe und Gesten:** Nach oben wischen zeigt künftige Fixkosten und Knopf `"+ Buchung vormerken"` (V1 10:37, V5 03:43); Buchung antippen → B13.
- **Weg dorthin:** 1 Tipp ab B10.
- **Belege:** V1 (10:37), V5 (03:19–03:54), V22 (02:57).

### B13: Nr. 1 – Buchung bearbeiten und Kategorie wählen
- **Zweck:** Automatische Einordnung korrigieren.
- **Inhalt:** Buchung (z. B. `"REWE"`, -13,98 €) mit Kategorie-Feld `"Supermarkt"`; Schalter `"Von Statistik ausschließen"`; Option `"Erwartest du eine Rückzahlung?"` (V17 02:51–02:53). Kategorieauswahl unter `"Lebenshaltung"` (`"Biolebensmittel"`, `"Bäckerei"`, `"Getränke"`, `"Lebensmittel"` …) bzw. Hauptkategorien `"Bargeld"`, `"Finanzen"`, `"Freizeit & Lifestyle"`, `"Verkehr & Mobilität"`, `"Versicherungen"`, `"Wohnen & Haushalt"` (V17 02:56–03:03). Am Listenende `"Neue Kategorie hinzufügen"` → Maske `"Kategorie hinzufügen"` mit `"Speichern"` (V12 01:50–01:53).
- **Knöpfe und Gesten:** `"Speichern"` oben rechts.
- **Weg dorthin:** 3 Tipps ab B10 (Konto → Buchung → Kategorie); Kategorie ändern ca. 2 Tipps (V17), eigene Kategorie 2 Tipps (V12).
- **Belege:** V12 (01:50–01:53), V17 (02:51–03:09).

### B14: Nr. 1 – Bargeldkonto anlegen
- **Zweck:** Barausgaben abbilden (einzige belegte Handeingabe bei Nr. 1).
- **Inhalt nacheinander:** `"Erfasse deine Barausgaben"` mit `"Weiter"`; `"Wie viel Geld hast du noch in deinem Geldbeutel?"` mit Ziffernblock; Knopf `"Bargeldkonto erstellen"`.
- **Weg dorthin:** B7 → `"BargeldKonto"`; auf B10 auch Zeile `"Bargeldkonto"` `"Jetzt hinzufügen"` (V5 03:16).
- **Zahl der Tipps:** 4 ab B7 (V1).
- **Lücke/Widerspruch:** Wie eine einzelne Barausgabe danach erfasst wird, zeigt kein Video. V11 sagt ausdrücklich: `"Verwendest du Bargeld, kann die Software diese Beträge nicht analysieren und einer Kategorie zuordnen."` (02:25).
- **Belege:** V1 (04:55–05:00), V5 (03:16), V11 (02:25), V22 (02:38).

### B15: Nr. 1 – Budgets-Übersicht
- **Zweck:** Einstieg in Budgets.
- **Inhalt:** Titel `"Budgets"`; Erklärtext `"Setze dir selbst Ausgabenlimits, die direkt in deiner Statistik berücksichtigt werden und kontrolliere so deine Ausgaben."`; Liste `"Vorschläge"` (`"Täglicher Bedarf"`, `"Restaurants & Bars"`, `"Mobilität"`); unten grüner Knopf `"Neues Budget erstellen"`.
- **Weg dorthin:** 1 Tipp ab B10 (`"+ Erstes Budget erstellen"` bzw. `"Alle anzeigen >"`).
- **Belege:** V1 (06:41–06:52), V2 (05:49–06:09), V3 (00:38–00:50).

### B16: Nr. 1 – Neues Budget (Formular)
- **Zweck:** Budget festlegen.
- **Inhalt von oben nach unten:** `"Name"`; `"Symbol"` (Fenster `"Symbol wählen"` mit `"Fertig"`); `"Kategorien"` (Hauptkategorie aufklappen, Unterkategorien an-/abwählen, `"Fertig"`); `"Tags"`; `"Empfänger"` (`"Alle auswählen"`); `"Konten"`; `"Typ"` (`"Alle Buchungen"`); `"Umbuchungen"` (`"Smarte Logik"`); unten Anzeige `"50 passende Buchungen gefunden"`; grüner Knopf `"Speichern"`.
- **Weg dorthin:** 2 Tipps ab B10.
- **Belege:** V1 (06:56), V2 (06:12–06:50), V3 (00:51–02:08).

### B17: Nr. 1 – Budget-Assistent (Art, Höhe, Zeitraum)
- **Zweck:** Budget in drei Fragen fertigstellen.
- **Inhalt (Seiten):**
  1. `"Art des Budgets"` – `"Wie möchtest Du dein Budget nutzen?"`: Kachel `"Budget zur monatlichen Ausgabenkontrolle"` (`"Eignet sich perfekt, um z.B. deine Lebensmittel- oder Restraurantkosten zu kontrollieren."`, Tippfehler im Original) oder `"Sparbudget für planbare Ausgaben"` (`"So sparst du jeden Monat Geld, um z.B. unregelmäßige Kosten für Kleidung oder deinen nächsten Urlaub zu bezahlen."`); `"Weiter"` (V22 04:20).
  2. `"Höhe des Budgets"`: Betrag (z. B. 200,00 €) mit kleinem Balkendiagramm der Vormonate; `"Weiter"` (V1 07:17, V3 02:40).
  3. `"Betrachtungszeitraum des Budgets"`: `"1. des Monats"` oder `"Pro Gehalt"`; Knopf `"Budget erstellen"` (V3 02:48).
- **Weg dorthin:** ab B10 3 Tipps bis Seite 1 (mit Formular B16).
- **Belege:** V1 (07:07–07:27), V2 (06:51–07:27), V3 (02:09–02:55), V22 (04:20–04:24).

### B18: Nr. 1 – Budget-Detail
- **Zweck:** Stand eines Budgets im Monat und im Verlauf.
- **Inhalt von oben nach unten:** `"< Zurück"`, `"Bearbeiten"`; Symbol und Name (`"Lebensmittel"`); Karte aktueller Monat `"191 € verfügbar"` (grüner Balken) von `"200,00 €"`, `"Budgethöhe 200,00 €"`, `"Korrektur 0,00 €"`; `"Deine letzten 12 Monate"` (Monatsbalken); `"Vergangene Monate"` mit z. B. `"-26 € Überschritten"` (rot) und `"17 € verfügbar"` (grün).
- **Weg dorthin:** 1 Tipp ab B10 (Budget-Kreis); erscheint auch automatisch nach `"Budget erstellen"`.
- **Belege:** V3 (02:55–04:20), V14 (04:30–04:58).

### B19: Nr. 1 – Verträge
- **Zweck:** Automatisch erkannte Fixkosten mit Summe.
- **Inhalt von oben nach unten (neueste Fassung):** Filterleiste waagerecht wischbar `"Alle"`, `"Wohnen"`, `"Versicherungen"`, `"Sparen"`, `"Einnahmen"`, `"Freizeit"`, `"Lifestyle"`, `"Sonstiges"` (V2 08:29; V14: `"Alle"`, `"Wohnen"`, `"Versicherungen"`, `"Sparen"`, `"Abos"`); Hinweis `"Ich habe 6 Verträge erkannt, bei denen ich mir nicht sicher bin."` mit `"Verträge prüfen"`; Summenkarte `"Ausgaben für Verträge"` `"Ø 764 € / Monat"` mit `"Details >"`; Liste nach Rhythmus `"Monatlich (8)"` mit Logo, Name, Betrag (z. B. `"Deutsche Bahn"` 49,00 €, `"Deutsche Telekom"` 45,90 €), Eintrag `"Unkategorisiert"` mit `"Ist das richtig erkannt?"`.
- **Knöpfe und Gesten:** Vertrag antippen → B21; `"Verträge prüfen"` → B20; `"+ Vertrag hinzufügen"` (V22).
- **Weg dorthin:** 1 Tipp (Reiter „Verträge“).
- **Unterschiede innerhalb Nr. 1:** V15/V17 (2018–2020): Filter `"Monatlich"`, `"Vierteljährlich"`, `"Jährlich"`; Erkennung aus 18 Monaten (V17 03:46). V12/V19/V1/V22 (2021–2022): `"Alle Verträge"`, `"Versicherungen"`, `"Wohnen & Haushalt"`; Summe `"Ausgaben für Verträge pro Monat: 1.102 €"` bzw. `"Fixkosten gesamt"`; V22 gruppiert nach Kategorie (`"Energie (1)"`, `"Telekommunikation (3)"`) mit Fußzeile `"Basierend auf Buchungen seit: 04/2021"`. V4 (Werbegrafik): Wischen nach links → `"Kündigen?"` → `"Vertrag gekündigt!"` (00:37).
- **Unterschiede Nr. 2/3:** Keine eigene Vertragsseite. Nr. 2 legt Fixkosten als Kategoriegruppe `"Bills"` mit Ziel und Fälligkeit an (`"monthly, by the 1st"`, V10 02:20); Nr. 3 nutzt wiederkehrende Buchungen (B42).
- **Belege:** V1 (10:44–13:43), V2 (08:29), V11 (01:42–02:54), V12 (02:26), V14 (01:35–02:02), V15 (03:49–04:01), V17 (03:46–03:51), V19 (04:47), V22 (03:20).

### B20: Nr. 1 – Verträge prüfen (Ja/Nein-Fragen)
- **Zweck:** Erkannte regelmäßige Zahlungen bestätigen.
- **Inhalt:** Je Buchung eine Karte `"Ist diese Buchung regelmäßig?"` mit grünem `"Ja"` und `"Das ist kein Vertrag"`; am Ende `"Vielen Dank für deine Hilfe"` mit `"Beenden"`.
- **Weg dorthin:** 1 Tipp ab B10 (Hinweis `"Zu deinen Verträgen"` / `"Los geht's"`) bzw. `"Verträge prüfen"` in B10/B19.
- **Zahl der Tipps:** 1 je Vertrag (V15: 12 Entscheidungen) + 2.
- **Stolperstein:** Fehlerkennung (jährlicher Amazon-Einkauf als Vertrag, V15 03:26).
- **Belege:** V15 (02:51–03:44); Hinweiskarten in V1 (03:35), V2 (08:29), V5 (02:37), V14 (01:35).

### B21: Nr. 1 – Vertragsdetail und Vertrag hinzufügen
- **Zweck:** Einzelnen Vertrag ansehen und handeln.
- **Inhalt:** Betrag (z. B. `"E·ON"` 87,00 €/Monat), Turnus, Kategorie (`"Strom"`); Knöpfe `"Bei Vertrag sparen"` und `"Vertrag kündigen"` (V12 02:31); `"Vertragswecker aktivieren"` (V1 11:58); Hinweise `"Preis erhöht"` / `"Vertrag verlängert"` (V1 11:03). Von Hand: `"Vertrag hinzufügen"` → Buchung wählen oder Name, Kategorie, Turnus, Betrag, Nächste Abbuchung, Konto → `"Vertrag speichern"` (V1 11:19).
- **Weg dorthin:** 2 Tipps ab B10.
- **Belege:** V1 (11:03–12:21), V12 (02:31), V17 (04:41), V22 (03:20).

### B22: Nr. 1 – Vertrag kündigen
- **Zweck:** Kündigung direkt aus der App versenden.
- **Inhalt nacheinander (V17, 2018):** Kündigungszeitpunkt (`"Zum nächstmöglichen Zeitpunkt"` vorgewählt) und Kundendaten, `"Weiter"`; Versandweg `"Kündigung per Fax"` (kostenlos, mit Sendeprotokoll) oder `"Kündigung per Mail"`; roter Knopf `"Jetzt kündigen"`; Abfrage `"Willst du diesen Vertrag wirklich kündigen?"` → `"JA"`; Bestätigung `"Super, deine Kündigung wird versendet"`.
- **Weg dorthin:** 3 Tipps ab B10 (Verträge → Vertrag → `"Vertrag kündigen"`).
- **Zahl der Tipps:** ca. 6 ab B19 (V17). Werbung verspricht „mit einem Fingertipp“ (V18 01:57, V23 00:33–00:34).
- **Lücke:** Neuere Fassung dieses Ablaufs nicht im Video.
- **Belege:** V17 (04:41–04:56); Werbegrafik V4 (00:37), V23 (00:30–00:35).

### B23: Nr. 1 – Analysen
- **Zweck:** Auswertungen als Diagramme.
- **Inhalt (gezeigte Kacheln):** `"Wie entwickelt sich dein Vermögen?"` (Linie mit Prognose `"Trend"`); `"Wo gibst du dein Geld aus?"` und `"Verteilung aller Ausgaben"` (Ring, Summe in der Mitte, z. B. `"21.757 € 2024"`); `"Wohin fließt dein Geld?"`; `"Konsumausgaben"` (Wochenbalken); `"Täglicher Bedarf"`, `"Was kostet dich dein Auto?"`, `"Wie viel gibst du aus für: Lebensmittel"` (Monatsbalken mit `"Trend +30 €"`); `"Entwicklung über Zeit"`; `"Hauptkategorien"` mit Summen; `"Ausgabenverlauf Verkehr & Mobilität"` (Quartalssäulen mit gepunkteter Trendlinie, V22 04:07); `"Durchschnittliche Ausgaben pro Monat"` (Plus, V14 02:04); `"Dein Verlauf"` mit grünen Haken (Einnahmen > Ausgaben) und roten Kreuzen je Monat (V1 06:11).
- **Neue Analyse anlegen (V1 14:58):** `"Darstellung der Analyse"` mit drei Symbolen Säulen, Ring, Linie.
- **Gratis-Grenze:** 1 eigene Analyse (V14 02:07), Analysen der letzten 3 Monate (V1 15:20); sonst B9.
- **Weg dorthin:** 1 Tipp (Reiter „Analysen“).
- **Unterschiede:** In V5 (2022) liegt der Vermögensverlauf noch unter „Analyse“, ab V2/V14 im Reiter „Vermögen“ (B24). Nr. 2: B39; Nr. 3: nur Kreisdiagramm (B43).
- **Belege:** V1 (06:11, 13:53–15:20), V2 (09:18, 10:39), V5 (04:27–05:00), V11 (01:42–02:11), V12 (01:35, 02:56), V14 (02:04–02:37), V22 (04:07).

### B24: Nr. 1 – Vermögen
- **Zweck:** Gesamtvermögen und Rücklage.
- **Inhalt:** `"Wie entwickelt sich dein Vermögen?"` (Linie nach Monaten oder Quartalen Q1–Q4, z. B. 6.084 €, `"Trend 813 €"`); `"Verteilung deines Vermögens"` (Ring Girokonto/Depot); `"Fülle deinen Notgroschen für schlechte Zeiten"` (Ring bzw. Balken zum Notgroschen-Ziel); ältere Karte `"Super, du hast deinen Notgroschen aufgefüllt!"` (V5 04:37).
- **Weg dorthin:** 1 Tipp (Reiter „Vermögen“, neueste Fassung).
- **Belege:** V2 (12:41–13:35), V5 (04:35–04:37), V14 (03:39–04:13).

### B25: Nr. 1 – Versicherung / Schutz
- **Zweck:** Erkannte Versicherungen und Empfehlungen; Vermittlung.
- **Inhalt:** `"Deine Versicherungen"` und `"Deine Empfehlungen"` (V14 03:17); Gruppen `"Bereits in Eigentum (1)"`, `"Gesetzlich & Leben (2)"`, `"Sonstiges (1)"`, Knopf `"Vertragsdetails anfordern"`, Frage `"Welche Versicherung ist das?"` mit `"KFZ"`, `"Hausrat"`, `"Unfall"` (V22 04:43); Karte `"Versicherungsservice"` – `"Rechtsschutz"`, `"Concordia"`, `"663,72 € jährlich"`, `"Geschützt"` (V24 00:04); Start des Bedarfschecks `"Los geht's"` (V2 11:01).
- **Weg dorthin:** 1 Tipp (Reiter „Versicherung“).
- **Stolpersteine (mehrfach belegt):** `"Vertragsdetails anfordern"` bzw. der Versicherungsservice erteilt Finanzguru ein Maklermandat (V1 13:04–13:26, V18 02:19–02:30, V19 08:00–09:31, V24 00:27–00:55). Empfehlung einer Zahnzusatzversicherung, obwohl schon eine gelistet ist (V14 03:17–03:26).
- **Belege:** V1 (13:04), V2 (11:01), V14 (03:17), V22 (04:43–04:52), V24 (00:04–00:55).

### B26: Nr. 1 – Versicherungs-Bedarfscheck
- **Zweck:** Lebenslage abfragen und Versicherungen empfehlen.
- **Inhalt (9 Seiten, Zähler „x/9“):** `"Wie ist dein Familienstand?"`; `"Wann hast du Geburtstag?"`; `"Was machst du beruflich?"`; `"Wie bist du krankenversichert?"`; `"Wo wohnst du aktuell?"`; `"Planst du eine Immobilie zu kaufen?"`; `"Hast du eines der folgenden Hobbys?"`; `"Was besitzt du?"`; `"Wie bist du zu erreichen?"` (Feld `"Mobilfunknummer"`, `"Überspringen"` / `"Weiter"`). Ergebnis `"Dein Bedarf wurde ermittelt"` mit `"Ergebnis ansehen"`.
- **Weg dorthin:** 2 Tipps ab B10.
- **Stolperstein:** Telefonnummer wird für Rückruf abgefragt (V2 11:37).
- **Belege:** V2 (11:01–11:51).

### B27: Nr. 1 – Tipps (Reiter, ältere Fassung)
- **Zweck:** Spar- und Angebotskarten.
- **Inhalt (7 Karten, V17):** Stromwechsel-Angebot; `"Du hast in den letzten 12 Monaten 28,85 € für Barentnahmen bezahlt. Kennst du schon alle Möglichkeiten im In- und Ausland Bargeld kostenlos abzuheben?"`; Notgroschen-Rechner; Nebenkostenabrechnung; Reise-Tipps; Vertragswecker; Feedback-Aufruf.
- **Weg dorthin:** 1 Tipp (Reiter „Tipps“, 2018). In neueren Fassungen als Bereich „Tipps“ auf B10; Reiter „Angebote“ (V12) und „Missionen“ (V1) ohne gezeigten Inhalt.
- **Belege:** V16 (01:41), V17 (05:10–06:10); Werbung BahnCard-Tipp V23 (00:41–00:48).

### B28: Nr. 1 – Mehr / Einstellungen
- **Zweck:** Konto, Banken, Daten und Darstellung.
- **Inhalt von oben nach unten (V5, 2022):** `"DEIN BENUTZERKONTO"`: `"Finanzguru Plus"` (Krone), `"Profil bearbeiten"` (`68%`), `"Versicherungsservice"`, `"Mitteilungen verwalten"`, `"Code einlösen"`, Knopf `"Freunde werben"`; `"BUCHUNGEN"`: `"Tags"`, `"Buchungen exportieren"` (Excel); `"BANKVERBINDUNGEN"`: Bank mit `"1 Konten verknüpft"`, `"Bankverbindung hinzufügen"`; `"APP-EINSTELLUNGEN"`: `"Automatisch wählen"`, `"Beträge ausblenden"`; `"SUPPORT"`: `"Frage stellen"`. V1 ergänzt `"Erscheinungsbild"` mit `"Dunkle Darstellung"`, `"Idee vorschlagen"`, `"Sicherheit & Datenschutz"`, `"Rechtliche Hinweise"`, `"Ausloggen"`. V16/V17 (2018): `"Mitteilungen"`-Schalter `"Lass dich zu deinem Gehaltseingang sowie frei verfügbarem Einkommen benachrichtigen"`; `"Frage stellen"` mit `"Häufige Fragen"`, `"Per WhatsApp"`, `"Per E-Mail"`.
- **Weg dorthin:** 1 Tipp (Reiter „Mehr“) in Fassungen bis 2024; neueste Fassung über Profil-Symbol oben rechts auf B10 (Inhalt dort nicht geöffnet, V2 05:00).
- **Belege:** V1 (03:21, 16:35–17:53), V5 (02:58–03:07), V16 (01:41), V17 (06:22–06:45).

### B29: Nr. 1 – Profil bearbeiten
- **Zweck:** Persönliche Daten.
- **Inhalt:** Vorname, Nachname, Straße, Hausnummer, Postleitzahl, Stadt, Geburtsdatum, E-Mail; roter Knopf `"Benutzerkonto löschen"` (V17 06:26).
- **Weg dorthin:** 2 Tipps (Mehr → `"Profil bearbeiten"`).
- **Belege:** V1 (16:39), V17 (06:26).

### B30: Nr. 2 – Registrierung und Testzeit (Web)
- **Zweck:** Konto anlegen und Testzeit starten.
- **Inhalt:** Website `"Bad at money? YNAB can help."` (Schlecht im Umgang mit Geld? YNAB kann helfen.) mit `"Start Your Free Trial"` (Starte deine kostenlose Testversion); Seite `"Start your free trial today"` mit E-Mail, Passwort, `"Try YNAB free for 34 days"` (34 Tage gratis), `"No credit card required!"` (Keine Kreditkarte nötig), `"Continue with Apple"`, `"Continue with Google"`.
- **Preise:** in keinem Video gezeigt.
- **Weg dorthin:** Browser → 1 Klick.
- **Unterschiede:** Nr. 1 7 Tage Probezeit nach Bank-Einrichtung (B9); Nr. 3 ohne Bezahlseite, nur `"Remove Ads"` (B45).
- **Belege:** V13 (00:15–01:29), V9 (12:40, 28:43).

### B31: Nr. 2 – Einrichtungs-Fragebogen („Make your plan“)
- **Zweck:** Kategorien passend zum Leben vorschlagen.
- **Inhalt (Seiten):** 1. `"Let's get started. … What should we call you?"` (Wie sollen wir dich nennen?), Feld `"Name"`; 2. `"How did you hear about us?"` (Wie hast du von uns gehört?); 3. `"What brings you to YNAB today?"` (Was führt dich zu YNAB?) – u. a. `"Get out of debt"`, `"Manage money with my partner"`, `"Simplify my finances"`, `"Feel more in control"`; 4. Zwischenseite `"87% of YNAB users report an increase of net worth over time."` (87 % berichten von wachsendem Vermögen); 5. `"Build your plan"` (Erstelle deinen Plan); 6. `"Who's in your household?"` (Wer gehört zum Haushalt?) – `"Myself"`, `"My partner"`, `"Other adults"`, `"Teens"`, `"Kids"`, `"Pets"`; 7. `"Tell us about your home"` – `"I rent"`, `"I own"`, `"Other"`; 8. `"Do you currently have any debt?"` (Hast du Schulden?); 9. Zwischenseite `"Get out of debt, and stay out!"`; 10. `"How do you get around?"` (Wie bewegst du dich fort?) – `"Car"`, `"Rideshare"`, `"Bike"`, `"Motorcycle"`, `"Walk"`, `"Public transit"`; Ladebild `"Your categories are being built..."` (Deine Kategorien werden erstellt). Danach Leiste `"Step 1 of 3: Personalize your plan"`, `"Step 2 of 3: Add accounts"`, `"Step 3 of 3: Fund categories"`.
- **Weg dorthin:** automatisch nach B30.
- **Stolperstein:** Nutzer klicken bei langem Laden hektisch (V13 01:58).
- **Belege:** V13 (02:11–03:21).

### B32: Nr. 2 – Neues Budget anlegen
- **Zweck:** Weiteres Budget (Plan) anlegen.
- **Inhalt:** `"Budget Name"`, `"Currency"` (Währung), `"Number Format"` (Zahlenformat), `"Currency Placement"` (Stellung des Währungszeichens), `"Date Format"` (Datumsformat); Web-Hinweis `"Budgets are always shared with your group manager."`; Knopf `"Create"` (App) bzw. `"Create Budget"` (Web).
- **Weg dorthin:** App 3 Tipps (Drei-Punkte-Menü → `"Open Budget"` → `"New"`), dann 2 Tipps; Web 3 Klicks.
- **Belege:** V9 (01:08–01:09), V10 (00:12–00:28).

### B33: Nr. 2 – Plan-Hauptseite („Budget“/„Plan“)
- **Zweck:** Zentrale Seite: Wie viel Geld ist noch keiner Aufgabe zugewiesen, wie viel ist je Kategorie verfügbar.
- **Inhalt von oben nach unten (App, V10):**
  1. Kopf: Drei-Punkte-Menü links, Monat `"Oct 2024"` mit Pfeilen, Stift rechts.
  2. Banner: grün `"$13,550.00"` `"Ready to Assign"` (Bereit zum Zuweisen) mit `"Assign Money"`; rot `"-$498.26"` `"Assigning more than you have"` (Du weist mehr zu, als du hast); fertig `"$0.00"` `"All Money Assigned"` (Alles Geld zugewiesen) mit Haken.
  3. Karte `"Add your account balance"` (Füge deinen Kontostand hinzu) mit `"Add Balance"` (bei neuem Plan).
  4. Kategoriegruppen `"Bills"` (Rechnungen), `"Frequent"` (Häufig), `"Non-Monthly"` (Nicht monatlich), `"Goals"` (Ziele), `"Quality of Life"` (Lebensqualität), eigene Gruppen.
  5. Spalten `"Assigned"` (Zugewiesen) und `"Available to Spend"` (Verfügbar zum Ausgeben); Ziel-Text je Kategorie (`"monthly, by the 1st"`).
  6. Bei Minus oben `"Cover Overspending"` (Überbuchung decken) → B37.
- **Web-Fassung (V9, V13):** Seitenleiste `"Budget"` (2025) bzw. `"Plan"` (2026), `"Reflect"`, `"All Accounts"`, Kontenliste, `"+ Add Account"`, `"Bank Connections"`; Filter `"All"`, `"Underfunded"` (Unterdeckt), `"Overfunded"`, `"Money Available"`, `"Snoozed"`; `"+ Category Group"`, `"Undo"`, `"Redo"`, `"Recent Moves"` (Letzte Verschiebungen); Spalten `"CATEGORY"`, `"ASSIGNED"`, `"ACTIVITY"` (Ausgaben), `"AVAILABLE"`; rechts Detailfeld mit `"Target"`, `"Auto-Assign"`, `"You've met your target!"`; `"+ Add Member"` (2026).
- **Farben:** Grün gedeckt, Gelb Ziel nicht erreicht bzw. Kreditkarten-Minus, Rot echtes Minus (V9 81:04–84:27); grün `"Funded"` (V13 05:05).
- **Weg dorthin:** 0 Tipps.
- **Unterschiede:** Nr. 1 rechnet den Rest automatisch aus Bankdaten (B10/B11), Nr. 2 lässt jeden Betrag von Hand zuweisen und zeigt bewusst keine Vorschau künftigen Einkommens (V10 02:19). Neuere Benennung „Plan“ (V13, 2026) gilt gegenüber „Budget“ (V9).
- **Belege:** V9 (01:14, 03:26, 14:19, 35:07, 81:04), V10 (00:11–03:52), V13 (05:05).

### B34: Nr. 2 – Ziel festlegen („Target“)
- **Zweck:** Für jede Kategorie festlegen, wie viel wann gebraucht wird.
- **Inhalt:** Rhythmus `"Weekly"`, `"Monthly"`, `"Yearly"`, `"Custom"`; `"I need"` (Ich brauche) Betrag; `"By"` (Bis zum) Tag, z. B. `"1st"`; `"Next month I want to"` (Nächsten Monat möchte ich): `"Set aside another $…"` (Weitere … zurücklegen) oder `"Refill up to $…"` (Auffüllen bis …); Knopf `"Save Target"`; danach gelber Knopf `"Assign $1,000.00 to meet your target"` (Zuweisen, um Ziel zu erreichen).
- **App:** nach Neuanlage Ansicht `"Set Targets"`, Gruppen per `+` und Zieh-Griff ordnen, `"Next"` (V10 00:29–02:17).
- **Weg dorthin:** 2 Tipps ab B33 (Kategorie → `"Create Target"`).
- **Stolpersteine:** Unterschied „Set aside another“ / „Refill up to“ verwirrt (V13 03:40); Ziel weist noch kein Geld zu (V13 05:40); Jahresziel braucht richtigen Fälligkeitsmonat (V9 42:19).
- **Belege:** V9 (33:35–46:00), V10 (00:29–02:17), V13 (04:15–05:40).

### B35: Nr. 2 – Konto hinzufügen
- **Zweck:** Bank verknüpfen oder Konto von Hand führen.
- **Inhalt:** Wahl `"Linked"` (Verknüpft) / `"Unlinked"` (Nicht verknüpft) bzw. `"Add an Unlinked Account"`; `"Give it a nickname"` (Spitzname); `"What type of account are you adding?"` – `"Checking"`, `"Savings"`, `"Cash"` (Bargeld, unter `"Cash Accounts"`), `"Credit Card"` …; `"What is your current account balance?"` (Aktueller Kontostand); `"Next"`; `"Success!"` mit `"Done"`; `"Add Another"` (Weiteres hinzufügen).
- **Weg dorthin:** 1 Tipp ab B33 (`"Add Balance"` bzw. `"+ Add Account"`).
- **Zahl der Tipps:** ca. 6 für ein Konto von Hand (V10, V13).
- **Bargeld:** Konto `"Wallet"` vom Typ `"Cash"` als `"Unlinked"` (V9 09:04–09:37).
- **Belege:** V9 (01:18–09:37), V10 (02:19–02:54), V13 (04:46–05:48 bzw. 09:42–11:25).

### B36: Nr. 2 – Geld zuweisen („Assign Money“)
- **Zweck:** Vorhandenes Geld auf Kategorien verteilen, bis 0 übrig ist.
- **Inhalt:** `"Auto-Assign by..."` (Automatisch zuweisen nach) mit `"Underfunded"`, `"Assigned Last Month"`, `"Spent Last Month"`, `"Average Assigned"`, `"Average Spent"`; manuell Beträge je Kategorie über Ziffernfeld; Banner zählt rückwärts; unten `"Save Assignments"` (Zuweisungen speichern).
- **Weg dorthin:** 1 Tipp ab B33.
- **Zahl der Tipps:** ca. 3–5 (V10).
- **Belege:** V9 (49:17, 54:14–60:30, 99:34), V10 (02:56–03:56), V13 (05:40).

### B37: Nr. 2 – Überbuchung decken („Cover Overspending“)
- **Zweck:** Minus einer Kategorie sofort ausgleichen.
- **Inhalt:** Kategorie rot (`"Eating Out: -$34.00"`); Liste `"Cover overspending from"` (Decken aus); Betrag bzw. Schieberegler; Erfolgsmeldung `"Way to go!"` (Super gemacht!) mit Pokal.
- **Weg dorthin:** 1 Tipp ab B33.
- **Zahl der Tipps:** 2 (V10).
- **Unterschiede:** Nr. 3 zeigt Überschreitung nur an (`"Excess"`, B44); Nr. 1 färbt Vormonate rot (B18), bietet aber kein Ausgleichen.
- **Belege:** V9 (82:00), V10 (04:15–04:28).

### B38: Nr. 2 – Transaktion erfassen
- **Zweck:** Ausgabe oder Einnahme von Hand eintragen.
- **Inhalt (App, V10):** Betrag über Ziffernblock (`"-$134.00"`); Umschalter `"- Outflow"` (Ausgabe) / `"+ Inflow"` (Einnahme); `"Payee"` (Empfänger); `"Category"` (bei Einnahme `"Ready to Assign"`); `"Account"`; Datum; `"Memo"` (Notiz); blauer Knopf `"Save"`.
- **Web (V9, V13):** im Konto `"+ Add Transaction"`, Spalten `"ACCOUNT"`, `"DATE"`, `"PAYEE"`, `"CATEGORY"`, `"MEMO"`, `"OUTFLOW"`, `"INFLOW"`, `"Save"`.
- **Weg dorthin:** 1 Tipp (mittlerer Reiter `"Transaction"`).
- **Zahl der Tipps:** ca. 7 (V10, V9).
- **Belege:** V9 (61:01, 71:15, 90:00), V10 (04:03–04:14), V13 (05:54).

### B39: Nr. 2 – Reflect (Auswertungen)
- **Zweck:** Rückblick auf Ausgaben und Vermögen.
- **Inhalt:** `"Spending Breakdown"` (Ring nach Kategorien, `"Total Spending"`); `"Spending Trends"` (Linie, `"Average Monthly Spending"`); `"Net Worth"` (Balken Vermögen/Schulden); `"Income v Expense"` (Tabelle Einnahmen gegen Ausgaben); `"Age of Money"` (Alter des Geldes in Tagen, ab 10 Buchungen).
- **Weg dorthin:** 1 Klick (Reiter „Reflect“). In der App (V10) nur als Reiter genannt, nicht geöffnet.
- **Belege:** V13 (04:58–05:43).

### B40: Nr. 3 – Trans. (Startseite)
- **Zweck:** Buchungsliste des Monats mit Summen.
- **Inhalt von oben nach unten:** Lupe, Titel `"Trans."`, Stern, Plus- bzw. Notiz-Symbol; Monat `"< Jul 2025 >"`; Unter-Reiter `"Daily"`, `"Calendar"`, `"Monthly"`, `"Total"`, `"Note"` (V8, Android 2026); Summenzeile `"Income"` (Einnahmen), `"Exp."`/`"Expenses"` (Ausgaben), `"Total"` (Saldo); Liste nach Tagen mit Kategorie, Unterkategorie, Notiz, Konto, Betrag; leer: `"No data available"` (Keine Daten verfügbar) mit Bild; runder Plus-Knopf unten rechts; Werbebanner unten.
- **Farben:** Blau Einnahmen, Orange/Rot Ausgaben, Weiß Umbuchungen (V8 04:50–05:15).
- **Knöpfe und Gesten:** Plus → B41; Eintrag gedrückt halten → Mülleimer → `"Want to delete 1(s)?"` → `"YES"` (3 Tipps, V8 03:08).
- **Weg dorthin:** 0 Tipps (App öffnet ohne Einrichtung direkt hier, V6 00:17).
- **Unterschiede innerhalb Nr. 3:** Unter-Reiter iPhone 2025 (V6): `"Daily"`, `"Calendar"`, `"Monthly"`, `"Summary"`, `"Description"`; Android 2021 (V7): `"Daily"`, `"Calendar"`, `"Weekly"`, `"Monthly"`, `"Total"`; Android 2026 (V8): `"Daily"`, `"Calendar"`, `"Monthly"`, `"Total"`, `"Note"`. Ob iPhone und Android bewusst abweichen, ist nicht belegt.
- **Belege:** V6 (00:17, 01:14), V7 (01:15), V8 (00:34, 03:08, 04:50).

### B41: Nr. 3 – Eingabe-Formular
- **Zweck:** Ausgabe, Einnahme oder Umbuchung erfassen.
- **Inhalt von oben nach unten:** Reiter `"Income"` (Einnahme), `"Expense"` (Ausgabe, vorgewählt), `"Transfer"` (Umbuchung); oben rechts `"Rep./Inst."` (Wiederholung/Raten); Felder `"Date"`, `"Amount"` (Ziffernblock wie Taschenrechner), `"Category"` (Kachelgitter unten: `"Food"`, `"Social Life"`, `"Pets"`, `"Transport"`, `"Culture"`, `"Household"`, `"Apparel"`, `"Beauty"`, `"Health"`, `"Education"`, `"Gift"`, `"Other"`), `"Account"` (Reiter `"Cash"`, `"Bank Accounts"`, `"Card"`), `"Note"`, `"Description"` mit Kamera-Symbol für Belegfoto; bei Umbuchung `"From"`, `"To"`, `"Fees"` (Gebühren, werden als Ausgabe gebucht); Knopf `"Save"`.
- **Knöpfe und Gesten:** Stift im Kategoriegitter → Unterkategorien → `+` → `"Add"` mit `"Save"` (V6 00:48, V8 01:31). Nach `"Save"` zurück zur Tagesliste.
- **Weg dorthin:** 1 Tipp ab B40.
- **Zahl der Tipps:** Ausgabe ca. 9 ohne Freitext (V8); ca. 12–15 mit Kategorie-Bearbeitung (V6); Umbuchung ca. 23 mit Text (V8).
- **Unterschiede:** Nr. 2 erfasst über einen eigenen Reiter (B38, ca. 7 Tipps); Nr. 1 zeigt keine Einzel-Handeingabe (B14).
- **Belege:** V6 (00:21–01:14), V7 (02:25–04:06), V8 (00:56–04:45).

### B42: Nr. 3 – Wiederholung („Rep./Inst.“)
- **Zweck:** Fixkosten und Gehalt wiederkehrend anlegen.
- **Inhalt:** Fenster `"Repeat"` mit `"Nothing"`, `"Every Day"`, `"Every Week"`, `"Every 2 weeks"`, `"Every 4 weeks"`, `"Every Month"`, `"The end of the month"`, `"Every 2 Month"`, `"Every 3 Month"`, `"Every 4 Month"`, `"Every 6 Month"`, `"Annually"`; nach `"Save"` Abfrage `"Do you want to save it as a repeat?"` → `"YES"`; Eintrag zeigt danach `"Cash (Every Month)"`.
- **Weg dorthin:** 2 Tipps ab B40.
- **Zahl der Tipps:** ca. 9 für eine wiederkehrende Ausgabe (V7).
- **Belege:** V7 (02:49–04:09).

### B43: Nr. 3 – Stats
- **Zweck:** Ausgaben nach Kategorie.
- **Inhalt:** Kreisdiagramm mit Prozent (`"Food 50.6%"`, `"Household 29.8%"`); Zeitraum oben rechts `"Weekly"`, `"Monthly"`, `"Annually"`, `"Period"`.
- **Weg dorthin:** 1 Tipp (Reiter „Stats“).
- **Belege:** V8 (05:21–05:28).

### B44: Nr. 3 – Total-Seite mit Budget-Stand
- **Zweck:** Budget je Kategorie prüfen.
- **Inhalt:** Abschnitt `"Budget"` mit Gesamtbalken `"Total Budget"` und Balken je Kategorie; Prozent (z. B. `142%`, `300%`); bei Überschreitung ganz rot mit `"Excess $-2,400.00"` (Überschreitung).
- **Weg dorthin:** 1 Tipp ab B40 (Unter-Reiter `"Total"`).
- **Belege:** V7 (06:51–08:59), V8 (06:45, Hinweis `"You can check out the budget status in Trans. tab > Total page."`).

### B45: Nr. 3 – Settings/More und Configuration
- **Zweck:** Grundeinstellungen, auch Budgets.
- **Inhalt:** Raster `"Configuration"`, `"Accounts"`, `"Passcode"`, `"CalcBox"`, `"PC Manager"`, `"Backup"`, `"Feedback"`, `"Help"`, `"Recommend"`; unten `"Remove Ads"` (Werbung entfernen) (V8 07:20). Unter `"Configuration"`: `"Budget Setting"` (`+` → Kategorie → Betrag → `"Save"`), `"Repeat Setting"` → `"Timing of reflection"` (`"On the date"` / `"On the first day of every month"`), `"Carry-over Setting"` (Monatsübertrag, ab Werk `"OFF"`), `"Main Currency Setting"` → `"Change"` mit Wahl `"Data retention"` / `"Data initialization"` (Daten behalten / zurücksetzen).
- **Weg dorthin:** 1 Tipp (Reiter „Settings“ 2021 bzw. „More“ 2026), Configuration +1.
- **Stolpersteine:** Monatsübertrag tief versteckt und aus (V7 10:41); Währungswechsel kann alle Daten löschen (V8 07:31); keine Abmeldung auffindbar (V8 00:42).
- **Belege:** V7 (01:23–02:07, 04:28–05:32, 10:33–11:27), V8 (06:11–07:31).

---

## Menüleisten im Vergleich (Widersprüche nach Fassung)

| App | Fassung | Reiter von links nach rechts | Beleg |
| :--- | :--- | :--- | :--- |
| Nr. 1 | 2018 | Übersicht, Verträge, Tipps, Mehr | V16 (01:41), V17 (01:46–06:22) |
| Nr. 1 | um 2019/2020 | Übersicht, Verträge, Analysen, Profil | V15 (02:14) |
| Nr. 1 | um 2021 | Übersicht, Analysen, Verträge, Angebote, Mehr | V12 (01:38) |
| Nr. 1 | 2.37.0 (2022) | Buchungen, Verträge, Analysen, Schutz, Mehr | V22 (03:20, 04:52) |
| Nr. 1 | 2.42.12 (2022) | Übersicht, Analysen, Verträge, Missionen, Mehr | V1 (00:03–15:40) |
| Nr. 1 | 2022 | Übersicht, Verträge, Analyse, Versicherung, Mehr | V5 (02:37, 03:56) |
| Nr. 1 | Test 07/2024 | Übersicht, Buchungen, Analysen, Verträge, Mehr | V11 (02:05) |
| Nr. 1 | Juli 2024 | Übersicht, Verträge, Analysen, Absicherung, Vermögen | V3 (00:00) |
| Nr. 1 | **2.70.0 (neueste)** | **Übersicht, Verträge, Analysen, Versicherung, Vermögen** | V2 (05:00), V14 (00:00) |
| Nr. 2 | App Okt. 2024 | Budget, Reflect, Transaction, All Accounts, Help | V10 (04:05, 04:37) |
| Nr. 2 | Web 2025 / 2026 | Budget bzw. Plan, Reflect, All Accounts (Seitenleiste) | V9 (01:14), V13 (05:05) |
| Nr. 3 | Android 2021 | Trans., Stats, Accounts, Settings (+ schwebendes Plus) | V7 (01:15) |
| Nr. 3 | iPhone 2025 | Trans., Stats, Account, Budget, Settings | V6 (00:17) |
| Nr. 3 | Android 2026 | Trans., Stats, Accounts, More | V8 (00:34) |

V11 (2024) weicht von V3/V14 (gleicher Zeitraum) ab; möglicherweise ältere Bilder im Testbericht. Es gilt V2/V14. Bei Nr. 1 fehlt in der neuesten Fassung der Reiter „Mehr“; Einstellungen liegen hinter dem Profil-Symbol.

---

## Wege

### Weg 1: Erster Start bis zur Übersicht (Nr. 1)
B1 → `"Weiter"` → B2 (1–2 Seiten `"Weiter"`, `"Los geht's"`) → B3 (Wahl + `"OK"`) → B4 (2 Tipps, nur V15) → B5 (Auswahl + `"Weiter"`, nur V2) → B6 (E-Mail oder Apple) → B7 (Bank) → B8 (Zugang, Freigabe in Bank-App) → B9 (`"Nein danke"` oder Probezeit) → B10.
- **Gesamt:** ca. 8–9 Aktionen ohne Texteingabe plus E-Mail-Bestätigung (V1 01:29–05:01); V15 ca. 21 Tipps einschließlich Verträge-Prüfung (B20).

### Weg 2: Monatsrest ansehen und Vormonat vergleichen (Nr. 1)
B10 → `"Zur Statistik"`/`"Details"` (1 Tipp) → B11 → Pfeil links (1 Tipp) → Vormonat mit Balken.
- **Gesamt:** 2 Tipps (V16 01:28, V17 02:10). In der neuesten Fassung (V2) ohne Plus nur `"Freischalten"` → B9.

### Weg 3: Budget anlegen (Nr. 1)
B10 → `"+ Erstes Budget erstellen"` (1) → B15 → `"Neues Budget erstellen"` (1) → B16 (Name, Symbol, Kategorien, `"Speichern"`) → B17 (Art, Höhe, Zeitraum, `"Budget erstellen"`) → B18.
- **Gesamt:** ca. 8–9 Tipps (V1), ca. 14 (V2), ca. 26 mit allen Filtern (V3).

### Weg 4: Verträge prüfen und einen kündigen (Nr. 1)
B10 → `"Verträge prüfen"` (1) → B20 (1 Tipp je Vertrag, `"Beenden"`) → Reiter `"Verträge"` (1) → B19 → Vertrag (1) → B21 → `"Vertrag kündigen"` (1) → B22 (`"Weiter"`, Versandweg, `"Jetzt kündigen"`, `"JA"`).
- **Gesamt Kündigung:** ca. 6–7 Tipps ab B19 (V17 04:41–04:56); Prüfung 12 + 2 Tipps bei 12 Verträgen (V15).

### Weg 5: Bargeld einrichten (Nr. 1)
B10 → `"+ Konto hinzufügen"` (1) → B7 → `"Bargeldkonto"` (1) → B14 → `"Weiter"` (1) → Betrag → `"Bargeldkonto erstellen"` (1).
- **Gesamt:** 4–5 Tipps (V1 04:55–05:00). Wie danach eine einzelne Barausgabe gebucht wird: nicht belegt.

### Weg 6: Ersteinrichtung bis „alles zugewiesen“ (Nr. 2, App)
B32 (Menü → `"Open Budget"` → `"New"` → Name → `"Create"`) → B34 (`"Set Targets"`, Ziele, Gruppen, `"Next"`) → B35 (`"Add Balance"`, `"Unlinked"`, Name, Typ, Stand, `"Done"`) → B33 → B36 (`"Assign Money"`, Auto-Assign oder von Hand, `"Save Assignments"`).
- **Gesamt:** ca. 19 Tipps Einrichtung + 3–5 Tipps Zuweisung (V10 00:12–03:56). Web mit Fragebogen B30/B31: ca. 36–40 Klicks (V13).

### Weg 7: Ausgabe erfassen und Minus ausgleichen (Nr. 2)
Reiter `"Transaction"` (1) → B38 (Betrag, Empfänger, Kategorie, Konto, Notiz, `"Save"`) → B33 zeigt Kategorie rot → `"Cover Overspending"` (1) → B37 → Quellkategorie (1) → `"Way to go!"`.
- **Gesamt:** ca. 7 + 2 Tipps (V10 04:10–04:28).

### Weg 8: Ausgabe erfassen (Nr. 3)
B40 → Plus (1) → B41 (`"Expense"` vorgewählt, Betrag, Kategorie, Konto, Notiz) → `"Save"` (1) → B40 mit neuem Eintrag.
- **Gesamt:** ca. 9 Tipps ohne Freitext (V8 00:56–02:20); V6 12–15 mit Kategorie-Bearbeitung.

### Weg 9: Budget anlegen und Stand prüfen (Nr. 3)
Reiter `"Settings"` (1) → `"Configuration"` (1) → `"Budget Setting"` (1) → `+` → Kategorie → Betrag → `"Save"` (3 je Budget) → Reiter `"Trans."` (1) → Unter-Reiter `"Total"` (1) → B44.
- **Gesamt:** 10 Tipps für drei Budgets (V7 04:28–05:18) + 2 Tipps zum Prüfen (V7 06:51).

### Weg 10: Monatsübertrag einschalten (Nr. 3)
Reiter `"Settings"` (1) → `"Configuration"` (1) → nach unten wischen → `"Carry-over Setting"` (1) → `"ON"` (1) → Reiter `"Trans."` (1).
- **Gesamt:** 5 Tipps (V7 10:33–11:27). Danach erscheint im Folgemonat `"Carry-over"` als Einnahme.

---

## Lücken

- **Nr. 1, neueste Fassung (2.70.0):** Inhalt hinter dem Profil-Symbol (Einstellungen) nicht geöffnet; Statistik-Seite B11 nur in Fassungen 2018–2022 gezeigt; Kündigungsablauf B22 nur von 2018; Reiter „Missionen“ (V1) und „Angebote“ (V12) ohne Inhalt.
- **Nr. 1, Handeingabe:** Keine einzelne Ausgabe von Hand erfasst (nur Bargeldkonto anlegen, V1, und „Buchung vormerken“ als Knopf, V1/V22). Ob der Monatsrest im Gratis-Konto der neuesten Fassung sichtbar ist, ist nur indirekt belegt (V2: Banner „Freischalten“ statt Zahl).
- **Nr. 1, Abo kündigen:** Kein Video zeigt die Kündigung des eigenen Plus-Abos in der App (V21 aussortiert).
- **Nr. 2:** Preise nach der Testzeit; Bezahlseite in der App; Reiter „Help“ und „All Accounts“ in der App nicht geöffnet; „Reflect“ nur im Web; Einstellungen/Profil nicht gezeigt.
- **Nr. 3:** Reiter „Accounts“ (Kontenübersicht) nicht geöffnet; Ansichten „Calendar“, „Monthly“ nicht gezeigt; Kauf „Remove Ads“ bzw. Preise nicht gezeigt; Budget-Reiter der iPhone-Fassung (V6) nicht geöffnet; kein Einstieg/Fragebogen (App startet direkt).
- **Alle:** Wochenabo kommt in keinem Video vor. Ein Monatsrest-Widget für den Startbildschirm des Telefons ist nirgends belegt. Zeitmarken in V13 (Zähler bis 23:25 bei 06:50 Länge) sind widersprüchlich und vor Übernahme zu prüfen.
- **Ordner:** Video 20 fehlt; Video 21 aussortiert (zeigt Gemini, nicht die App).
