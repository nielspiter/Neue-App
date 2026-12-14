# Handfest · Video 46: Tutorial: Online-Banking mit sevdesk

Link: https://www.youtube.com/watch?v=QABOupsjJ1g · Zweck: Nr. 3 sevdesk: Bankkonto verbinden · ausgewertet 2026-12-14 19:22 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 25702 ein / 10417 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Dieses Dokument enthält die detaillierte Auswertung des YouTube-Videos Nr. 46 zur Integration in das Projekt-Repository unter `docs/leitbild/videos/Handfest/`.

---

## Steckbrief

*   **Länge:** 04:34
*   **Sprache:** Deutsch
*   **Art:** Tutorial / Software-Rundgang
*   **Sichtbares Datum oder App-Fassung:** Buchungstage im Video verweisen auf Oktober 2024 (z. B. 21.10.2024 [00:02]). Die App-Fassung wird nicht explizit genannt.
*   **Gerät:** Web-Anwendung im Desktop-Browser (sichtbar an der Adresszeile `my.sevdesk.de` [00:02]).
*   **Welche App(s) gezeigt werden:** sevdesk (Web-Version).

---

## Prüfung

Die ersten drei im Video sichtbaren markanten Elemente zur Identifikation des korrekten Materials:
1.  **00:00** – Roter Bildschirmhintergrund mit dem orangefarbenen, dreisäuligen `"sevdesk"`-Logo im Zentrum.
2.  **00:02** – Das geöffnete sevdesk-Dashboard im Bereich `"Bank"` mit der Überschrift `"Kontokorrent"`, einem Kontostand von `"-88,47 €"` und zwei offenen Transaktionen.
3.  **00:20** – Das Overlay-Fenster `"Bankkonto / Verrechnungskonto"` mit dem Suchfeld `"Bank suchen"` und den Kacheln bekannter Banken (Qonto, Sparkasse, PayPal etc.).

---

## Befunde

### Menüleiste (Namen und Reihenfolge der Reiter)
Die linke, vertikal angeordnete Hauptmenüleiste zeigt folgende Einträge von oben nach unten [00:04, 01:48]:
1.  `"Schnellstart"`
2.  `"Dashboard"`
3.  `"Aufträge"`
4.  `"Rechnungen"`
5.  `"Belege"`
6.  `"Bank"` (aktiviert; klappt auf in: `"Konten"`, `"Kassenbuch"`, `"Unvollständig"`)
7.  `"Steuern"`
8.  `"Auswertungen"`
*(Bereich unter der Trennlinie "VERWALTEN")*
9.  `"Kontakte"`
10. `"Produkte"`
11. `"Tarif"`
12. `"Erweiterungen"`
13. `"Einstellungen"`

### Startseite / Rechnungsliste (Filter, Summen)
*   Die reguläre App-Startseite oder eine reine Rechnungsliste ist **nicht im Video** zu sehen.
*   **Transaktionsliste unter „Bank“** [00:02]:
    *   **Filter:** Tabs oberhalb der Tabelle zur Auswahl von `"Alle"`, `"Kontokorrent"`, `"Basiskonto"`. Rechts befinden sich die Schaltflächen `"Filter"` (mit Trichtersymbol) und `"Exportieren"`.
    *   **Summen:** Der Kontokorrent-Saldo wird prominent oben links mit `"-88,47 €"` angezeigt [00:02].
*   **Kassenbuch-Ansicht** [01:49]:
    *   Rechts oben werden der aktuelle `"Saldo: 797,50 EUR"` und der `"Anfangsbestand: 500,00 EUR"` angezeigt.

### Ablauf „Plus → Rechnung → Kunde → Position → Rabatt/Steuer → Unterschrift/Foto → Vorschau → Senden“
Dieser spezifische Erstellungs-Workflow für Ausgangsrechnungen ist **nicht im Video** enthalten. 

Gezeigt wird stattdessen der Ablauf zur **Erstellung und Buchung einer Einnahme im Kassenbuch** [02:18]:
1.  Klick auf `"Buchung zuordnen"` oben rechts, danach Auswahl von `"Einnahme erfassen"` im Dropdown-Menü [02:18].
2.  Belegdatei per Drag & Drop in das Feld `"Datei auswählen oder Datei hierherziehen"` hineinziehen (gezeigt mit einer PNG-Datei) [02:22].
3.  Bei der Einblendung `"Duplikat erkannt"` auf `"Löschen"` oder `"Ignorieren"` klicken (im Video wird `"Ignorieren"` (unsicher) geklickt) [02:24].
4.  Formularfelder auf der rechten Seite ausfüllen [02:28]:
    *   `"Belegnummer"`: Eingabe des Texts `"Tageseinnahmen"` [02:28].
    *   `"Kunde"`: Klick auf das Dropdown-Feld und Auswahl von `"Bartageseinnahme Kasse"` [02:32].
    *   `"Betrag (Netto)"`: Eingabe von `"250"` (die Währung EUR ist fest vorgegeben) [02:35].
    *   `"Kategorie"`: Eintippen und Auswählen von `"Erlöse"` [02:41].
    *   `"Umsatzsteuer"`: Auswahl von `"19%"` über das Dropdown-Menü [02:44].
5.  Klick auf den blauen Button `"Fertigstellen"` oben rechts [02:46].
6.  Im Bestätigungsfenster `"Buchung zuordnen"` (Hinweis auf automatische Zuordnung) auf `"Buchung zuordnen"` klicken [02:51].
7.  Die grün hinterlegte Erfolgsmeldung `"Der Beleg wurde erfolgreich gespeichert."` erscheint [02:54].

*Zahl der Tipps:* Es werden im Video **0 visuelle Tooltips/Tipps** eingeblendet; alle Erklärungen erfolgen ausschließlich über die Tonspur der Sprecherin.

### Angebot → Rechnung umwandeln
*   Dieses Feature ist **nicht im Video** zu sehen oder beschrieben.

### „Bezahlt“ / Teilzahlung
*   Eine Teilzahlung ist **nicht im Video** zu sehen.
*   **Vollständiger Ausgleich („Bezahlt“) einer offenen Transaktion** [01:10]:
    1.  In der Kontenliste auf den gelben Status-Button `"Offen"` der gewünschten Transaktion (z. B. „Inga Mustermann“, 65,45 €) klicken [01:12].
    2.  Das Overlay-Fenster `"Transaktion zuordnen"` öffnet sich und listet automatisch passende, im System hinterlegte Dokumente auf [01:17].
    3.  Die Zeile mit dem passenden Dokument (hier die Rechnung `"RE-2050"`) anklicken [01:21]. Die Anzeige wechselt zu `"1 Vorschlag ausgewählt"` [01:22].
    4.  Die Zuordnung wird bestätigt, woraufhin die Erfolgsmeldung `"Erfolgreich gespeichert"` am oberen Bildschirmrand erscheint und der offene Betrag in der Liste auf `"0,00 €"` sinkt [01:24].

### Erinnerungen
*   Zahlungserinnerungen oder Mahnungen sind **nicht im Video**.

### Kunden- und Artikelliste
*   Kunden- und Artikellisten als eigene Menüpunkte sind **nicht im Video** zu sehen. 
*   Kundendaten tauchen lediglich als auswählbare Kontakte im Dropdown-Menü während der Belegerstellung auf [02:32].

### Berichte
*   Finanzberichte oder Auswertungen sind **nicht im Video** (der Menüpunkt „Auswertungen“ wird nicht angeklickt).

### Einstellungen (Firmendaten, Steuer, Vorlagen)
*   Die Einstellungsseiten selbst sind **nicht im Video** zu sehen.
*   *Sprecherhinweis:* Es wird lediglich erwähnt, dass die Gewichtungskriterien (Name, Verwendungszweck, Betrag) für die automatische Bankzuordnung in den Einstellungen angepasst werden können [01:31].

### Bezahlseite (Preise, Obergrenzen, Testzeit)
*   Die Bezahlseite sowie Preise, Tarife, Testzeiträume oder Obergrenzen sind **nicht im Video** zu sehen (der Menüpunkt „Tarif“ wird nicht geöffnet).

### Hauptabläufe Bild für Bild (Soll-Nachtrag)
*   **Ablauf 1: Bankkonto verbinden**
    1.  Einstieg über das linke Menü `"Bank"` -> `"Konten"` [00:17].
    2.  Klick auf die graue Schaltfläche `"Zahlungskonto hinzufügen"` oben rechts [00:19].
    3.  Auswahlfenster `"Bankkonto"` öffnet sich [00:20]. Name der Bank in das Feld `"Bank suchen"` eingeben [00:22] oder eine der angezeigten Kacheln (z. B. Sparkasse, PayPal) wählen.
    4.  Die Anbindung wird im Hintergrund über den Dienstleister `"finAPI"` verschlüsselt und DSGVO-konform durchgeführt (der Anmeldedialog der Bank selbst ist **nicht im Video** zu sehen, da er übersprungen wird) [00:26].
    5.  Nach der Verknüpfung werden die Transaktionen automatisch importiert und in der Kontenübersicht angezeigt [00:39].

*   **Ablauf 2: Direkt-Überweisung tätigen**
    1.  Klick auf den Button `"Überweisen"` oben rechts in der Kontenübersicht [01:40].
    2.  Das Formular-Overlay `"Überweisung tätigen"` öffnet sich [01:42].
    3.  Eingabe der Daten: Lastkonto, Zahlungsempfänger, IBAN, BIC, Verwendungszweck, Betrag und Ausführungsdatum [01:43].
    4.  Klick auf `"Bezahlen"` (die tatsächliche TAN-Eingabe oder Bestätigung ist **nicht im Video** zu sehen) [01:45].

*   **Ablauf 3: Vergleich der Kontenarten (Infografik im Video)** [03:08]
    Das Video zeigt eine tabellarische Übersicht mit drei Kontotypen:
    *   `"Onlinekonto"`: Direkte Bankanbindung, automatischer Abruf, automatische Zuordnung, stets aktuell, sicher und zeitsparend.
    *   `"Datenimportkonto"`: Keine direkte Anbindung, manueller Import via CSV-Datei, manuelle Verknüpfung; sinnvoll für historische Daten oder nicht unterstützte Banken.
    *   `"Basis-/Verrechnungskonto"`: Fiktives Konto ohne echte Transaktionen, dient zum manuellen Markieren von Belegen als „bezahlt“ oder für Buchungen ohne Geldfluss (z. B. Privateinlagen).

### Einstieg / Fragebogen Seite für Seite
*   Ein Onboarding-Fragebogen oder ein geführter Einstieg sind **nicht im Video**.

### Ergebnis / Fortschritt / Verlauf
*   Erfolgreich zugeordnete Belege werden direkt in der Transaktionsliste in der Spalte `"Verknüpfungen"` mit ihrer Belegnummer (z. B. `"RE-2050"`) referenziert [01:24]. Ein Klick auf das `"X"`-Symbol hebt die Verknüpfung wieder auf [01:40].

### Konto / Anmeldung
*   Der Login-Vorgang oder die Registrierung bei sevdesk sind **nicht im Video**.

### Stärken und Beschwerden
*   **Stärken im Video:**
    *   Vorschlagsfunktion: Das System erkennt passende Rechnungen anhand des Betrags automatisch und schlägt sie im Zuordnungs-Dialog direkt vor [01:17].
    *   Integrierte Direkt-Überweisung aus der Buchhaltungssoftware heraus spart den Wechsel zum Online-Banking-Portal [01:40].
    *   Klares visuelles Feedback durch grüne Status-Meldungen bei erfolgreichen Speicherungen [01:24, 02:54].
*   **Beschwerden / Einschränkungen im Video:**
    *   *Systemgrenze 1:* Das integrierte Kassenbuch ersetzt keine Registrierkasse oder ein vollwertiges POS-Kassensystem [03:00].
    *   *Systemgrenze 2:* Der Anfangsbestand des Kassenbuchs kann nach der Erstellung unter keinen Umständen mehr geändert werden [02:04].

---

## Was für unsere App wichtig ist

1.  **Status-Badges für schnelle Orientierung:** Die Verwendung von farbigen Status-Pillen (gelb für `"Offen"` [01:12], grün für `"Gebucht"` [01:49]) ist ein hervorragendes UI-Muster für Transaktionslisten, das wir für die Zahlungsübersichten in „Handfest“ übernehmen sollten.
2.  **Kontextuelle Zuordnungs-Vorschläge:** Klickt der Nutzer auf eine ungebuchte Banktransaktion, sollte sich – wie bei sevdesk [01:17] – sofort ein modales Fenster mit intelligent gefilterten Belegvorschlägen öffnen, anstatt den Nutzer manuell suchen zu lassen.
3.  **Vermeidung von Sackgassen beim Anfangsbestand:** Die Restriktion von sevdesk, dass der Anfangsbestand eines Kassenbuchs nachträglich nie wieder korrigiert werden darf [02:04], sorgt potenziell für Frust. Hier sollten wir in „Handfest“ einen sicheren Korrektur- oder Stornierungsworkflow anbieten.
4.  **Drag-&-Drop mit Duplikatsprüfung:** Das direkte Hineinziehen von Dokumenten mit einer sofort im Vordergrund anspringenden Duplikatsprüfung [02:24] ist ein extrem nützliches Komfort-Feature für die Belegeingabe.
5.  **Auswahl fiktiver Konten ermöglichen:** Die Bereitstellung eines „Verrechnungs- oder Basiskontos“ [03:08] für Nutzer, die ihr echtes Bankkonto nicht verknüpfen wollen (oder können), ist ein wichtiges Flexibilitätsmerkmal für unsere eigene App.
