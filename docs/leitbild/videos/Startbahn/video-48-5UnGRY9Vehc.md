# Flug-Tracker · Video 48: How to Log Into FlightAware App

Link: https://www.youtube.com/watch?v=5UnGRY9Vehc · Zweck: Nr. 3 FlightAware: Anmelden in der App · ausgewertet 2026-12-14 19:24 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 4670 ein / 4250 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

# Analyse von Video Nr. 48: „How to Log Into FlightAware App“

**Pfad zur Ablage:** `docs/leitbild/videos/Startbahn/`

---

## Steckbrief

*   **Länge:** 00:44 Minuten
*   **Sprache:** Englisch
*   **Art:** Kurzanleitung / Tutorial
*   **Sichtbares Datum oder App-Fassung:** Nicht im Video angegeben (Dynamic-Island-Design deutet auf iOS 16/17 hin).
*   **Gerät:** iPhone (mit Dynamic Island, z.B. iPhone 14 Pro oder neuer)
*   **Welche App(s) gezeigt werden:** FlightAware

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1.  **00:00** – Der iOS-Home-Bildschirm mit einem roten Widget „Start Pomodoro“ oben links und einem schwarzen Widget „Reminders“ („0 Reminders, All Reminders Completed“) darunter.
2.  **00:08** – Der dunkelblaue Start-/Splash-Screen der FlightAware-App mit einem unscharfen Bild eines Flugzeugs im Hintergrund und dem weißen Logo „FlightAware“ im oberen Drittel.
3.  **00:13** – Ein Webview-Fenster mit der URL `login.flightaware.com` und der Überschrift „Performing security verification“ (Sicherheitsüberprüfung wird durchgeführt) von Cloudflare.

---

## Befunde

### Menüleiste
*   Nicht im Video zu sehen. Es wird kein Hauptbildschirm mit einer Menüleiste oder Reitern gezeigt.

### Startseite (von oben nach unten)
Der erste App-Bildschirm nach dem Öffnen (00:08) zeigt von oben nach unten:
1.  Das weiße Firmenlogo „FlightAware“ mit einer Flugzeug-Silhouette.
2.  Einen großen blauen Button mit der Aufschrift „Join now“ (Jetzt beitreten).
3.  Einen transparenten Button mit weißem Text „Sign in“ (Anmelden).
4.  Einen Text-Link ganz unten mit der Aufschrift „Continue as guest“ (Als Gast fortfahren).

### Einstieg / Fragebogen (Seite für Seite)
Nach dem erfolgreichen Anmelden (00:36) erscheint eine Abfrage zur Personalisierung:
*   **Überschrift:** „Really quick, I'm...“ (Ganz schnell, ich bin...)
*   **Auswahloptionen (blaue Buttons):**
    1.  „An aviation enthusiast“ (Ein Luftfahrt-Enthusiast)
    2.  „A traveler (or meeting a traveler)“ (Ein Reisender (oder einen Reisenden abholen))
    3.  „A member of a flight crew“ (Ein Mitglied einer Flugbesatzung)
    4.  „An airport or FBO operator“ (Ein Flughafen- oder FBO-Betreiber)
*   **Fußzeilentext:** „This information helps us tailor the app to your needs“ (Diese Informationen helfen uns, die App an Ihre Bedürfnisse anzupassen).

### Hauptaufgabe (Anmelden) Schritt für Schritt
*   **Ziel:** Anmeldung im FlightAware-Konto.
*   **Schritte:**
    1.  **Schritt 1 (00:08):** FlightAware-App auf dem Smartphone öffnen. *(Tipps: 1)*
    2.  **Schritt 2 (00:12):** Auf dem Startbildschirm auf „Sign in“ (Anmelden) tippen. *(Tipps: 1)*
    3.  **Schritt 3 (00:13 - 00:29):** Automatische Cloudflare-Sicherheitsüberprüfung abwarten („Performing security verification“ / „Verifying...“). *(Tipps: 0 - läuft im Video automatisch ab)*
    4.  **Schritt 4 (00:30):** In die Eingabemaske „Sign in with email“ (Mit E-Mail anmelden) im Feld „email or username“ (E-Mail oder Benutzername) die Anmeldedaten eingeben. *(Tipps: 1 für Feldaktivierung + Tastatureingabe)*
    5.  **Schritt 5 (00:32):** Auf den blauen Button „Continue“ (Weiter) tippen. *(Tipps: 1)*
    6.  **Schritt 6 (00:33):** Passwort eingeben und bestätigen (wird im Video übersprungen/nicht gezeigt, nur durch die Sprechstimme erwähnt). *(Tipps: ca. 2 für Feldaktivierung, Tastatureingabe und Absenden)*
    7.  **Schritt 7 (00:36):** Eine der vier Optionen im Fragebogen „Really quick, I'm...“ auswählen, um fortzufahren. *(Tipps: 1)*
*   **Geschätzte Gesamtzahl der Tipps (Interaktionen):** ca. 7 Tipps.

### Ergebnis / Fortschritt / Verlauf
*   Nach der Eingabe erscheint ein kurzes grünes Banner mit „Success!“ (Erfolg!) (00:33), gefolgt von der direkten Weiterleitung zum oben beschriebenen Onboarding-Fragebogen (00:36). Der finale Hauptbildschirm der App nach dem Login wird im Video nicht mehr gezeigt.

### Einstellungen / Profil
*   Nicht im Video.

### Bezahlseite
*   Nicht im Video.

### Konto / Anmeldung
*   Die Anmeldung erfolgt über eine externe Webview-Schnittstelle (`login.flightaware.com`). Sie erfordert das Lösen einer automatischen Cloudflare-Sicherheitsbarriere vor der eigentlichen Eingabe von E-Mail und Passwort. Es gibt direkt auf dem Startscreen die Optionen „Join now“ (Registrieren), „Sign in“ (Anmelden) und „Continue as guest“ (Ohne Konto fortfahren).

### Stärken und Beschwerden
*   Nicht im Video (keine Nutzerbewertungen oder direkte App-Kritiken enthalten).

---

## Was für unsere App wichtig ist

1.  **Gast-Zugang direkt anbieten:** Die Platzierung von „Continue as guest“ (Als Gast fortfahren) direkt auf dem allerersten Bildschirm ist ein hervorragendes Muster, um die Hürde für Erstnutzer so gering wie möglich zu halten.
2.  **Rollenbasierte Personalisierung:** Der kurze, visuell ansprechende Fragebogen direkt nach dem ersten Login („Really quick, I'm...“) ist ein sehr gutes UX-Muster. Wenn wir wissen, ob der Nutzer ein Luftfahrt-Fan (Enthusiast) oder ein normaler Passagier (Traveler) ist, können wir das Interface unserer App gezielt anpassen.
3.  **Medienbruch beim Login vermeiden (Schwachstelle):** Der Wechsel von der nativen App-Oberfläche zu einer Webview-Sicherheitsüberprüfung (Cloudflare-Captcha unter `login.flightaware.com`) wirkt störend und unprofessionell. Für unsere eigene App sollten wir ein rein natives, nahtloses Login-Verfahren ohne Captcha-Wartezeiten anstreben.
4.  **Klares, fokussiertes Start-Layout:** Wenige, aber eindeutige Call-to-Action-Buttons beim ersten App-Start (Registrieren, Einloggen, Gastzugang) verhindern, dass der Nutzer direkt beim Start überfordert wird.
