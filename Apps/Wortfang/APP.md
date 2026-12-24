# Wortfang – Steckbrief
Sprachen lernen aus dem eigenen Alltag: Foto → Wörter mit Satz und Aussprache → tägliche Runde nach Plan. Projekt-id: sprachen. Zweig: claude/sprachen-leitbild.
Leitbild: Duolingo. Soll: SOLL.md. Stand und Übergabe: UEBERGABE.md.

Bundle-ID: `com.nielspiter.wortfang` · Proxy-ID: `wortfang` · Abos: `wortfang.premium.yearly` (Vorschlag 49,99 €/Jahr), `wortfang.premium.monthly`
(Vorschlag 8,99 €/Monat), 7 Tage Gratis-Test, kein Wochenabo · Gratis: Startpaket, Tagesrunde, 3 Fotos.
Aufbau-Variante: Menü floating (eigene Fünfer-Leiste) · Fortschritt counter · Antworten tiles · Titel links · Bezahlseite calm · Analyse rings.

## Abstand zu Schwester-Apps (Apple 4.3, Stand 24.12.2026)
- **Zeilenweise** liest alte Handschrift (Kurrent, Sütterlin) und übersetzt sie: Familienforschung, ein Dokument, eine Mappe. Kein Lernen, kein Plan.
  Pictolex liest zwar auch Schilder und Speisekarten, aber nur gedruckten Text von heute und immer mit dem Ziel, daraus Lernwörter zu machen.
- **MedizinWissen** macht aus Skriptfotos Prüfungskarten bis zu einem Prüfungstermin. Gemeinsam ist nur das Prinzip der wachsenden Abstände.
  Pictolex hat keine Karten und keinen Prüfungstermin: Wörter hängen als Schild am Gegenstand im eigenen Foto, geübt wird mit Hören, Nachsprechen,
  Sätze legen und Paaren; dazu 12 gezeichnete Startszenen, Artikel-Prüfung, Reise-Modus und acht Lernsprachen.
- Was Pictolex deshalb nicht bekommt: Karteikarten zum Umdrehen, Prüfungsdatum, Dokumentenmappe, Abschrift ganzer Seiten.

## Regeln des Plans
Stufe 0 = noch unten, Stufe 1 bis 5 = wartet gerade 1, 3, 7, 14 oder 30 Tage. Aufsteigen nur zum Termin; früher geübt lässt den Plan stehen; ein Fehler
kostet eine Stufe und holt das Wort morgen. Termine und Runden sind Kalendertage (`dueDay`, `rundenTage`), keine Zeitpunkte: gleich in jeder Zeitzone.
Eine Runde zählt für den Tag, an dem sie begann. Zeit am Tag = Zahl der Runden (je 5 Minuten).

## Wünsche an den Kern
- Gratis-Auswertungen je Tag (z. B. `freeScansPerDay: 3`) statt nur einer Gesamtzahl (SOLL V2).
- `TabShell` mit fünf Plätzen und Kamera als mittlerem Platz (jetzt eigene Leiste in `RootView`).
