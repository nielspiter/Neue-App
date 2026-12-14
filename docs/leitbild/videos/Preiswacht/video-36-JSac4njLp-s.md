# Preisalarme · Video 36: Amazon Produktrecherche mit Keepa Preistracker - Einfache Preisüberwachung

Link: https://www.youtube.com/watch?v=JSac4njLp-s · Zweck: Nr. 2 Keepa: deutsche Anleitung Preisüberwachung · ausgewertet 2026-12-14 19:13 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 83119 ein / 5136 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des YouTube-Videos basierend auf Ihren Vorgaben. Das Dokument wurde für das eigene Preisalarm-App-Projekt analysiert und wird im Pfad `docs/leitbild/videos/Preiswacht/` abgelegt.

---

## Steckbrief

*   **Länge:** 15:06 Minuten
*   **Sprache:** Deutsch
*   **Art:** Tutorial / Anleitung (Rundgang durch das Tool/Erweiterung)
*   **Sichtbares Datum / App-Fassung:** Erstellungsdatum im Chart sichtbar bis Februar 2021 (02:44), hochgeladen vermutlich Anfang 2021 (unsicher). Gezeigte Keepa-Version: Browser-Erweiterung (Desktop/Web-Ansicht).
*   **Gerät:** Web (Desktop-Browser Chrome)
*   **Gezeigte App(s):** Keepa (Browser-Erweiterung & Web-Oberfläche), Amazon-Webseite, eBay-Webseite.

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1.  **00:00** – Der Sprecher Alex steht in einem blauen Champion-T-Shirt vor einem weißen Hintergrund mit zwei grauen 3D-Balkendiagrammen. Über dem linken Diagramm zeigt ein roter Pfeil nach unten, über dem rechten ein grüner Pfeil nach oben.
2.  **01:05** – Die Amazon.de-Startseite im Desktop-Browser mit einem großen Werbebanner „3 Monate GRATIS Amazon Music“.
3.  **01:29** – Die Google-Suchergebnisseite für den Suchbegriff „keepa“ mit dem ersten Treffer „keepa.com“.

---

## Befunde

### Menüleiste
Die Menüleiste wird auf der Keepa-Webseite (keepa.com) und in der Amazon-Integration gezeigt.
*   **Keepa-Webseite (Hauptmenü oben):**
    *   Anzahl der Reiter: 7 Symbole/Reiter (01:36)
    *   Namen und Reihenfolge:
        1.  „Deals“ (Angebote)
        2.  „Überwachen“ (Tracken / Überwachung)
        3.  „Apps“ (Mobile Apps)
        4.  „Data“ (Daten)
        5.  „Informationen“ (Infos zum Tool)
        6.  „Kommentare“ (Community/Diskussionen)
        7.  „Suche“ (Produktsuche)
*   **Keepa-Integration auf Amazon (Tab-Leiste über dem Chart):**
    *   Anzahl der Reiter: 6 Reiter (03:13)
    *   Namen und Reihenfolge:
        1.  „Preisentwicklung“ (Verlaufschart)
        2.  „Preis überwachen“ (Einrichtung des Weckers)
        3.  „Data“ (Detaillierte Produktdaten)
        4.  „Variationen“ (Produktvarianten)
        5.  „Einstellungen“ (Chart- und Darstellungs-Konfiguration)
        6.  „+ eBay“ (Verknüpfung zu eBay)

### Weg zum Preiswecker
Der Wecker wird direkt auf der Amazon-Produktdetailseite über die Keepa-Box eingerichtet.
1.  **Schritt 1 (03:12):** Auf der Amazon-Produktseite nach unten scrollen, bis unter den Produktbildern das Keepa-Fenster geladen wird.
2.  **Schritt 2 (04:43):** Auf den zweiten Reiter „Preis überwachen“ (*Preis überwachen*) klicken.
3.  **Schritt 3 (04:56):** Gewünschten Zielpreis (Schwellenwert) in die Felder eintragen (z. B. für den Kanal „Amazon“ oder Drittanbieter unter „Neu“).
4.  **Schritt 4 (05:19):** Benachrichtigungskanal wählen (E-Mail, Web Push, Telegram, RSS).
5.  **Schritt 5 (05:29):** Überwachungszeitraum festlegen (Standard ist „1 Jahr“ (*1 Jahr*), änderbar im Dropdown-Menü).
6.  **Schritt 6 (05:33):** Auf den großen blauen Button „WUNSCHPREIS ÜBERWACHUNG ABSCHICKEN“ (*Wunschpreis Überwachung abschicken*) klicken.

*Zahl der gezeigten Tipps:* 1 Tipp (05:41): Der Sprecher empfiehlt, sich ein kostenloses Keepa-Konto zu erstellen, damit alle eingerichteten Preisüberwachungen im zentralen Dashboard unter dem Reiter „Überwachen“ verwaltet werden können.

### Preisverlauf-Darstellung
Der Preisverlauf wird als interaktiver Linien- und Flächenchart direkt auf der Amazon-Produktseite eingebettet (03:13).
*   **X-Achse:** Zeitverlauf (Datum/Monate) (03:14).
*   **Y-Achse:** Preis in Euro (€) (03:14).
*   **Farbelemente:**
    *   Eine orangefarbene Fläche zeigt den Preisverlauf, wenn Amazon selbst der Verkäufer ist („Amazon“) (03:44).
    *   Eine lila/blaue Linie zeigt den Preis von neuen Marketplace-Drittanbietern („Neu“) (03:44).
    *   Braune Punkte/Linien zeigen gebrauchte Angebote (im Video abgewählt) (03:48).
*   **Filterung/Steuerung (Rechte Seite) (03:44):** Per Klick auf die farbigen Punkte in der Legende (z. B. „Amazon“, „Neu“, „Gebraucht“, „Sales Rank“, „Buy Box“) können die jeweiligen Kurven im Chart ein- oder ausgeblendet werden.
*   **Zeitraum-Filter (Unten rechts) (03:17):** Auswahlboxen für die Zeitspanne: „Tag“ (1 Tag), „Woche“ (1 Woche), „Monat“ (1 Monat), „3 Monate“ (3 Monate), „Jahr“ (1 Jahr), „Alles“ (gesamte Laufzeit seit Listung).
*   **Interaktivität (03:25):** Beim Bewegen des Mauszeigers über den Chart erscheint ein Tooltip mit dem exakten historischen Datum, der Uhrzeit und dem zu diesem Zeitpunkt gültigen Preis.

### Mitteilungen (Benachrichtigungen)
*   **Optionen (05:19):** Es gibt vier wählbare Kanäle für Preisalarme:
    *   „E-Mail“
    *   „Web Push“ (Direktnachricht im Browser)
    *   „Telegram“ (über einen Telegram-Bot)
    *   „RSS“ (Feed)
*   **Auslöser:** Die Benachrichtigung wird abgeschickt, sobald der Preis des Produkts den im Wecker eingetragenen Wunschpreis unterschreitet (05:33).

### Merkzettel (Überwachungsliste)
*   **Verwaltung (05:48):** Auf der Keepa-Webseite im Reiter „Überwachen“ (*Überwachen*) werden alle aktiven Alarme des Nutzers gelistet und verwaltet.
*   **Anmeldung:** Eine Registrierung ist für die reine Wecker-Einrichtung nicht zwingend notwendig (We Push/E-Mail geht auch anonym), wird aber für die Übersicht im Dashboard dringend empfohlen (05:41).

### Einstieg / Fragebogen
*   Nicht im Video. Es gibt keinen geführten Onboarding-Fragebogen. Man installiert die Erweiterung und sie funktioniert direkt auf Amazon.

### Bezahlseite / Gratis-Grenze
*   Preise oder Abonnements werden im Video nicht thematisiert („nicht im Video“). Es wird lediglich die kostenfreie Nutzung der Preishistorie und des Weckers gezeigt.

### Stärken und Beschwerden
*   **Stärken (gezeigt/genannt):**
    *   Sehr einfache, visuelle Erfassung von Tiefstpreisen direkt im Chart (04:19).
    *   Direkte Verknüpfung zu eBay für Arbitrage-Geschäfte („+ eBay“-Button leitet die Suche direkt weiter) (06:24).
    *   Enorme Datenhistorie (teilweise über 700 Tage rückwirkend) (08:09).
    *   Sehr mächtige Filteroptionen im „Deals“-Bereich der Hauptseite, um nach Rabatt-Prozenten zu sortieren (z. B. „80%“ Rabatt) (09:25).
*   **Beschwerden/Gefahren (09:31 - 10:15 / 12:35):**
    *   Extreme Preisvolatilität: Der Sprecher warnt vor Produkten mit zu instabilen Verläufen, da man sonst auf Ware sitzenbleiben könnte.
    *   Schein-Deals: Manchmal zeigt Keepa einen massiven Preissturz an, der historische Chart beweist jedoch, dass das Produkt fast immer günstig war und nur kurzzeitig künstlich teuer angeboten wurde (Beispiel Bosch-Scheibenwischer bei 12:35).

---

## Was für unsere App wichtig ist

1.  **Direkte Platzierung im Sichtfeld (Pattern):** Der Preisverlauf-Chart sollte direkt auf der Produktdetailseite ohne zusätzliche Klicks sichtbar sein. Das sorgt für maximale Usability.
2.  **Kompakte Tab-Navigation über dem Chart:** Die Aufteilung in „Verlauf“, „Wecker einrichten“, „Produkt-Details“ und „Einstellungen“ direkt am Chart ist extrem übersichtlich und sollte für die eigene App als mobiles Tab-System adaptiert werden.
3.  **Filtermöglichkeit für Datenquellen:** Nutzer müssen im Chart unkompliziert umschalten können, ob sie nur den Plattformpreis (z. B. direkt von Amazon/idealo) oder auch Marktplatz-Händler (neu/gebraucht) sehen wollen. Dies verhindert visuelle Überladung.
4.  **Flexible Benachrichtigungskanäle anbieten:** Neben klassischen Push-Notifications in der App sind E-Mail und Messenger-Integrationen (wie Telegram) ein großer Pluspunkt für die Nutzerbindung.
5.  **Schutz vor Schein-Rabatten:** Unsere App sollte (wie Keepa im Bosch-Beispiel bei 12:35) den „Durchschnittspreis“ berechnen und warnen, wenn ein angeblicher Rabatt in Wahrheit nur das Zurückkehren zum normalen Standardpreis ist.
