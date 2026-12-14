# Leitbild aus Videos: Monatsrest

Grundlage: 23 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:18 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Ablage: `docs/leitbild/videos/Monatsrest/`

## Kurzurteil (3 Sätze)
Die untersuchten Videoanalysen zeigen eine deutliche Spaltung des Marktes in zwei Produktphilosophien: die vollautomatisierte Multibanking- und Vertragsanalyse von Finanzguru sowie das hochdisziplinierte, manuelle Umschlag-Budgetierungsprinzip von YNAB und Money Manager. Während Finanzguru durch den automatischen Datenabgleich und die Berechnung des tagesaktuellen Restbudgets maximalen Komfort bietet, birgt das integrierte Versicherungs-Provisionsmodell das Risiko ungewollter Maklermandate. Für die eigene App-Entwicklung empfiehlt sich daher eine saubere Trennung von Haushaltsbuchführung und Finanzvertrieb, kombiniert mit einer barrierefreien Erfassung für Bargeldzahler.

## Menüleiste

Die Struktur der Menüleiste unterscheidet sich je nach App und Entwicklungsstand stark. Da neuere Versionen ältere überwiegen, wird hier primär der aktuellste Stand (2025/2026) dargestellt. Die historische Entwicklung und Abweichungen sind im Abschnitt „Widersprüche“ dokumentiert.

| App & Version | Position | Name original | Name deutsch | Inhalt / Funktion | Quelle (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Finanzguru** (Fassung 2025/2026) | Unten (1) | Übersicht | Übersicht | Dashboard mit Restbudget-Widget, Tipps und Kontenliste | Video 2, 3, 14 |
| | Unten (2) | Verträge | Verträge | Auflistung erkannter Fixkosten, Abos und Kündigungsoptionen | Video 2, 3, 14 |
| | Unten (3) | Analysen | Analysen | Grafische Auswertungen, Monatsstatistiken und Budgets | Video 2, 3, 14 |
| | Unten (4) | Versicherung | Versicherung / Absicherung | Bedarfscheck, digitaler Versicherungsordner und Angebote | Video 2, 3, 14 |
| | Unten (5) | Vermögen | Vermögen | Sparkonten, Depots, Vermögenskurve und Notgroschen-Tracker | Video 2, 3, 14 |
| **YNAB Mobile** (Fassung 2024) | Unten (1) | Budget | Budget | Ausgabenplan, Kategoriegruppen und verfügbares Geld | Video 10 |
| | Unten (2) | Reflect | Reflektieren | Auswertungen, Ausgaben-Breakdown und Berichte | Video 10 |
| | Unten (3) | Transaction | Transaktion | Schnellerfassungsbildschirm für manuelle Buchungen | Video 10 |
| | Unten (4) | All Accounts | Alle Konten | Übersicht aller verknüpften und manuellen Konten | Video 10 |
| | Unten (5) | Help | Hilfe | Support, Live-Workshops und Lernkurse | Video 10 |
| **Money Manager** (Fassung 2025/2026) | Unten (1) | Trans. | Transaktionen | Chronologische Buchungsliste nach Tagen gruppiert | Video 6, 8 |
| | Unten (2) | Stats | Statistiken | Ringdiagramm der Kategorien und Monatsfilter | Video 6, 8 |
| | Unten (3) | Accounts | Konten | Übersicht der Bank-, Karten- und Bargeldkontostände | Video 6, 8 |
| | Unten (4) | Budget / More | Budget / Mehr | Budgetgrenzen / App-Konfiguration und Währungswechsel | Video 6, 8 |

---

## Startseite (von oben nach unten)

### 1. Finanzguru (Aktuelle Fassung 2025/2026)
*   **Kopfzeile:** Systemleiste mit Uhrzeit (links), Suchlupe und das Profil-/Einstellungs-Icon (oben rechts) (Video 2, 14). Zudem teilweise eine Anzeige verbleibender Tage bis zum nächsten Gehalt (z. B. „18 Tage bis zum Gehalt“) (Video 5, 15).
*   **Statistik- & Restbudget-Widget:** Großes, dunkelblaues Banner mit der zentralen Metrik des frei verfügbaren Einkommens (z. B. „702 € vom Gehalt verfügbar“ oder „1.930 € vom Gehalt verfügbar“). Ein kreisförmiger Ring visualisiert den Verbrauch des Budgets; rechts befindet sich ein Button „Details >“ oder „Zur Statistik >“ (Video 2, 5, 15, 17, 18).
*   **Bereich „Budgets“:** Horizontale Vorschau-Reihe kreisförmiger Budget-Icons mit dem Button „Alle anzeigen >“ oder die Kachel „+ Erstes Budget erstellen“ bei Neukonten (Video 2, 3, 11, 14).
*   **Bereich „Tipps“:** Karten mit automatischen, KI-generierten Hinweisen (z. B. „Doppelte Abbuchung erkannt!“, „Ich habe 2 Verträge gefunden. Bitte prüfe...“) inklusive Buttons zum Schließen oder Prüfen (Video 1, 2, 5).
*   **Bereich „Tägliche Konten“:** Zeile „Alle Buchungen“ mit Gesamtsaldo der liquiden Mittel. Darunter eine vertikale Auflistung der verknüpften Konten (z. B. „Girokonto“, „Kreditkarte“, „PayPal“) mit den jeweiligen Kontoständen auf der rechten Seite (Video 2, 3, 11, 12, 14, 18). Plus-Symbol oder Button „+ Konto hinzufügen“ am Ende der Sektion (Video 1, 2, 17).
*   **Bereich „Sparkonten“:** Auflistung von Anlage- und Depotkonten (z. B. „Tagesgeld“, „Trade Republic“) mit Kontoständen, gefolgt von der Gesamtsumme über alle Vermögenswerte (Video 1, 2, 3, 5, 14, 18).
*   **Fußbereich:** Datums- und Zeitzwischenzeile der letzten Aktualisierung (z. B. „Letzte Aktualisierung: Heute, 18:09 Uhr“) sowie das Sicherheits-Banner „Schutz vor Betrug aktiv“ mit einem grünen Häkchen (Video 2, 14).

### 2. YNAB Mobile (Fassung 2024)
*   **Kopfzeile:** Drei-Punkte-Menü-Icon links, Monatsanzeige (z. B. „Oct 2024“) mit Pfeilen zum Blättern in der Mitte, Stift-Icon (Bearbeiten) rechts (Video 10).
*   **Geld-Zuweisungs-Banner (RTA):** Prominentes, farbcodiertes Feld zur Budgetierung. Grün bei verfügbarem, unverteiltem Guthaben („Ready to Assign“ mit Button „Assign Money“); Rot bei Überzuweisung („Assigning more than you have“); Grau mit Häkchen bei exakt verteiltem Geld („All Money Assigned“) (Video 10).
*   **Konto-Aufforderungskarte:** Aufforderung „Add your account balance“ mit Button „Add Balance“ bei neu eingerichteten Plänen (Video 10).
*   **Kategorien-Gruppen & Ausgabenlisten:** Vertikale Akkordeon-Liste nach Gruppen (z. B. „Bills“, „Frequent“, „Goals“). Rechts daneben zwei Spalten: „Assigned“ (Zugewiesener Betrag) und „Available to Spend“ (Verfügbares Restguthaben) (Video 10).

---

## Kernabläufe

### 1. Bankkonto verknüpfen (Finanzguru)
*Quelle: Video 1, Video 2, Video 15*
1.  Auf der Startseite im Onboarding oder unter „Konten“ auf „Konto hinzufügen“ tippen (**1 Tipp**).
2.  E-Mail-Adresse für das Benutzerkonto eingeben und auf „Weiter“ tippen (**1 Tipp**). *(Alternativ in Video 2: „Weiter mit Apple“)*.
3.  Im Suchfeld „BLZ, BIC oder Name suchen“ die gewünschte Bank eingeben oder aus der Kachelliste auswählen (**1 Tipp**).
4.  Online-Banking-Zugangsdaten (z. B. Postbank-ID und Passwort oder Sparkassen-Anmeldename und PIN) eingeben und auf „Einloggen / Verknüpfen“ tippen (**1 Tipp**).
5.  Die Verknüpfung in der externen Banking-App oder per pushTAN-Verfahren des Kreditinstituts freigeben (**1 Aktion**).
6.  E-Mail-Postfach öffnen und auf den Button „E-Mail-Adresse bestätigen“ tippen (**1 Tipp**).
*   **Gesamtzahl der Tipps/Aktionen:** ca. 6–7 Tipps.

### 2. Automatisch erkannte Verträge zuordnen (Finanzguru)
*Quelle: Video 15*
1.  Nach dem ersten Import im Hinweis-Feld der Startseite auf „Zu deinen Verträgen / Los geht's“ tippen (**1 Tipp**).
2.  Der interaktive Assistent präsentiert nacheinander erkannte wiederkehrende Abbuchungen (z. B. Versicherungen, Miete, Strom).
3.  Bei korrekten Verträgen auf den grünen Button „Ja“ tippen (z. B. 11-mal wiederholen) (**11 Tipps**).
4.  Bei fehlerhaft erkannten, einmaligen Buchungen auf „Das ist kein Vertrag“ tippen (z. B. 1-mal wiederholen) (**1 Tipp**).
5.  Den Abschlussbildschirm „Vielen Dank für deine Hilfe“ mit dem Button „Beenden“ bestätigen (**1 Tipp**).
*   **Gesamtzahl der Tipps:** ca. 14 Tipps.

### 3. Manuelle Ausgabe erfassen & Bargeld (Money Manager)
*Quelle: Video 6, Video 8*
1.  Auf das orangefarbene/rote schwebende Plus-Symbol `"+"` unten rechts auf dem Hauptbildschirm tippen (**1 Tipp**).
2.  Auswahl des Typs über die oberen Reiter: „Expense“ (Ausgabe) ist standardmäßig aktiv (**0 Tipps**).
3.  Feld „Amount“ (Betrag) antippen und Betrag (z. B. „800“) über den integrierten Taschenrechner-Nummernblock eingeben (**ca. 4 Tipps**).
4.  Feld „Category“ (Kategorie) antippen und die gewünschte Kategorie (z. B. „Food“) aus der Grid-Übersicht wählen (**2 Tipps**).
5.  Feld „Account“ (Konto) antippen und das Konto (z. B. „Cash“ für Bargeld oder „Bank Accounts“) wählen (**2 Tipps**).
6.  Feld „Note“ (Notiz) antippen und Beschreibung (z. B. „Lunch at cafe“) über die Tastatur eingeben (**Tastatureingabe**).
7.  Auf den roten Speichern-Knopf „Save“ am unteren Rand tippen (**1 Tipp**).
*   **Gesamtzahl der Tipps:** ca. 10–11 Tipps (ohne Freitext-Eingabe).

### 4. Manuelle Ausgabe erfassen (YNAB Mobile)
*Quelle: Video 10*
1.  In der Menüleiste auf den mittleren Reiter „Transaction“ tippen (**1 Tipp**).
2.  Ausgabenbetrag über den Ziffernblock eingeben (**1 Tipp**).
3.  Feld „Payee“ (Zahlungsempfänger) tippen und Empfänger aus der Liste wählen (**1 Tipp**).
4.  Feld „Category“ (Kategorie) tippen und Kategorie wählen (**1 Tipp**).
5.  Feld „Account“ (Konto) tippen und Belastungskonto wählen (**1 Tipp**).
6.  Optional Notiz eintragen und auf den blauen Button „Save“ tippen (**1 Tipp**).
*   **Gesamtzahl der Tipps:** ca. 6–7 Tipps.

### 5. Vertrag direkt aus der App kündigen (Finanzguru)
*Quelle: Video 17*
1.  Am unteren Bildschirmrand auf den Reiter „Verträge“ tippen (**1 Tipp**).
2.  In der Liste auf den gewünschten Vertrag (z. B. „Streaming / Spotify“) tippen (**1 Tipp**).
3.  Auf den grünen Button „Vertrag kündigen“ tippen (**1 Tipp**).
4.  Kündigungszeitpunkt wählen (Standard: „Zum nächstmöglichen Zeitpunkt“) und Kundendaten prüfen, dann auf „Weiter“ tippen (**1 Tipp**).
5.  Kündigungsweg wählen (z. B. „Kündigung per Fax“ oder „Kündigung per Mail“) (**1 Tipp**).
6.  Auf den roten Button „Jetzt kündigen“ tippen (**1 Tipp**).
7.  Die Sicherheitsabfrage „Willst du diesen Vertrag wirklich kündigen?“ mit „JA“ bestätigen (**1 Tipp**).
*   **Gesamtzahl der Tipps:** 7 Tipps. *(Hinweis: In den Marketing-Videos 18 und 23 wird der Ablauf verkürzt als „Kündigung mit nur einem Fingertipp“ beworben).*

---

## Weitere Bildschirme

### Budget anlegen & verwalten
*   **Finanzguru (Schritt-für-Schritt, Video 2, 3):** Nach Klick auf „+ Erstes Budget erstellen“ wird ein mehrteiliges Formular ausgefüllt: Name eingeben, Symbol aus einer Icon-Kachel wählen und Kategorien zuordnen (inklusive präziser Abwahl einzelner Unterkategorien). Nach dem Speichern wird die „Art des Budgets“ festgelegt (Auswahl zwischen „Budget zur monatlichen Ausgabenkontrolle“ zur Konsumdeckelung und „Sparbudget für planbare Ausgaben“ zum Ansparen). Anschließend wird das Limit in Euro eingetragen und das Startdatum (z. B. „1. des Monats“ oder „Pro Gehalt“) definiert. Nach der Erstellung zeigt die Detailseite das verfügbare Restbudget (grün) oder Überschreitungen (rot), ein Balkendiagramm der letzten 12 Monate sowie eine Verlaufsliste vergangener Monate (Video 3, 14, 22).
*   **YNAB (Ziele budgetieren, Video 9, 10, 13):** Die Budgetierung basiert auf „Targets“ (Zielen) je Kategorie. Beim Erstellen wählt der Nutzer das Intervall (wöchentlich, monatlich, jährlich) und die Spar-Logik: „Set aside another“ (jeden Monat einen festen Betrag ansparen) oder „Refill up to“ (das Budget monatlich bis zu einem Zielbetrag auffüllen).

### Verträge / Fixkosten ansehen
*   **Finanzguru:** Der Reiter „Verträge“ bietet eine automatische Erkennung wiederkehrender Buchungen aus den Transaktionen der letzten 18 Monate (Video 17). Oben erlauben Filter-Tabs eine Sortierung nach Intervall (Monatlich, Vierteljährlich, Jährlich) oder Kategorie (Wohnen, Versicherungen, Sparen, Abos) (Video 2, 14, 15). Ein zentraler Header zeigt die aggregierte monatliche Fixkosten-Belastung (z. B. „Ausgaben für Verträge: Ø 764 € / Monat“) (Video 2, 14). Bei Klick auf einen Vertrag werden Details wie der monatliche Abschlag, Sparpotenziale und die Kündigungsoptionen sichtbar (Video 12).
*   **YNAB:** Fixkosten werden innerhalb der Budget-Tabelle in der Kategoriegruppe „Bills“ (Rechnungen) strukturiert (z. B. Miete, Strom, Spotify) (Video 9, 10, 13). Jede Position verfügt über ein fälligkeitsdatiertes Ziel (z. B. fällig am 15. des Monats), wodurch das System ungedeckte Fixkosten farblich markiert (Video 10).

### Diagrammarten
*   **Ringdiagramm / Donut-Chart:**
    *   *Finanzguru:* Wird im Reiter „Vermögen“ zur Verteilung der Anlageklassen (Girokonto vs. Depot) (Video 2, 14) und im Notgroschen-Tracker (Video 14) genutzt. Ähnliche Kreisbögen visualisieren auf der Startseite den Verbrauch des frei verfügbaren Gehalts (Video 15, 17). Im Premium-Bereich zeigt es die „Verteilung aller Ausgaben“ nach farbigen Kategorien-Segmenten (Video 5, 11, 12).
    *   *YNAB & Money Manager:* YNAB nutzt kleine Fortschrittskreise in der Spalte „Available“ zur Visualisierung der Zielerreichung (Video 9, 10, 13) sowie ein vollwertiges Donut-Chart im Reflect-Reiter für den Ausgaben-Breakdown (Video 13). Money Manager stellt im Stats-Reiter die prozentuale Kategorien-Verteilung dar (Video 8).
*   **Balkendiagramm / Säulendiagramm:**
    *   *Finanzguru:* Wird in den Analysen verwendet, um monatliche Ausgaben bestimmter Kategorien (z. B. Lebensmittel) im Zeitverlauf inklusive einer Trendlinie anzuzeigen (Video 11, 12). Zudem zeigt die Budget-Detailseite ein Balkendiagramm der Ausgaben der letzten 12 Monate (Video 3, 14).
    *   *YNAB & Money Manager:* YNAB bietet zuschaltbare Fortschrittsbalken („Progress Bars“) unter den Budgetkategorien (Video 9, 13) und Nettovermögens-Verläufe (Video 13). Money Manager visualisiert das Budget-Soll im Verhältnis zu den Ist-Ausgaben; bei einer Überschreitung färbt sich der gesamte Balken signalrot (Video 7).
*   **Verlaufsdiagramm / Linien-Trendgraph:**
    *   *Finanzguru:* Stellt im Reiter „Vermögen“ die historische Vermögensentwicklung über Monate oder Quartale als kontinuierliche Zickzack-Kurve inklusive gestrichelter Prognoselinie dar (Video 1, 2, 5, 14).
    *   *YNAB:* Zeigt im Reflect-Tab unter „Spending Trends“ die monatliche Entwicklung der Gesamtausgaben (Video 13).

---

## Einstieg und Bezahlseite

### 1. Bezahl-Zeitpunkt & Aufruf
Die Bezahlseite wird entweder direkt im Onboarding nach der Bankverknüpfung präsentiert (Video 2) oder blockiert den Zugriff, sobald der Nutzer eine Premium-Funktion (wie den Excel-Export, erweiterte Analysen oder das Anlegen von mehr als einem Budget) aktivieren möchte (Video 2, 11, 12, 14).

### 2. Preisstufen und Abomodelle
*   **Kostenlos (Basis):** Kontoverknüpfung, automatische Kategorisierung, Versicherungsübersicht und maximal **1 individuelles Budget** sind dauerhaft gratis. Die historische Analyse-Historie ist bei Finanzguru auf **3 Monate** beschränkt (Video 1, 11, 12, 14, 19, 22).
*   **Finanzguru Plus:** Kostet einheitlich **2,99 € pro Monat** (Video 1, 2, 5, 11, 12, 14, 18, 22). Schaltet unbegrenzte Budgets, historische Analysen über 3 Monate hinaus, Vermögensprognosen und den Excel-Export frei.
*   **Finanzguru Card-Stufe:** Kostet **3,99 € pro Monat** und beinhaltet eine eigene physische Bezahlkarte mit Aufrundungs-Sparfunktion (Video 22).
*   **YNAB:** Bietet eine reine **34-tägige kostenlose Testphase** (ohne Kreditkarte), danach ist die App ausschließlich kostenpflichtig. Konkrete Abo-Preise werden in den Videos nicht genannt (Video 13).
*   **Money Manager:** Ist grundsätzlich kostenlos, blendet jedoch im unteren Bereich dauerhaft Werbebanner ein (Video 6, 7, 8). Werbefreiheit wird über ein optionales „Remove Ads“-Zahlungsmodell erreicht (Preise nicht genannt) (Video 7, 8).
*   **Wochenabo:** Ein Wochenabo existiert in keinem der gezeigten Bezahlmodelle. Alle kostenpflichtigen Optionen basieren auf Monatsabonnements.

### 3. Probezeit
Der Wechsel in das Plus-Modell von Finanzguru beinhaltet standardmäßig eine kostenlose Testphase von **7 Tagen** (Video 2, 14, 18, 19).

### 4. Anmeldung (Apple-ID)
*   **Finanzguru:** Ermöglicht die Erstellung des Benutzerkontos wahlweise über die Eingabe der E-Mail-Adresse oder direkt über die **Apple-ID** (Video 2, 22).
*   **YNAB:** Bietet auf der Registrierungsseite Social-Logins via „Continue with Apple“ (Apple-ID) und „Continue with Google“ (Video 13).

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Vollautomatisches Tracking:** Das automatische Einlesen digitaler Bankumsätze (Girokonten, Kreditkarten, PayPal, Depots) erspart mühsame Handarbeit (Video 1, 2, 11, 12).
*   **Sicherheitsarchitektur:** Serverstandort Deutschland, SOC 2, ISO 27018 und reine Lese-Rechte über standardisierte PSD2-Schnittstellen minimieren Missbrauchspotenziale (Video 1, 11, 12, 15).
*   **Das Forecast-Prinzip:** Die taggenaue Berechnung des frei verfügbaren Gehaltsrests unter vorausschauendem Abzug zukünftiger Fixkosten schützt effektiv vor Überziehungen (Video 1, 5, 12, 15, 16, 17).
*   **YNAB-Umschlagmethode:** Die konsequente Zuweisung vorhandenen Geldes („Ready to Assign“) zwingt zu hoher Budgetdisziplin (Video 9, 13).

### Beschwerden & Stolpersteine
*   **Die Maklermandat-Falle:** Größter Kritikpunkt aller Videos. Die Nutzung des integrierten Versicherungsservices führt per schnellem In-App-Klick oft unbewusst zum Abschluss eines neuen Maklervertrags. Finanzguru übernimmt damit rechtlich die Verträge, wodurch der bisherige persönliche Ansprechpartner vor Ort seine Zuständigkeit verliert (Video 1, 2, 18, 19, 24).
*   **Mangelhafte Bargeld-Unterstützung:** Da Finanzguru auf automatischen Bankdaten basiert, werden Bargeldabhebungen nur pauschal erfasst. Eine intelligente Kategorisierung von Barzahlungen im Alltag ist ohne aufwendiges manuelles Gegenbuchen nicht möglich (Video 11, 15).
*   **Doppelte Buchungen bei Gemeinschaftskonten:** Werden Einzel- und Gemeinschaftskonten parallel synchronisiert, kommt es zu doppelten Buchungseinträgen, die mühsam manuell ausgeblendet werden müssen (Video 22).
*   **Häufige Verbindungsabbrüche:** Bank-Schnittstellen verlieren durch ablaufende 2FA-Freigaben regelmäßig die Verbindung, was eine ständige manuelle Erneuerung des Bankzugangs erfordert (Video 1, 19).
*   **Kein Desktop-Zugang:** Finanzguru bietet kein Web-Interface für den PC, was die Bearbeitung komplexer Buchungen einschränkt (Video 1, 15, 17, 22).

---

## Widersprüche zwischen den Videos

*   **Entwicklung der Menüleiste (Finanzguru):** 
    *   *Ältere Fassungen (2018–2020, Video 15, 16, 17):* Zeigen eine **4-Reiter-Navigation** (*Übersicht, Verträge, Analysen/Tipps, Profil/Mehr*).
    *   *Zwischenschritte (2021–2024):* Video 12 (2021) zeigt *Übersicht, Analysen, Verträge, Angebote, Mehr*. Video 1 (2022) zeigt *Übersicht, Analysen, Verträge, Missionen, Mehr*. Video 22 (2022) nutzt *Buchungen, Verträge, Analysen, Schutz, Mehr*. Video 11 (2024) zeigt *Übersicht, Buchungen, Analysen, Verträge, Mehr*.
    *   *Aktuelle Fassung (2025/2026, Video 2, 3, 14):* Hat sich auf **5 Reiter** festgelegt: **Übersicht, Verträge, Analysen, Versicherung (Absicherung), Vermögen**.
    *   *Abwägung:* Gemäß Auftrag gilt die neueste Fassung (2025/2026) als gesetzt.
*   **Bargelderfassung bei Finanzguru:**
    *   Video 11 (02:25) behauptet fälschlicherweise: *„Verwendest du Bargeld, kann die Software diese Beträge nicht analysieren... eine automatische Erfassung von Bargeld existiert nicht.“*
    *   Video 1 (04:55), Video 5 (03:16) und Video 22 (02:38) widerlegen dies: Es lässt sich sehr wohl ein virtuelles „Bargeldkonto“ in der App anlegen, um Barausgaben manuell zu verbuchen und in die Gesamtstatistik einfließen zu lassen.
*   **Existenz einer Web-Version (Finanzguru):**
    *   Video 1 (02:31) und Video 22 (02:22) erklären, die App sei ausschließlich auf Smartphones beschränkt und biete kein Web- oder Desktop-Produkt an.
    *   Dem widerspricht Video 21 (00:16) direkt: Es beschreibt explizit die Möglichkeit, sich über den Browser auf der Finanzguru-Website in den eigenen Account einzuloggen, um dort unter „Einstellungen“ -> „Verträge“ die Kündigung durchzuführen.
*   **Wohnort- & Bedarfs-Logikfehler (In-App-Fehler):**
    *   Video 14 (03:17) dokumentiert einen algorithmischen Widerspruch der App: Unter den Empfehlungen wird dem Nutzer dringend der Abschluss einer Zahnzusatzversicherung nahegelegt, obwohl eine solche Versicherung bereits in der aktiven Vertragsliste aufgeführt und vom System korrekt eingelesen wurde.

---

## Empfehlungen für unsere App

1.  **Hybrider Erfassungsansatz:** Da rein automatische Apps bei Bargeld versagen (Video 11) und rein manuelle Apps zu schreibintensiv sind (Video 5), sollte unsere App einen nahtlosen Mix bieten: Schnelle manuelle Belegerfassung direkt beim App-Start (integrierter Nummernblock, Video 6) gekoppelt mit einem optionalen, anonymen CSV-Schnittstellenimport für Bankdaten.
2.  **Transparenter „Tages-Budget-Forecast“:** Anstelle unübersichtlicher Graphen berechnen wir das nach Abzug geplanter Fixkosten verbleibende Restbudget und brechen es auf ein greifbares Tageslimit herunter (z. B. „23 € pro Tag verfügbar“, Video 16). Ein Farbumschlag signalisiert den Status (Grün = im Plan, Rot = Überzogen).
3.  **Geführtes Fixkosten-Onboarding per Wischgeste:** Wir minimieren Tipparbeit, indem wir dem Nutzer nach dem ersten Datenimport ein intuitives Ja/Nein-Entscheidungskarussell präsentieren, um wiederkehrende Abbuchungen direkt als Fixkosten zu klassifizieren (Video 15).
4.  **Umbuchungs-Gebührenautomatik:** Bei internen Transfers (z. B. Bargeldbezug am Geldautomaten) integrieren wir im Buchungsformular ein direktes Eingabefeld für Gebühren (Video 8), welche im Hintergrund automatisch als reguläre Konsumausgabe verbucht werden.
5.  **Garantierte Unabhängigkeit (Kein Provisionsmodell):** Wir positionieren uns als rein nutzerfinanziertes Haushaltsbuch. Es werden keine Versicherungsverträge oder Maklermandate im Hintergrund abgeschlossen (Vermeidung der Maklermandat-Falle, Video 24).
6.  **Kompaktes Kreis-Widget für Budgets:** Auf der Startseite nutzen wir platzsparende Fortschrittsringe zur Budgetübersicht (Video 14). Erst bei Klick öffnet sich die detaillierte Historie mit dem 12-Monats-Säulendiagramm (Video 3).
7.  **Sichtschutz-Modus (Privacy Toggle):** Ein leicht erreichbarer Button auf der Startseite maskiert auf Wunsch alle Kontostände und Euro-Beträge mit Sternchen, um die Nutzung in der Öffentlichkeit (z. B. in der U-Bahn) abzusichern (Video 1).

---

## Lücken (was kein Video zeigt)

*   **Schnittstellen-Details bei Krypto/PayPal:** Obwohl PayPal und Krypto-Börsen (Coinbase, Bitpanda) als verknüpfbar gelistet werden (Video 4, 19), zeigt kein Video, wie diese Transaktionen im Detail dargestellt, aktualisiert und steuerlich bewertet werden.
*   **Gemeinschaftskonten-Architektur:** Keines der Videos zeigt den genauen Einrichtungsprozess eines Gemeinschaftskontos oder wie die von Nutzern bemängelten Doppelbuchungen systemisch verhindert werden können (Video 22).
*   **Die „Finanzguru Card“ im Praxiseinsatz:** Die physische Bezahlkarte und die Funktionsweise des Aufrundungs-Sparens (Card-Stufe für 3,99 €) werden zwar als Tarif erwähnt (Video 22), jedoch in keinem Video live vorgeführt.
*   **Splitbuchungen:** Die für Poweruser essenzielle Aufteilung eines Kassenbons (z. B. Wocheneinkauf im Supermarkt aufgeteilt in Lebensmittel und Tierfutter) wird in keinem Video gezeigt oder als fehlend bemängelt (Video 17).
*   **Konkrete Preislisten nach Testphasen:** Bei den manuellen Apps YNAB und Money Manager wird die eigentliche Abo-Preisseite nach Ablauf des kostenlosen Testzeitraums visuell nicht aufgerufen.
