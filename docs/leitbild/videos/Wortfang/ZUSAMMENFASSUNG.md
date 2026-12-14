# Leitbild aus Videos: Wortfang

Grundlage: 35 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:21 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die sachliche Zusammenfassung der vorliegenden YouTube-Videoauswertungen zur Leitbild-App im Projektzweig `claude/sprachen-leitbild`. Die Auswertungen beziehen sich auf den Stand von 2026 (nach dem Reiter-Umbau). Widersprüche und funktionale Weiterentwicklungen zwischen älteren und neueren Versionen sind unter Angabe der Video-Nummern und Zeitmarken aufgeführt.

---

## Kurzurteil (3 Sätze)
Die analysierten Videos zeigen eine hochgradig spielerische Lernumgebung, die durch visuelle Anreize, Streaks und Ligen die tägliche Nutzung wirksam fördert. Gleichzeitig offenbaren sich funktionale Schwächen wie das restriktive Energie-System der Gratis-Version und eine unzureichende Grammatikvermittlung, die den tatsächlichen Lernerfolg bremsen. Für das eigene Leitbild ist eine Kombination aus spielerischer Motivation, alltagsrelevanten Inhalten und einer lernfördernden, hürdenfreien Fehlerkorrektur zu empfehlen.

---

## Menüleiste

Die Menüleiste am unteren Bildschirmrand (bzw. links in der Desktop-Weboberfläche) wurde im Zuge der Updates bis 2026 stark umstrukturiert. 

| Position | Name original | Name deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Home` / `Learn` | Startseite / Lernen | Haupt-Lernpfad mit Lektionsknoten | Video 17 (01:52), Video 23 (00:00) |
| **2** | `Practice` | Üben | Übungs-Zentrale (Sprechen, Hören, Fehler wiederholen) | Video 17 (04:31) |
| **3** | `Profile` | Profil | Nutzerprofil, Freundesliste, Erfolge | Video 17 (01:57) |
| **4** | `Video Call` | Videocall | KI-gestütztes, freies Sprechen mit Charakter Lily | Video 17 (04:44) |
| **5** | `Subscription` | Abonnement / Shop | Vergleich der Bezahlstufen (Super / Max) | Video 17 (04:58), Video 23 (01:27) |
| **6** | `Feed` | Feed | Mitteilungen und Aktivitäten von Freunden | Video 17 (05:23), Video 23 (01:22) |

### Widersprüche und Evolution der Menüleiste:
* **Entwicklung der Reiter-Zahl:** Ältere App-Fassungen nutzten ein 5-Reiter-System ohne Textbeschriftung (Haus, Buch, Profil, Schild, Shop; Video 14 [00:00]). Spätere Versionen erweiterten dies auf 6 Icons (Video 3 [05:01], Video 6 [01:52]). 
* **Der 2026er-Umbau (Video 17 vs. Video 23):** In der aktuellen iOS-Version 2026 (Video 17 [01:52]) sind **6 Reiter** integriert, wobei Premium-Features wie `Video Call` und `Subscription` eigene Plätze erhalten. In der gezeigten deutschen Fassung von 2025/2026 (Video 23 [00:00], [01:34]) wurde die Leiste hingegen auf **5 Reiter** gestrafft (Haus/Lernpfad, Schatztruhe/Missionen, Pokal/Ligen, Glocke/Feed, Eulen-Symbol/Abo); die Bereiche `Profil`, `Videocall` und `Übungen` wurden hier sauber in ein schwebendes Drei-Punkte-Menü (`...`) ausgelagert.

---

## Startseite (von oben nach unten)

Die Startseite (Lernpfad-Ansicht) ist vertikal wie folgt aufgebaut:

1. **Kopfzeile (Header):**
   * **Ganz links:** Flaggen-Symbol der aktuell gelernten Sprache mit Anzeige des Kurs-Niveaus (z. B. französische Flagge mit der Zahl „1“; Video 17 [01:52]).
   * **Mitte links:** Flammen-Symbol für die tägliche Serie (Streak) mit dem aktuellen Zähler (Video 17 [01:52], Video 23 [00:00]).
   * **Mitte rechts:** Blaues Edelstein-Symbol (In-App-Währung „Gems“) mit dem Kontostand (Video 17 [01:52], Video 23 [00:00]).
   * **Ganz rechts:** Ein rosa Batterie-/Blitz-Icon (Energie-Anzeige, Standardwert „25“; Video 17 [01:52], Video 23 [00:00]). 
     * *System-Widerspruch:* Ältere oder alternative App-Versionen zeigen an dieser Stelle ein rotes Herz-Symbol für verbleibende Leben (Standardwert „5“; Video 3 [05:01], Video 14 [00:00], Video 22 [00:16]). Laut Video 1 und Video 10 wurde das Herz-System ab Juli 2025 schrittweise durch das Energie-System (Batterie) ersetzt. Premium-Nutzer sehen an dieser Stelle ein blaues Unendlichkeits-Symbol `∞` (Video 4 [02:41], Video 27 [00:02]).
2. **Abschnitts-Banner (Sektions-Header):**
   * Ein farbiger, horizontaler Kasten (z. B. grün, blau oder rot; Video 17, 23, 28), der die aktuelle Sektion und Einheit ausweist (z. B. „SECTION 1, UNIT 1: Order at a café“; Video 17 [01:52]).
   * **Handbuch-Button:** Rechts im Banner befindet sich ein Notizbuch-Symbol, das zum `GUIDEBOOK` / `Handbuch` mit Beispielsätzen und Grammatik-Kurzhinweisen führt (Video 1 [01:28], Video 23 [00:00]).
3. **Hauptbereich (Lernpfad / „The Path“):**
   * Ein linearer, vertikal geschwungener Zickzack-Pfad aus kreisförmigen Knotenpunkten (Lektions-Icons wie Sterne, Truhen, Bücher, Kopfhörer; Video 17 [01:52], Video 22 [00:16]).
   * **Aktive Lektion:** Der aktuell freigeschaltete Knoten leuchtet farbig (grün oder blau) und ist pulsierend animiert (Video 8 [00:08], Video 22 [00:16]).
   * **Gesperrte Inhalte:** Zukünftige Pfadabschnitte sind ausgegraut und mit Schloss-Symbolen versehen (Video 3 [05:01], Video 23 [00:57]).
   * **Spielfiguren:** Animierte Charaktere (z. B. Lily, Oscar) stehen direkt neben dem Pfad (Video 9 [05:32], Video 23 [00:00]).
4. **Sprung-Schaltfläche („Jump Here“):**
   * Am Ende einer abgeschlossenen Sektion befindet sich eine lila/blaue Schaltfläche mit einem Schnelllauf-Symbol `>>`, um zu späteren Abschnitten abzukürzen (Video 8 [00:26], Video 23 [00:59]).

---

## Kernabläufe

### 1. Ablauf einer Standard-Lektion
1. **Initiierung:** Der Nutzer tippt auf den aktivierten, pulsierenden Knoten des Lernpfads. Ein modales Pop-up zeigt das Thema, den Fortschritt (z. B. „Lektion 2 von 4“) und die erreichbaren Erfahrungspunkte (z. B. „START +20 XP“; Video 17 [02:40], Video 22 [01:19]).
2. **Start:** Die Lektion lädt. Am oberen Rand füllt sich mit jeder richtigen Antwort ein grüner Fortschrittsbalken (Video 17 [02:43]).
3. **Aufgabenarten im Wechsel:**
   * *Bilderauswahl (New Word):* Zuordnung eines Begriffs zu vier bebilderten Karten (Video 17 [02:43]).
   * *Hörverstehen & Satzbau:* Ein Satz wird vorgelesen; der Nutzer baut ihn aus vorgegebenen Wort-Bausteinen („Word Bank“) zusammen (Video 15 [01:30], Video 17 [03:00]).
   * *Sprechaufgabe:* Einblenden eines Charakters; der Nutzer spricht den Satz nach Betätigen einer Aufnahmetaste ein (Video 3 [05:22], Video 17 [03:06]).
   * *Zuordnen:* Zusammengehörige Wortpaare der Ausgangs- und Zielsprache müssen angetippt werden (Video 1 [03:33], Video 7 [00:45]).
   * *Freitext-Eingabe:* Manuelle Eingabe von Vokabeln oder Sätzen über die Smartphone-Tastatur (Video 4 [03:51], Video 14 [06:43]).
4. **Fehler-Korrekturschleife:** Am Ende der Lektion werden falsch beantwortete Aufgaben unter dem Banner „PREVIOUS MISTAKE“ so lange wiederholt, bis sie korrekt gelöst wurden (Video 3 [08:39], Video 28 [03:24]).
5. **Ergebnis-Präsentation:** Nach erfolgreichem Abschluss erscheint ein Jubelbildschirm mit Konfetti-Animation und drei Leistungskacheln: Gesamt-XP (inklusive Boni), benötigte Zeit und die Genauigkeit in Prozent (Video 3 [09:11], Video 15 [01:34], Video 22 [02:09]).
* **Zahl der Tipps:** Während der Aufgaben ist standardmäßig **maximal 1 interaktiver Tipp** verfügbar (beim Antippen blau unterstrichener Vokabeln öffnet sich ein kleiner Übersetzungs-Tooltip; Video 1 [03:47], Video 3 [06:26], Video 25 [00:23]).

### 2. Ablauf eines KI-Videoanrufs („Video Call with Lily“ – Duolingo Max)
1. **Start:** Der Anruf wird über den Übungsbereich oder direkt auf dem Pfad gestartet (Video 17 [04:44], Video 35 [05:21]).
2. **Verbindungsaufbau:** Ein lila Ladebildschirm „Calling Lily...“ erscheint mit einem pulsierenden Avatar und einem roten Hörer-Button zum Auflegen (Video 31 [00:03], Video 35 [05:27]).
3. **Gesprächsführung:** Die KI (Goth-Charakter Lily) „hebt ab“ und spricht im Vollbildmodus auf der Zielsprache (Video 31 [00:06]). Unterstützend können Untertitel mitlaufen (Video 32 [02:56]).
4. **Sprechphase des Nutzers:** Der Nutzer antwortet frei über ein Mikrofon-Symbol. 
   * *Evolution der Steuerung:* In neueren Versionen bricht die Spracherkennung nicht mehr bei kurzen Pausen automatisch ab, sondern der Nutzer bestimmt den Zeitpunkt über eine manuelle „I'm done“-Taste selbst (Video 35 [16:06]).
5. **Kontextuelles Gedächtnis:** Lily reagiert dynamisch, erklärt Vokabellücken im Gesprächsfluss und merkt sich persönliche Fakten für zukünftige Anrufe (Video 34 [02:30], Video 35 [08:09]). Das Telefonat ist auf ca. 3 Minuten begrenzt (Video 34 [01:45]).
6. **Nachbereitung:** Nach dem Auflegen zeigt eine Feedbackseite den Textverlauf. 
   * **Zahl der Tipps:** In der Übersicht werden **2 konkrete Hilfestellungen** generiert: Ein „Key Takeaway“ (Erfolgsanalyse) und ein Grammatik-Tipp mit anschließender „Try again“-Option (Video 32 [03:18], Video 35 [08:42]).

### 3. Ablauf der KI-Funktion „Explain My Answer“
1. **Trigger:** Der Nutzer macht bei einer Übersetzungsaufgabe einen Fehler. Es erscheint das rote Fehler-Banner (Video 36 [00:39]).
2. **Aktivierung:** Über dem Fortfahren-Button erscheint die Option „EXPLAIN MY ANSWER“ (Video 36 [00:39]).
3. **Interaktion:** Ein Chat-Interface mit dem Roboter-Duo öffnet sich. Die KI schlüsselt die verletzte Grammatikregel individuell auf (Video 34 [03:22], Video 36 [00:40]).
4. **Fortführung:** Vorgefertigte Buttons (z. B. „Zeig mir ein Beispiel“) erlauben ein Weiterfragen per Klick (Video 36 [00:18]).
* **Zahl der Tipps:** **1 detaillierter, kontextbezogener Grammatik-Tipp** pro Fehler (Video 36 [00:40]). 
* *Widerspruch zur Einstufung:* Während die Funktion anfangs exklusiv der teuersten Abo-Stufe „Max“ vorbehalten war (Video 11 [00:50]), wurde sie laut Blogbeitrag im Januar 2026 für Hauptkurse (Spanisch/Französisch) für alle Nutzer kostenlos freigeschaltet (Video 1 [03:07], Video 34 [03:12]).

---

## Weitere Bildschirme

* **Üben-Reiter (Practice Hub):** Bündelt gezielte Wiederholungen. Er ist aufgeteilt in standardmäßige Features (Fehler-Wiederholung, Vokabellisten, Hör- und Sprechübungen) und KI-gestützte Premium-Features wie die Rollenspiele und Videoanrufe (Video 1 [02:42], Video 17 [04:31], Video 33 [00:21]).
* **Ligen (Bestenlisten):** Ein wöchentliches Ranglistensystem (z. B. Bronze-, Smaragd-, Obsidian- oder Diamant-Liga). Die Plätze 1 bis 30 werden visualisiert; ein grünes Banner markiert die „PROMOTION ZONE“ für den Aufstieg. Inaktive Nutzer werden durch ein schlafendes Maskottchen ermahnt (Video 7 [02:34], Video 23 [01:18]).
* **Aufgaben / Missionen (Quests):** Unterteilt in „Missionen“ (Tagesaufgaben, z. B. „Schließe eine Lektion ab“; Video 23 [01:03]), „Plaketten“ (Monats-Challenges zum Sammeln von Abzeichen; Video 4 [03:04]) und „Freundes-Duelle“ (Zeit-Herausforderungen über 2 Tage; Video 4 [03:04]).
* **Einstellungen & Profil:** Das Profil dokumentiert Registrierungsdaten, Streak-Rekorde, Gesamt-XP, freigeschaltete Abzeichen sowie die Freundesliste (Video 15 [00:50], Video 19 [00:25]). Die Einstellungen verwalten Soundeffekte, haptisches Feedback, Benachrichtigungen (Erinnerungen, Freunde, Ligen) und das gewählte Abonnement (Video 17 [05:38]).
* **Sonderfunktion Schach-Kurs (Video 26):** Ein Schach-Lernmodul, das wie ein Sprachkurs geladen wird (Video 26 [00:47]). Es erfasst das Vorwissen (Einstufung bis „Elo-Zahl 1000+“) und vermittelt die Bewegungsregeln einzelner Figuren didaktisch stark reduziert auf einem vereinfachten Mini-Spielfeld durch das Einsammeln von Sternen (Video 26 [01:01], [01:59]).

---

## Einstieg und Bezahlseite

### Einstieg und Fragebogen (Onboarding)
Die App ermöglicht den Einstieg und das Absolvieren des ersten Einstufungstests komplett ohne vorherige Registrierung (Video 17 [01:47], Video 28 [03:56]). 
* **Der Fragebogen-Ablauf:**
  1. Sprachauswahl (Zielsprache; Video 28 [01:04]).
  2. Bestätigung der Systemsprache (z. B. Hindi für Englischlernende; Video 18 [01:16]).
  3. Abfrage des Lern-Grundes (Reise, Beruf, Schule etc.; Video 28 [01:36]).
  4. Festlegen des täglichen Zeit-Ziels (5 bis 20 Minuten mit motivierenden Labels wie „entspannt“ oder „verrückt“; Video 28 [01:45]).
  5. Berechtigung für System-Mitteilungen (Notification-Hook; Video 18 [02:12], Video 28 [01:54]).
  6. Einstufung (Komplettanfänger vs. Einstufungstest; Video 17 [01:49], Video 28 [02:22]).
* **Registrierungszwang (Hauptbeschwerde):** Erst nach dem Durchlaufen des Einstufungstests (Dauer ca. 3–5 Minuten, nicht überspringbar) kann das eigentliche Benutzerkonto erstellt werden (Video 28 [02:55], [03:56]). Die Registrierung erfolgt über Alter, Name, E-Mail-Adresse und Passwort oder über Social-Logins (Google, Facebook, Apple; Video 20 [00:17], Video 28 [04:00]).

### Bezahlseiten und Abonnements
Die Paywall öffnet sich über das Eulen-Symbol im Menü, beim Klicken auf die Energieanzeige oder nach Lektionen als Werbe-Overlay (Video 17 [04:58], Video 23 [01:27], Video 29 [02:39]).

* **Abonnement-Stufen:**
  1. **Gratis-Plan:** Kostenlos, enthält jedoch begrenzte Energie/Leben sowie nach jeder Lektion nicht überspringbare Werbung (20–30 Sek.; Video 12 [01:31], Video 29 [00:24]).
  2. **Super Duolingo (Einzel- / Familientarif):** Werbefreiheit, unbegrenzte Energie, gezielte Fehlerüberprüfung.
  3. **Duolingo Max (Einzel- / Familientarif):** Alle Super-Vorteile plus exklusive KI-Features (Videoanrufe, Rollenspiele; Video 17 [05:19], Video 36 [00:20]).
* **Preise (ausschließlich in $ und CHF deklariert; Preise in € zeigt kein Video):**
  * *Super Duolingo:* Ca. **13 $ / Monat** (Video 15 [01:49]) bzw. gestaffelt von 10–13 $ monatlich bis zu 80–120 $ jährlich im US App Store (Video 1 [02:49]). In der Schweiz **15 CHF / Monat** oder **90 CHF / Jahr** (Einzel) und **130 CHF / Jahr** (Familie; Video 6 [15:19]).
  * *Duolingo Max:* **13.99 $ / Monat** (jährlich 167.99 $) für Einzelnutzer oder **19.99 $ / Monat** (jährlich 239.99 $) im Familientarif (Video 7 [02:19]).
* **Testzeit:** Standardmäßig 1 Woche (7 Tage) kostenlos (Video 2 [01:29], Video 12 [01:20]). Teilweise werden in Aktionen 2 Wochen (14 Tage) kostenlos angeboten (Video 10 [00:17], Video 36 [00:17]). Ein Info-Grafik-Ablauf zeigt transparent: Freischaltung Tag 0, Erinnerung Tag 5, Abbuchung Tag 7 (Video 2 [01:48], Video 12 [02:33]).

---

## Energie leer

Free-Nutzer starten täglich mit einer vollen Ladung von **25 Energiepunkten** (Batterie-Symbol; Video 10 [00:48], Video 29 [00:08]).
* **Energie-Abzug:** Seit dem Update im Juli 2025 zieht **jede** beantwortete Frage (unabhängig davon, ob richtig oder falsch) exakt **1 Energiepunkt** ab (Video 1 [02:23], Video 10 [00:38], Video 29 [00:10]).
* **Herzen-System (Kontradiktion):** In einigen 2026er-Szenen ist noch das alte Herzen-System (5 Herzen) aktiv (Video 17 [01:52], Video 22 [00:16]). Hier verliert man ein Herz nur bei einer Falschantwort (Video 3 [08:12]).
* **Zustand bei 0 Energie / 0 Herzen:** Das Absolvieren regulärer Lektionen wird gesperrt (Video 14 [04:58], Video 15 [01:41]).
* **Optionen bei leerer Energie:**
  1. *Warten (Regeneration):* Ein Herz regeneriert sich alle 5 Stunden (Video 14 [05:15]). Beim Batteriesystem lädt sich die Energie über Zeit auf, oder man wartet 18 Stunden (Video 15 [05:20], Video 29 [00:42]).
  2. *In-App-Währung nutzen:* Sofortiges Aufladen kostet **500 Edelsteine** (Video 17 [04:20], Video 29 [00:08]) bzw. 450 Kristalle (Video 14 [04:58]).
  3. *Werbung ansehen:* Erhalt von +5 Energiepunkten pro geschaltetes Werbevideo (Video 17 [04:20], Video 29 [00:43]).
  4. *Fehler wiederholen (Practice):* Das kostenfreie Wiederholen falscher Aufgaben im Übungs-Hub regeneriert Energie/Herzen (Video 14 [05:15], Video 30 [00:24]).
  5. *Abonnement abschließen:* Upgrade auf Super/Max für unbegrenzte Energie (Video 17 [04:20], Video 29 [00:08]).
  6. *Gratis-Bonus:* Einmaliges Abrufen von +2 Energiepunkten (danach 4 Stunden Sperre; Video 29 [00:46]).
  7. *Erfolgserlebnisse:* Richtige Antwort-Serien im laufenden Unterricht schicken fliegende Indikatoren (+3 / +4 Energie) zurück auf das Batteriekonto (Video 30 [00:18]).

---

## Stärken und Beschwerden laut Videos

### Stärken:
* **Gamification-Zyklen:** Streaks, Ligen und Belohnungstruhen motivieren stark zum täglichen Lernen (Video 3 [02:52], Video 6 [10:26], Video 15 [02:23]).
* **Widgets zur Motivation:** Interaktive Widgets auf dem Handy-Startbildschirm (z. B. Duo vor brennendem Haus bei „Streak-Gefahr“) fördern die Kundenbindung (Video 28 [03:49], Video 33 [00:00]).
* **Micro-Learning:** Extrem kurze Lerneinheiten (2 bis 5 Minuten) lassen sich nahtlos in den Alltag integrieren (Video 3 [01:46], Video 5 [03:39], Video 7 [00:58]).
* **Mündliche Interaktion ohne Sprechangst:** Die KI-Videoanrufe mit Gelassenheit und sarkastischer Goth-Persona („Lily“) bauen nachweislich Hemmschwellen ab (Video 31 [00:22], Video 34 [01:21]).
* **Didaktisch wertvolle KI-Funktionen:** „Explain My Answer“ löst die Frustration von reinem Richtig/Falsch-Feedback, indem Grammatikfehler direkt im Kontext verständlich erklärt werden (Video 12 [00:40], Video 36 [00:32]).
* **Unterbrechungsfreie Audio-Eingabe:** Die Einführung des manuellen „I'm done“-Aufnahmeknopfs verhindert ein vorzeitiges Abbrechen der Spracherkennung bei Denkpausen (Video 35 [16:06]).

### Beschwerden:
* **Das Energie-System (July 2025):** Dass fehlerfreie Antworten genauso Energie kosten wie falsche, wird als Bestrafung für gutes Lernen und aggressive Geldmacherei („Money Grab“) empfunden (Video 1 [05:31], Video 10 [02:15], [02:42]).
* **Hoher Werbedruck:** Das Schalten von 20–30 Sekunden langer Pflichtwerbung nach jeder Lektion in der Gratis-Version zerstört den Lernfluss (Video 6 [15:05], Video 29 [00:24]).
* **Mangelnder Praxisbezug:** Sätze wirken oft willkürlich zusammengestellt und besitzen keinen alltagstauglichen Wert für Reisen oder echte Konversationen (Video 1 [05:20], Video 15 [04:29], Video 16 [00:24]).
* **Keine tiefgehende Grammatik:** Die Grammatikvermittlung ist unzureichend; theoretische Erklärungen sind in kurzen Guidebooks versteckt (Video 1 [04:42], Video 2 [00:58], Video 4 [00:55]).
* **Gedrechselter Einstieg:** Der Zwang, vor einer Account-Erstellung einen kompletten 3- bis 5-minütigen Test durchlaufen zu müssen, frustriert Neunutzer (Video 28 [02:55]).
* **Unklare Toleranzgrenzen:** Die Bewertung von Tippfehlern („Typos“) agiert unvorhersehbar und zieht manchmal fehlerhaft Herzen ab (Video 7 [03:04]).

---

## Empfehlungen für unsere App (5–10 Punkte)

1. **Einklappbare Einheiten-Übersicht statt Scroll-Falle:** Ein klares, kapitelweise gegliedertes und einklappbares Menü verhindert, dass fortgeschrittene Nutzer auf einem endlos langen, linearen Pfad scrollen müssen, um ältere Lektionen zu wiederholen.
2. **Hürdenfreie Registrierung und freie Navigation:** Ermögliche Neunutzern, die Registrierung und Einstufungstests jederzeit zu überspringen. Der Zugang zur App sollte unmittelbar nach der Installation mit minimalen Klicks offenstehen.
3. **Lernfördernde Fehlerkorrektur statt harter Sperren:** Verzichte auf ein blockierendes Energie-System. Fehler sollten keine Sperrzeiten oder Bezahlschranken nach sich ziehen, sondern zusätzliche, didaktisch wertvolle Wiederholungsaufgaben aktivieren.
4. **Fehlertoleranz transparent kommunizieren:** Etabliere eine nachvollziehbare Logik für Tippfehler. Reine Schreibfehler sollten als solche deklariert und verziehen werden, während grammatikalische Fehler klar korrigiert werden.
5. **KI-Dialogpartner mit Charakter und Gedächtnis:** Entwickle für Sprachübungen klar charakterisierte KI-Schnittstellen (wie die sarkastische Lily), die sich persönliche Fakten der Nutzer über Sitzungen hinweg merken. Das steigert die emotionale Bindung und simuliert echte Beziehungen.
6. **Manuelle Pausensteuerung bei Audio-Eingaben:** Nutze bei freien Sprechübungen einen manuellen Bestätigungsbutton („Ich bin fertig“). Dies gewährt Nutzern beim Satzbau in der Fremdsprache stressfreie Denkpausen.
7. **Visuelle Bestätigung nach jedem Schritt:** Implementiere am unteren Bildschirmrand ein farbcodiertes Feedback-Banner mit motivierenden Worten („Klasse!“, „Sehr gut!“), das nach der Beantwortung sofort Klarheit schafft.
8. **Kontextsensitive Grammatik-Erklärungen direkt am Fehler:** Platziere einen Hilfe-Button unmittelbar auf dem Fehlerbildschirm, der dem Nutzer eine kompakte Grammatikerklärung liefert, anstatt ihn mit einer bloßen Richtig/Falsch-Meldung im Unklaren zu lassen.

---

## Lücken (was kein Video zeigt)

Folgende Aspekte werden in keinem der Videos demonstriert oder spezifiziert:
* **Abonnement-Preise in Euro (€):** Es werden ausschließlich Preise in US-Dollar (`$`) oder Schweizer Franken (`CHF`) genannt und eingeblendet.
* **Präzise Energie-Regenerationsrate:** Die genaue Aufladezeit für eine einzelne Energieeinheit im Batteriesystem wird nicht genannt (es werden lediglich unvollständige Countdown-Timer von fast 25 Stunden oder eine Gesamtwartezeit von 18 Stunden erwähnt).
* **Onboarding-Prozesse von Mitbewerbern:** Es existiert kein detaillierter, schrittweiser Einrichtungs-Rundgang für Babbel oder Busuu (nur deren uneingeloggte Landingpages oder vereinzelte Lektionsausschnitte werden gezeigt).
* **Der mobile Ligen-Reiter im Detail:** Das Schild-/Pokal-Icon wird in den mobilen Screencasts nicht aktiv geöffnet; die Ranglisten-Detailseiten werden ausschließlich in der Desktop-Webansicht gezeigt.
* **Tiefe Profileinstellungen auf Mobilgeräten:** Obwohl das Zahnrad-Menü kurz geöffnet wird, fehlt eine detaillierte Vorführung der spezifischen In-App-Bereiche wie Passwortverwaltung, Duolingo for Schools oder detaillierte Datenschutzeinstellungen.
