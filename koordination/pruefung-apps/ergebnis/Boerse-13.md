# Boerse (Belego), Runde 13: Baubericht
Zweig `claude/boerse-leitbild`, Programmstand 55469c333 (f1ecdb207, cc0dcd144, 55469c333). Kern unverändert. Funktion und Noten entscheidet die Nachprüfung.

## Funktion
- **H1** Eingetragene Steuer widerspricht einer Summe „vor Steuern“ nicht mehr. **H2** Eine angetippte Erstattung lässt sich zurücknehmen. **H3** „Abwicklungspauschale“ gilt als Gebühr. **H4** Eine kaputte Steuerseite fragt nach der Steuer; ein selbst umgerechneter Betrag beweist die Kursrichtung nicht.
- Im Quelltext gegengelesen, je mit Test in `RundeDreizehnTests.swift`.

## Oberfläche
- Immer nur eine Rückfrage offen; gelesene, aber unbewiesene Werte stehen mit Fragezeichen da („20.11.2026?“, „Stimmt so“ / „Ändern“).
- Zweite Rechenzeile bis zur Summe des Belegs, feste Zahlenspalte, dunkler Beleg, Band neben den Blättern.
- **Roter Test war ein echter Fehler der App:** Neben dem Band fehlten auf schmalen iPhones 2 bis 4 Punkte, alle Beträge rutschten unter die Namen. Behoben durch Messen mit den Ziffern, die wirklich dastehen, und engere Abstände. Test nicht abgeschwächt, drei Erwartungen dazu.
- **Nicht gebaut:** Marker wandert auf den Endbetrag (P1-D2, Rest), schrittweises Band beim Lesen (P2-D3), größerer Hauptknopf bei größter Schrift (P2-D4), Marker in den Erträgen (P3-D2).

## Läufe
- Erster Lauf 52029986060 rot (der Test oben). Danach **52118081447 grün, 221 Tests, 0 Fehler**; Kern-Tests übersprungen.
- **Fotolauf 52118204789 grün, 153 Bilder aus einem Lauf** (Prüfzweig, Commit 0d227724e). Rund 25 davon angesehen: „10.914,00 €“ steht auf dem schmalen iPhone neben „Vanguard FTSE“; `3f-belege` und `4c-pruefen-nachfrage-gebuehr` diesmal vollständig (vorher Startbildschirm und halb geöffnet, also Aufnahmefehler, kein Absturz). Kein sichtbarer Fehler.
- Dieser Fotosatz wurde nicht auf den App-Zweig übernommen, weil Runde 14 direkt folgt.
- **Von der Nachprüfung gefunden:** J1 bis J4, siehe `Boerse-14.md`.
- Nicht geprüft: echtes iPhone, echte Kamerafotos, Bewegung (nur Standbilder).
