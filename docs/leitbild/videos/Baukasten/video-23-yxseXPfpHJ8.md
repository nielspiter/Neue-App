# Baukasten-Apotheke · Video 23: Schulungs-Video: App Mobiler Wareneingang - Teil 1 (XT & IXOS)

Link: https://www.youtube.com/watch?v=yxseXPfpHJ8 · Zweck: Nr. 2 IXOS: Wareneingang per Mobilgerät scannen · ausgewertet 2026-12-14 18:49 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 44095 ein / 6411 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des Schulungsvideos auf Basis Ihrer Vorgaben für das Projekt „Baukasten-Apotheke“.

---

# docs/leitbild/videos/Baukasten-Apotheke/auswertung_video_23.md

## Steckbrief
*   **Länge:** 08:00 Minuten
*   **Sprache:** Deutsch
*   **Art:** Schulungsvideo / Technischer Rundgang (Konfiguration)
*   **Sichtbares Datum oder App-Fassung:** Keine explizite App-Versionsbezeichnung im Text genannt, auf den Bildschirmen ist oben rechts die Versionsnummer „1.0.1.5“ (01:37) bzw. „1.0.1.3“ (06:15) zu sehen. Das gezeigte Handbuch im Web ist auf das Jahr 2016 datiert (02:20).
*   **Gerät:** Mobiler Industriescanner „Xplore DT4100“ (00:36) (basiert auf Android-Betriebssystem, erkennbar an der typischen Android-WLAN-Systemoberfläche bei 03:43).
*   **Welche App(s) gezeigt werden:** „Mobiler Wareneingang“ (01:41) und „Jahresinventur“ (01:41) von PHARMATECHNIK (für XT- und IXOS-Systeme).

---

## Prüfung
Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1.  **00:01** Ein blaues, dreidimensionales, sich drehendes Band-Logo von PHARMATECHNIK auf hellgrauem Grund.
2.  **00:03** Der weiße Schriftzug „PHARMATECHNIK“ mit dem Slogan „Das Beste für Ihre Apotheke!“.
3.  **00:08** Ein weißer Titel-Bildschirm mit blauem Balken oben und unten und dem Text: „Schulungs-Video: App Mobiler Wareneingang – XT PT IXOS“.

---

## Befunde

### Menüleiste
*   **Zahl der Reiter:** Keine klassische Tab-Leiste am unteren Rand vorhanden (01:37). Die Navigation erfolgt über ein Seitenmenü (Burger-Menü) oben links.
*   **Namen & Reihenfolge (Seitenmenü) (07:20):**
    1.  „Einstellungen“ [Einstellungen]
    2.  „Fernwartung“ [Fernwartung]
*   **Untermenü „Einstellungen“ (Reihenfolge von oben nach unten) (03:17):**
    1.  „Host-Konfiguration“ [Host-Konfiguration]
    2.  „Geräte-ID“ [Geräte-ID]
    3.  „WLAN-Konfiguration“ [WLAN-Konfiguration]
    4.  „Verbindungsstatus“ [Verbindungsstatus]
    5.  „App(s) verwalten“ [App(s) verwalten]
    6.  „Techniker-Bereich“ [Techniker-Bereich]

### Startseite von oben nach unten
Auf dem Startbildschirm des Handgeräts (01:37) ist Folgendes zu sehen:
1.  **Statuszeile ganz oben (01:37):**
    *   Links: Burger-Menü-Symbol (Drei Balken).
    *   Zustandsanzeige: „Verbindung aktiv“ [Verbindung aktiv] (oder „Offline“ [Offline] bei 03:17).
    *   Mitte: Geräte-ID, z. B. „GID:007“ [Geräte-ID 007].
    *   Rechts: Batterie-Symbol mit Prozentangabe „100%“, Uhrzeit „11:46“, Versionsnummer „1.0.1.5“.
2.  **Logo-Bereich (01:37):** Großes blaues „P PHARMATECHNIK“-Logo mit Untertitel „Das Beste für Ihre Apotheke!“.
3.  **Hauptschaltfläche 1 (01:37):** Großes blaues Symbol mit einer Transportkarre und dem Text „Mobiler Wareneingang >“ [Mobiler Wareneingang].
4.  **Hauptschaltfläche 2 (01:37):** Großes blaues Symbol mit einem Barcode/Kalender und dem Text „Jahresinventur >“ [Jahresinventur].

### Einstieg/Fragebogen Seite für Seite
*   Nicht im Video (Es gibt keinen Fragebogen oder Onboarding-Assistenten. Die App startet direkt im Hauptmenü).

### Hauptaufgabe Schritt für Schritt
Die Hauptaufgabe in Teil 1 des Videos ist die Erstkonfiguration des Geräts (WLAN, Host-Verbindung und Geräte-ID).

#### Teilaufgabe A: WLAN-Konfiguration (03:17)
1.  **Schritt 1 (03:17):** Tippen auf das Burger-Menü-Symbol oben links.
2.  **Schritt 2 (03:17):** Auswählen des Menüpunkts „WLAN-Konfiguration“ [WLAN-Konfiguration].
3.  **Schritt 3 (03:43):** Aus der Liste der verfügbaren Netzwerke das vom Systempartner eingerichtete WLAN-Netzwerk (im Video: „PTMOBWARENAPP“) durch Tippen auswählen.
4.  **Schritt 4 (03:56):** Eingabe des WLAN-Schlüssels im Feld „Passwort“ [Passwort].
5.  **Schritt 5 (04:07):** Sicherstellen, dass das Häkchen bei „Lock single network“ [Dieses Netzwerk sperren/beibehalten] gesetzt ist.
6.  **Schritt 6 (04:14):** Tippen auf die Schaltfläche „Verbinden“ [Verbinden] unten rechts.
*   *Zahl der Tipps (geschätzt):* **2 Tipps** im Video (Tipp 1: Signalstärke beachten, mindestens zwei Balken erforderlich bei 04:24; Tipp 2: Option „Passwort anzeigen“ nutzen zur Fehlervermeidung bei 04:07).

#### Teilaufgabe B: Host-Konfiguration (Verbindung zum Apotheken-Server) (04:34)
1.  **Schritt 1 (04:50):** Im Einstellungsmenü den Punkt „Host-Konfiguration“ [Host-Konfiguration] auswählen.
2.  **Schritt 2 (04:55):** Tippen auf die Schaltfläche „Automatisch bestimmen“ [Automatisch bestimmen].
3.  **Schritt 3 (05:18):** (Falls die automatische Suche fehlschlägt) Manuelle Eingabe der IP-Adresse im Feld „Host (IP oder Name)“ [Host (IP oder Name)] (z. B. „172.26.89.1“) und Bestätigung mit „Fertig“ auf der Tastatur.
4.  **Schritt 4 (05:30):** Tippen auf das Disketten-Symbol (Speichern) in der oberen Menüleiste.
5.  **Schritt 5 (05:35):** Bestätigen des Info-Fensters („Der Host... wurde erfolgreich gespeichert“) mit „OK“ [OK].
*   *Zahl der Tipps (geschätzt):* **1 Tipp** (Hinweis zur manuellen IP-Eingabe über den Support bei Fehlgeschlagener Suche bei 05:24).

#### Teilaufgabe C: Geräte-ID ändern (05:40)
1.  **Schritt 1 (05:45):** Im Einstellungsmenü den Punkt „Geräte-ID“ [Geräte-ID] auswählen.
2.  **Schritt 2 (05:48):** Bestehende ID im Feld „Geräte-ID“ überschreiben (z. B. auf „002“) mittels der eingeblendeten Zifferntastatur.
3.  **Schritt 3 (05:50):** Speichern über das Disketten-Symbol oben links.
*   *Zahl der Tipps (geschätzt):* **0 Tipps**.

### Ergebnis/Fortschritt/Verlauf
*   **Erfolgsanzeige (05:58):** Nach erfolgreicher Konfiguration erscheinen im Einstellungsmenü grüne Häkchen hinter den konfigurierten Punkten („Host-Konfiguration“, „Geräte-ID“, „WLAN-Konfiguration“).
*   **Statusanzeige (06:43):** Unter „Verbindungsstatus“ [Verbindungsstatus] wird eine detaillierte Liste mit Parametern wie WLAN (aktiviert), Host-IP, Host-Port (8080), SSID und Signalstärke („ausreichender Empfang (3/5)“) angezeigt.
*   **Fehlerfall (06:47):** Bei inaktiver Verbindung erscheint eine rote Fehleranzeige: „Verbindung: inaktiv“ und „Fehler: NetworkError: 99“.

### Einstellungen/Profil
*   **Profil:** Ein Benutzerprofil im klassischen Sinne existiert nicht (nicht im Video). Die Zuordnung erfolgt rein technisch über die „Geräte-ID“ (05:48).
*   **Einstellungen (03:17):** Beinhaltet die technischen Parameter zur WLAN-Kopplung, IP-Adressen-Zuweisung des Host-Rechners sowie App-Updates und Verbindungsdiagnosen.

### Bezahlseite
*   Nicht im Video (Es handelt sich um eine geschlossene B2B-Anwendung für Apotheken-Hardware; Preise, Testzeiten oder Gratis-Grenzen werden nicht erwähnt).

### Konto/Anmeldung
*   Nicht im Video (Kein Log-In-Bildschirm für Mitarbeiter; das Gerät verbindet sich direkt nach der IP-Einstellung mit der lokalen IXOS/XT-Warenwirtschaft).

### Stärken und Beschwerden

#### Gezeigte Stärken (Features):
*   **Fernwartung (07:19):** Integrierter „Fernwartungsassistent“ [Fernwartungsassistent] (07:31), der eine Geräte-Seriennummer und einen temporären Zugangscode (z. B. „8014“) generiert, um dem Support direkten Zugriff auf das Gerät zu gewähren.
*   **Automatische Server-Suche (04:55):** Die Funktion „Automatisch bestimmen“ erleichtert das Finden des Warenwirtschaftsrechners im Netzwerk erheblich.
*   **Visuelle Statushäkchen (05:58):** Schnelle Erkennbarkeit, welche Konfigurationsschritte bereits erfolgreich abgeschlossen wurden.

#### Beschwerden / Einschränkungen / Fehlerquellen im Video:
*   **Signalempfindlichkeit (04:24):** Das Gerät benötigt zwingend konstant mindestens 2 Balken WLAN-Signal für eine fehlerfreie Übertragung.
*   **Netzwerk-Fehlercode 99 (07:11):** Ein unspezifischer „NetworkError: 99“ kann auftreten und erfordert eine manuelle Fehleranalyse anhand einer Liste von fünf möglichen Ursachen (06:50).

---

## Was für unsere App wichtig ist
Aus diesem Video lassen sich 5 wesentliche Muster und Learnings für die Menüführung und Logik unserer eigenen App ableiten:

1.  **Status-Häkchen im Einrichtungsmenü nutzen:** Das Prinzip, erledigte Konfigurationsschritte (wie WLAN-Kopplung oder Server-Verbindung) direkt in der Menüliste mit einem unübersehbaren grünen Häkchen zu markieren (05:58), vermittelt dem Nutzer sofortige Orientierung und sollte kopiert werden.
2.  **Fehlerdiagnose-Assistent integrieren:** Wenn die Verbindung abreißt, sollte die App nicht nur „Fehler“ melden, sondern wie IXOS eine konkrete, nummerierte Checkliste potenzieller Fehlerquellen (z. B. Signal zu schwach, falsche IP, Router-Problem) mitsamt einem eindeutigen Fehlercode für den Support einblenden (06:50).
3.  **„Automatisch bestimmen“-Button für IP-Kopplungen:** Da Apotheken-Mitarbeiter selten IT-Experten sind, ist die automatische Netzwerk-Suche des Host-Systems per Knopfdruck essenziell. Eine manuelle Eingabe darf nur als Fallback-Ebene dienen (05:18).
4.  **WLAN-Sperre („Lock single network“):** Um Verbindungsabbrüche beim Herumlaufen im Lager zu verhindern, sollte die App das Gerät an das spezifische Apotheken-WLAN binden können (04:07), damit es sich nicht automatisch in andere bekannte (Gast-)Netze einwählt.
5.  **Prägnante Warnhinweise bei Signalabfall:** Eine permanente, kleine Anzeige reicht oft nicht aus. Ein visueller Hinweis zur Mindest-Signalstärke (04:24) schützt vor Datenverlusten beim Scan-Vorgang.
