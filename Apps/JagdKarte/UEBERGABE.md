# Übergabe Jagd-Karte (Bau-Chat „1 App-Programmierung › Jagd-Karte (Konto 2)“) · Stand 14.12.2026

Auftrag (Steuerung Konto 2, 14.12.2026, gilt als Anweisung des Inhabers): App „Jagd-Karte (neu, Apple-Karten, ohne Flurstücke)“
nach `docs/LEITBILD_VERFAHREN.md` (Tabelle Nr. 6) führen: Branchenführer bestimmen und erforschen, `LEITBILD.md`, Soll mit
Kernfunktionen und Menüführung des Branchenführers, eigenes Aussehen, Entwurfsseite (Platz 1–4 je Bildschirm), dann mit Platz 1
als vorläufiger Wahl bauen (wie Fangbuch). Rahmen: Karte mit Apple-Karten (MapKit), Reviergrenzen, Hochsitze, Abschüsse/Strecke,
Wild-Sichtungen; keine Flurstücke/Katasterdaten. Daten bleiben auf dem Gerät.

Arbeitszweig `claude/jagdkarte-leitbild` (von `claude/project-thread-hebc7k`). Commits nur `[skip ci]`; kein Prüflauf ohne Ja.
Regeln nur lesen: `git show origin/claude/project-thread-cznay1:<Pfad>`.

## Stand
- 14.12.: Zweig angelegt, Regeln gelesen, Recherche Branchenführer läuft (Kandidaten: onX Hunt US, Jagdgefährte und Waidly DACH;
  Branchenreport 4.12.: DE-Apps „Jagdgefährte: Offline Karten“, ERFAHRUNG: „Waidly deckt fast alles gratis ab“).
- Meldung „übernommen“ in `koordination/meldungen/an-steuerung.md` (cznay1) eingetragen.
- Projektseite (Artifact PY2xeB2Wor974HWYvf41ii) ist aus Konto 2 nicht erreichbar („no such artifact or no access“):
  Stände deshalb nur über die Meldungsdatei; die Steuerung von Konto 1 überträgt sie.
- Vorschlag Aufbau-Variante (Abstand 8 von 15 zu jeder vergebenen Zeile, gerechnet aus `docs/VARIANTEN.md` auf cznay1):
  dock · segments · tiles · mittig · planThenMain · timeline · calm · none · cards · outlined · block, gradient · grouped · default, bold.

- 14.12.: `LEITBILD.md` (Leitbild Jagdgefährte, Abgleich onX Hunt, Gegner Waidly) und `SOLL.md` (Menü Karte · Strecke · [+] · Ansitz · Ich,
  Preis 22,99 €/Jahr, 2,99 €/Monat nach Preis-Regel). Video-Auftrag (6 Links) in `docs/leitbild/videos/auftraege.md` (cznay1).
- 14.12.: Entwürfe fertig (`entwuerfe/`, Satz A dieser Chat, Satz B zweites Modell Sonnet), Rangliste in `entwuerfe/README.md`.
  **Entwurfsseite: https://claude.ai/artifact/EC5T4SgGJZWNZYGr4n7igT** (privat in Konto 2; der Inhaber muss sie ggf. über „Teilen“ freigeben).
  Platz 1: Karte-B1, Abschuss-B1, Leiste-A1, Strecke-B1, Ansitz-B1, Ich-B1, Gesamtbild-A1 (Farben Rost/Dämmerblau). Wahl des Inhabers steht aus.

- 14.12.: **Erste Fassung gebaut** nach Platz 1 (offline geprüft: check_strings OK, kernimport 0 auffällig; quellwaechter
  2 Treffer wie bei Fangbuch, das Werkzeug erwartet Wiederwert-Regeln). Noch **nie kompiliert** (kein Mac, kein CI-Lauf ohne Ja).
  - `Sources/`: Game (Wildarten, Altersklassen, weidmännische Namen, Einrichtungen, Wind, Jagdjahr, Geo), Astro (Sonne NOAA,
    bürgerliche Dämmerung = Büchsenlicht-Richtwert, Nachtzeit § 19 BJagdG, Mond), Models (SwiftData: Revier, Facility, Harvest,
    Sighting; Tally/CSV), Recipe (Theme `.premium`, Variante, Abos, Bezahlseite, Fragebogen), WindStore (Wind von Hand, bis
    Mitternacht), LocationProvider.
  - `Views/`: RootView (Menü Karte · Strecke · [+] · Ansitz · Ich, Gratis-Grenzen 1 Revier/8 Einrichtungen), MapScreen (Karte-B1:
    Sitz-Karte mit Wind, Ringen, „Abschuss hier“; langer Druck = Eintrag; Revier zeichnen), Forms (Abschuss-B1, Sichtung,
    Einrichtung mit guten Windrichtungen), LogView (Strecke-B1), SitView (Ansitz-B1, Sonnenbogen, Strecke je Sitz = Premium),
    ProfileScreen (Ich-B1, eigene Seite statt CoreSettingsView wegen KI-Texten), PlanView, Support (Bildschirmfotos, Beispiel-Revier).
  - Texte aus `strings_gen.py` (eine Quelle, DE+EN; nach Änderung `python3 strings_gen.py` im App-Ordner).
  - Symbol (`icon_motif.py`), Tests (Sonne, Mond, Wind, Jagdjahr, Fläche, Streckenliste), `screenshots.txt`, `APP.md`,
    `docs/jagdkarte/privacy.html`, `support.html`.

## Nächster Schritt
1. Gegenlesen auf Übersetzungsfehler erledigt (14.12., zweites Modell): kein sicherer Fehler; `frame()` vorsorglich in `frameCamera()` umbenannt.
2. Ein Prüflauf (CI) für die erste Testversion – nur mit Ja (Regel 10.12.); vorher `scripts/aktive_apps.txt` NICHT ändern
   (Datei unter scripts/); CI baut geänderte Apps über `changed_apps.sh`. Danach Bildschirmfotos prüfen.
3. Wahl des Inhabers je Bildschirm einarbeiten, sobald sie kommt (Entwurfsseite oben).
4. Danach: Wind-Vorhersage (WeatherKit, braucht Fähigkeit an der App-ID → Inhaber/Steuerung), geprüfte Jagdzeiten-Tabellen je Land,
   Einrichtung auf der Karte verschieben, Abschuss bearbeiten, Sicherung wieder einlesen.
5. Nach Video-Auswertung `LEITBILD.md` nachtragen (Menünamen Jagdgefährte).

## Offene Fragen
- Keine an den Inhaber offen außer der Wahl je Bildschirm. Preis-Vorschlag 22,99 €/Jahr, 2,99 €/Monat steht als „schon erledigt“
  (Einspruch möglich). Name „Jagd-Karte“ ist Arbeitsname (Marke prüfen, Inhaber).
