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

## Nächster Schritt
1. `LEITBILD.md` (Branchenführer DACH + US, Menü, Abläufe, Bezahlseite, Quellen mit Datum).
2. `SOLL.md`, `APP.md` (Steckbrief, eigenes Aussehen, eigener Nutzen).
3. Entwürfe `entwuerfe/` (Satz A dieser Chat, Satz B zweites Modell), Rangliste Platz 1–4, Entwurfsseite als Artifact.
4. Bau mit Platz 1 (offline geprüft).

## Offene Fragen
- keine
