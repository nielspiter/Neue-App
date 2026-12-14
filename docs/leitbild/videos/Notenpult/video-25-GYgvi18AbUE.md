# Notenpult · Video 25: Simply Piano: Nein, Danke! Autodidaktisch Klavier lernen

Link: https://www.youtube.com/watch?v=GYgvi18AbUE · Zweck: Deutsch, Kritik · ausgewertet 2026-12-14 18:52 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 36861 ein / 4564 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Pfad: `docs/leitbild/videos/Notenpult/`

# Auswertung YouTube-Video Nr. 25: „Simply Piano: Nein, Danke! Autodidaktisch Klavier lernen“

## Steckbrief
*   **Länge**: 06:37 Minuten (00:00 bis 06:37)
*   **Sprache**: Deutsch
*   **Art**: Erfahrungsbericht / Kritik
*   **Sichtbares Datum / App-Fassung**: Keine Versionsnummer sichtbar. Entstehungszeitraum während der Pandemie ersichtlich durch Erwähnung von Regenbogen-Bildern in Fenstern („bleibt gesund“ bei `05:15`).
*   **Gerät**: iPad (auf dem Notenpult eines akustischen Klaviers platziert).
*   **Gezeigte App(s)**: Simply Piano.

---

## Prüfung
Die ersten drei sichtbaren Dinge im Video:
1.  **00:00**: Das Gesicht der Sprecherin („Klimpertina“) in einer Nahaufnahme vor dem dunklen Holzgehäuse ihres Klaviers.
2.  **00:12**: Die Sprecherin steht in einer Halbtotalen neben ihrem Klavier, trägt eine Brille und ein türkisfarbenes T-Shirt.
3.  **00:26**: Ein iPad steht auf dem Notenständer des Klaviers und zeigt die geöffnete Simply Piano-App mit blauem Hintergrund.

---

## Befunde

### Menüleiste
*   Nicht im Video zu sehen.

### Startseite
*   Nicht im Video zu sehen.

### Fragebogen beim Einstieg
*   Nicht im Video zu sehen.

### Bezahlseite
*   Preise, Probezeit, Rabatte oder Knöpfe sind nicht im Video zu sehen.
*   Die Sprecherin erwähnt lediglich, dass sie die App (das Abonnement) gekündigt hat (`02:17`), da sie aufgrund von Erkennungsproblemen nicht mehr weiterkommt.

### Ablauf „Lektion starten → spielen → Sterne/Ergebnis“
Da die Menüführung nicht gezeigt wird, ist der exakte Startprozess nicht im Video. Gezeigt wird jedoch das direkte Spielen in einer Akkord-Lektion:
1.  **Akkord-Aufgabe**: Die App verlangt das gleichzeitige Anschlagen von drei Tasten (Akkorde, `00:33`).
2.  **Spielen & Erkennungsversuch**: Die Nutzerin schlägt die geforderten Akkorde (C-Dur, G-Dur, G7) auf dem Klavier an (`00:50`). Die Erkennung läuft akustisch über das iPad-Mikrofon.
3.  **Erkennungsfehler**: Bei korrekten Anschlägen reagiert die App oft gar nicht oder verzögert (`00:51`, `01:00`, `01:23`).
4.  **Fehler-Feedback**: Wenn die App die Töne nicht richtig zuordnet, gibt sie ein lautes, metallisch-kratzendes Fehlergeräusch aus (`01:29`, von der Sprecherin als „das verhasste Geräusch“ bezeichnet).
5.  **Zahl der Tipps**: Im Video sind keine eingeblendeten Tipps oder Hilfestellungen der App zu sehen. Die App wartet lediglich blockiert auf den richtigen Anschlag.

### Lieder-Bibliothek
*   Nicht im Video zu sehen.

### Notenblatt-Ansicht
*   Während des Liedes „Over the Rainbow“ (`05:33` bis `06:05`) ist die Spielansicht auf dem iPad aus der Distanz zu sehen.
*   Es handelt sich um ein horizontales Notenband (Side-Scrolling von rechts nach links).
*   Eine vertikale, blau leuchtende Linie zeigt die aktuelle Abspielposition an.
*   Die Notenköpfe werden bei richtigem Spielen grün gefärbt (unsicher, da sehr klein im Video zu sehen).

### Tägliches Training / Serien
*   Nicht im Video zu sehen.

### Profil / Einstellungen
*   Nicht im Video zu sehen.

### Familienkonten
*   Nicht im Video zu sehen.

### Konto / Anmeldung
*   Nicht im Video zu sehen.

### Stärken und Beschwerden

#### Stärken der App:
*   **Guter Einstieg**: Die App hat die Nutzerin über ca. 6 Wochen erfolgreich begleitet (`00:20`).
*   **Erste Lernerfolge**: Sie konnte die ersten zwei Kurse problemlos absolvieren (`00:26`) und hat dadurch grundlegende Fähigkeiten erworben.

#### Beschwerden & Schwächen der App:
*   **Mangelhafte Akkord-Erkennung**: Sobald drei Töne gleichzeitig angeschlagen werden müssen, versagt die akustische Erkennung über das Gerätemikrofon massiv (`00:38`, `02:01`).
*   **Lern-Blockade (Linearer Zwang)**: Da man einen Kurs erfolgreich abschließen muss, um den nächsten freizuschalten (`02:11`), führt der Erkennungsfehler der App dazu, dass die Nutzerin in der App komplett feststeckt und nicht weiterlernen kann.
*   **Frustrierendes Feedback**: Das laute, kratzende Fehlergeräusch bei vermeintlich falschen/nicht erkannten Tönen demotiviert extrem (`01:29`).

---

## Was für unsere App wichtig ist

1.  **Robuste Akkord-Erkennung entwickeln**: Mehrstimmige Tonerkennung (Polyphonie) über das Gerätemikrofon ist die größte technische Schwachstelle der Konkurrenz. Hier müssen wir eine extrem präzise Engine entwickeln oder klare Kalibrierungshilfen für den Abstand zum Instrument anbieten.
2.  **Kein linearer Sperr-Zwang bei Erkennungsproblemen**: Unsere App „Notenpult“ sollte Nutzer niemals komplett blockieren. Wenn eine Lektion technisch nicht erkannt wird (z. B. durch Nebengeräusche oder Erkennungsschwächen), muss es eine Option geben, die Aufgabe als „gespielt“ zu markieren oder zu überspringen, um den nächsten Inhalt freizuschalten.
3.  **Sanftere Feedback-Töne bei Fehlern**: Ein lautes, aggressives Fehlersignal (wie das gezeigte Kratzen in Simply Piano) erzeugt Frust. Unser Audio-Feedback sollte korrigierend und motivierend, aber niemals unangenehm oder schrill sein.
4.  **Unterstützung für das freie Blattspiel**: Die Nutzerin betont, dass ihr eigentliches Ziel das Spielen von „echten Notenblättern“ ist (`04:17`). Unsere App sollte daher nicht nur starre, scrollende Spiel-Engines anbieten, sondern Werkzeuge, die das Lesen und Spielen von statischen Notenblättern (wie auf einem echten Notenpult) gezielt fördern.
5.  **Alternative Lernwege zulassen**: Die Nutzerin weicht auf manuelle Koordinationsübungen ohne App aus (`02:24`), um die Unabhängigkeit der Hände zu trainieren. Solche rein mechanischen Trockenübungen (z. B. Rhythmus-Klopfen links, Melodie rechts) sollten als optionale Mini-Kurse in unsere App integriert werden.
