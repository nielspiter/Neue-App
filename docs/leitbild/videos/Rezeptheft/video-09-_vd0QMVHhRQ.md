# Rezepte & Wochenplan · Video 9: How To Save A Recipe From TikTok To ReciMe ! Tutorial

Link: https://www.youtube.com/watch?v=_vd0QMVHhRQ · Zweck: Import TikTok („Mehr“ im Teilen-Menü), Video ohne Beschriftung, Tipp-Zahl · ausgewertet 2026-12-14 18:07 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 11560 ein / 1177 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die sachliche Auswertung des Videos gemäß den vorgegebenen Regeln.

---

## Steckbrief

* **Länge:** 01:59 (1 Minute 59 Sekunden)
* **Sprache:** Englisch (Voiceover)
* **Art:** Tutorial / Test
* **Sichtbares Datum / App-Fassung:** Im Sprechertext wird „2025 version“ (unsicher, im UI nicht als Text verifiziert) genannt. Uhrzeit in der Statusleiste: 8:33–8:35.
* **Gerät:** iPhone (iOS, Dynamic Island oben sichtbar)
* **Gezeigte App(s):** TikTok, ReciMe

---

## Prüfung

* **00:00:** iOS-Startbildschirm mit mehreren App-Icons (u. a. TikTok, ReciMe, Discord, Instagram).
* **00:16:** Die App TikTok öffnet sich auf der Seite "Inbox" („Posteingang“).
* **00:24:** TikTok-Video-Feed mit einem Mann, der in die Kamera spricht (Text-Overlay: "My students surrounding for stories or life lessons is among the best moments of my life").

---

## Befunde

### Import über Teilen-Menü / Zwischenablage mit Tipp-Zahl

Der Import wird im Video über das Kopieren des Links in TikTok und das Erkennen der Zwischenablage in ReciMe gezeigt (nicht direkt über das System-Teilen-Menü „Mehr“):

1. **00:16:** Öffnen der TikTok-App (1 Tipp).
2. **00:39:** Tippen auf das Teilen-Symbol (Pfeil nach rechts) am rechten Bildschirmrand im TikTok-Video (1 Tipp).
3. **00:48:** Im Menü "Send to" („Senden an“) auf das Icon "Copy link" („Link kopieren“) tippen (1 Tipp). Es erscheint kurz die Meldung "Link copied" („Link kopiert“) (00:50).
4. **00:54:** Wechseln zum Home-Bildschirm und Öffnen der App "ReciMe" (1 Tipp).
5. **00:56:** Die ReciMe-App öffnet sich. Am unteren Bildschirmrand erscheint automatisch ein Pop-up-Banner: "Save your recipe – A website URL was detected in your clipboard." („Speichere dein Rezept – Eine Website-URL wurde in deiner Zwischenablage erkannt.“). Tippen auf den orangen Knopf "Paste" („Einfügen“) (1 Tipp).
6. **01:01:** Eine Webview-In-App-Browser-Ansicht der TikTok-URL lädt. Am unteren Rand befindet sich die orange Schaltfläche "Import to ReciMe" („In ReciMe importieren“). Tippen auf diese Schaltfläche (1 Tipp).
7. **01:05:** Ein Ladebildschirm mit ReciMe-Logo und dem Text "Importing..." („Importieren...“) erscheint.
8. **01:08:** Da das ausgewählte TikTok-Video kein Rezeptvideo war, erscheint eine Fehler- / Hinweisseite mit einer Brot-Illustration und folgendem Text:
   * Überschrift: "Oh no!" („Oh nein!“)
   * Text: "We couldn't find a full recipe on this site. Would you like to review the results and copy/paste the missing information?" („Wir konnten auf dieser Seite kein vollständiges Rezept finden. Möchtest du die Ergebnisse überprüfen und die fehlenden Informationen kopieren/einfügen?“)
   * Schaltflächen: "Review Import" („Import überprüfen“) und "No thanks" („Nein danke“).
   * Unten: "Alternatively, contact us to report an issue" („Alternativ kontaktiere uns, um ein Problem zu melden“).

* **Gesamtzahl der Tipps:** Ca. 6 Tipps.

### Einstieg / Fragebogen und Bezahlseite
* nicht im Video.

### Plan (Wochenplan)
* nicht im Video.

### Einkaufsliste inkl. Zusammenzählen gleicher Zutaten
* nicht im Video.

---

## Was für unsere App wichtig ist

* **Automatische Erkennung der Zwischenablage beim App-Start:** ReciMe erkennt beim Öffnen sofort, ob sich eine URL im Clipboard befindet, und blendet direkt ein Overlay ("Save your recipe - Paste") ein. Das erspart das manuelle Navigieren zu einem Import-Suchfeld.
* **In-App-Webview zur Bestätigung:** Vor dem KI-Parsing wird die Ziel-URL in einem integrierten Browserfenster mit einem festen Footer-Button ("Import to ReciMe") angezeigt.
* **Fehlerbehandlung bei fehlenden Rezeptdaten (Graceful Degradation):** Kann der Parser kein vollständiges Rezept extrahieren, bricht die App nicht unkontrolliert ab. Sie zeigt eine verständliche Dialogseite ("Oh no!") und bietet dem Nutzer an, die bisherigen Teilergebnisse manuell zu überprüfen ("Review Import") oder abzubrechen ("No thanks").
* **Nutzerführung bei Fehleingaben:** Das Video demonstriert den Fall eines Imports ohne Rezeptinhalt. Für die eigene App-Entwicklung ist diese Rückfallebene wichtig, wenn Links von Plattformen wie TikTok importiert werden, deren Beschriftung/Inhalt nicht strukturiert ist.
