# GainPlate – gesicherte Fassungen (Backup, nichts wird gelöscht)

Inhaber 5.12.2026: „Sichert die anderen Elemente als Back-up.“ Beim Eins-zu-eins-Nachbau nach Cal AI wird nichts entfernt:
Eigenes wird abgeschaltet (Schalter oder eigene Fassung), der Code bleibt. Jede Fassung ist über ihren Stand im Verlauf
von `claude/project-thread-rszyxa` jederzeit zurückholbar (`git checkout <Stand> -- Apps/GainPlate`).

| Fassung | Stand | Was es ist | Wie erreichbar |
|---|---|---|---|
| 1 „bisherige Oberfläche“ | 454eb830 (rszyxa) / ba12e584 (hebc7k) | Vier Reiter (Heute, Tagebuch, Fortschritt, Plan), alle eigenen Bereiche | Weiter im Code, in der Test-Fassung über den Schalter „Neue Oberfläche (Test)“ auf Profil |
| 2 „nahe Fassung, Stand vor 1:1-Nachbau“ | 2cbfbed7 (rszyxa) | Neue Oberfläche Stufe 1 mit eigenen Ergänzungen (Tagesziele mit Ringen, Merken, Sicherung, Ziel-Fortschritt, langes Drücken) | Dieser Stand; Ergänzungen, die beim Nachbau ersetzt werden, bekommen einen eigenen Schalter statt gelöscht zu werden |
| 3 „nahe Fassung Stufe 1, vor eigenem Aussehen“ | 0499b496 (rszyxa) | Neue Oberfläche Stufe 1 nach dem 1:1-Nachbau (D1–D189) | Dieser Stand; danach bleibt sie über `SurfaceStyle.stage1` erreichbar (Test-Schalter „Eigenes Aussehen (Test)“ aus) |

Regel für den Nachbau: Wird ein eigenes Element durch das Cal-AI-Vorbild ersetzt, steht es hier mit Datei und Stand,
und es bleibt hinter einem Schalter oder in der alten Fassung erreichbar.

## Änderungen der nahen Fassung 5.12. (D103–D161, nur hinter dem Schalter „Neue Oberfläche“)

Alle folgenden Änderungen greifen nur bei `NewSurface.isOn`; die alte Oberfläche (Fassung 1) zeigt weiter das Bisherige.
Nichts wurde gelöscht.

| Bereich | Was neu ist | Aufgaben |
|---|---|---|
| Löschen | 5 Sekunden „Rückgängig“ bei Mahlzeit, Training, Wiegung, eigenem Lebensmittel und Gericht | D108, D110–D112, D142 |
| Bedienbarkeit | Wochenleiste 44 pt mit Vorlesetext; Wischkarten wachsen mit der Schrift; Makro-Kacheln bei größter Schrift untereinander; Schnellwahl-Knöpfe 44 pt mit „ausgewählt“ | D103–D105, D113, D145, D146, D158 |
| Farben | Hauptknöpfe schwarz statt Kern-Orange (Bezahlseite ausgenommen bis 12.12.); Grautexte mit besserem Kontrast; Blätter ohne orangen Akzent | D117–D119, D122–D127, D159 |
| Suche | Leerer Treffer bietet „Eigenes Lebensmittel anlegen“ mit Suchwort | D106 |
| Hilfe | Artikel Wochenleiste und Rückgängig; Karte „So hängt GainPlate zusammen“ nennt Heute, Foto, Fortschritt, Profil | D142–D144, D160 |
| Fotoliste | Private Bilder n20–n31 (Wiegungen, Lebensmittel, Erinnerungen, Health, Einstellungen, Hilfe, Detail, Portion, Gewicht, Training, dunkel) | D128–D140, D161 |

## Übernahmen von Zugang 2 (nachgetragen, GP-0013)

Jede Übernahme ist mit dem Zusammenführen nach `claude/project-thread-rszyxa` am angegebenen Datum (UTC) im Verlauf enthalten. Nichts wurde gelöscht.

| Datum | Übernahme | PR |
|---|---|---|
| 6.12.2026 00:22 | GP-0003: Kontrast-Grau an zwei Stellen angehoben (Delta-Kapsel, Tagesziele) | 20 |
| 6.12.2026 00:22 | GP-0004: größte Schrift bei Fortschritt-Diagrammen und Foto-Schnellblättern | 21 |
| 6.12.2026 00:22 | GP-0008: Grundlebensmittel-Liste für die Suche (387 Einträge, nur Namen und Synonyme) | 23 |
| 6.12.2026 00:33 | D72 (A-2026-12-05-19): Wochen-Umschalter und Energie-Karte im Fotolauf | 11 |
| 6.12.2026 02:00 | D179/D180: Hilfe-Wege auf der neuen Oberfläche | 38 |
| 6.12.2026 02:00 | D183: Suche-Prüfsatz als Test | 39 |
| 6.12.2026 03:35 | DA-0001: Tests für Logik ohne Oberfläche | 46 |
| 6.12.2026 03:58 | DA-Z2-0003: weitere Tests für Logik ohne Oberfläche (53 Tests, kein App-Code geändert) | 57 |
| 6.12.2026 04:19 | GP-0009: Prüferliste an die neue Oberfläche angeglichen | 63 |
| 6.12.2026 04:41 | GP-0010: Schnellwahl-Knöpfe mindestens 44 pt | 59 |
| 6.12.2026 04:41 | GP-0012: Tests für Profil-Zeilen und Hilfe oben | 61 |
| 6.12.2026 04:41 | GP-0014: UI-Rundgang vorbereitet (nur Doku) | 74 |
| 6.12.2026 04:41 | GP-0019: Stufe 2, Funktions-Gleichstand (Liste) | 69 |
| 6.12.2026 05:02 | GP-0011: Hilfe-Artikel der neuen Oberfläche gekürzt | 62 |
| 6.12.2026 05:02 | GP-0015: Wasser-Karte nur mit Wasser-Schalter, Knöpfe in Glasgröße | 64 |
| 6.12.2026 05:02 | GP-0016: Stufe 2, Werte in stage2 | 65 |
| 6.12.2026 05:14 | GP-0021: Stufe 2, Tage mit Einträgen statt Serie | 66 |
| 6.12.2026 05:23 | GP-0020: Stufe 2, Wochenleiste und gerundete Zahlen | 81 |
| 6.12.2026 05:23 | GP-0024: Stufe 2, eine Rückgängig-Leiste für alles | 82 |
| 6.12.2026 05:44 | GP-0022: Stufe 2, Spanne und Herkunft im Foto-Ergebnis | 75 |
| 6.12.2026 05:44 | GP-0017: Vorher-Nachher-Bilder im Fotolauf (privat) | 84 |
| 6.12.2026 05:44 | GP-0002: Suche zeigt Grundlebensmittel vor Wortanfang-Treffern | 85 |
| 6.12.2026 05:44 | DA-0015 (neu): englische Texte der neuen Oberfläche geprüft (ersetzt PR 77) | 87 |
| 6.12.2026 06:37 | GP-0007 und X-Befund GP-0027: Export-Vorschau nennt die ganze Tabelle, Leer-Text korrigiert | 26 |
| 6.12.2026 06:37 | GP-0023: Stufe 2, Herkunfts-Etikett je Suchtreffer | 76 |
| 6.12.2026 06:37 | GP-0026 und X-Befund GP-0028: Profil in Gruppen, ehrliche Datenkarte mit eigenem Textschlüssel | 80 |
| 6.12.2026 06:37 | GP-0025: Stufe 2, Wortwahl Tätigkeit und Merken | 86 |
| 6.12.2026 06:37 | DA-Z2-0008: Randfall-Tests für die Stufe-2-Logik | 91 |
| 6.12.2026 07:30 | GP-0029 (Wochen-Abgleich): Texte zu frei oder Premium an den Code angeglichen | 92 |
| 6.12.2026 07:51 | GP-0030: baureife Kurzpläne für die Stufe-2-Spätervorschläge (nur Doku) | 101 |
| 6.12.2026 07:51 | GP-0031: Stufe 2, Foto-Ergebnis mit Kontrast und Platz | 94 |
| 6.12.2026 07:51 | GP-0032: Stufe 2, Fett-Ring auf Heute kräftiger | 93 |
| 6.12.2026 07:51 | GP-0034: Stufe 2, Heute-Einträge nach Tageszeit gruppiert | 99 |
| 6.12.2026 07:51 | GP-0042: Stufe 2, fehlende Fragebogen-Seiten als Vorschlag ohne Kern-Bau | 104 |
| 6.12.2026 08:22 | GP-0035: Stufe 2, Training-Blatt mit Ergebnis in einer Zeile und großen Knöpfen | 100 |
| 6.12.2026 08:22 | GP-0037: Stufe 2, Gewichtskurve geglättet mit Schwankungsband | 103 |
| 6.12.2026 08:22 | GP-0041: „Funktion vorschlagen“ im Profil unter Hilfe | 105 |
| 6.12.2026 08:22 | GP-0040: Stufe 2, Wochenrückblick-Karte auf Fortschritt | 107 |
| 6.12.2026 08:22 | GP-0036: Stufe 2, Strichcode-Ergebnis je 100 g | 108 |
| 6.12.2026 08:22 | GP-0039: Stufe 2, Wisch-Karten als eine Karte mit „Mehr Nährwerte“ (nur Vorschlag, ab Werk aus) | 109 |
| 6.12.2026 08:22 | GP-0033: Fotolauf mit Hilfe-Suche „Foto“ vorbereitet (privat) | 110 |
| 6.12.2026 08:43 | GP-0038: Stufe 2, Plan als kurzer Satz oben | 106 |
| 6.12.2026 08:43 | DA-0025: englische Texte der Stufe-2-Pakete geprüft | 111 |
| 6.12.2026 08:43 | GP-0044: Grundlebensmittel in der neuen Suche | 114 |
| 6.12.2026 08:43 | GP-0050: Stufe 2, Tagesübersicht mit erreicht / noch offen | 116 |
| 6.12.2026 09:06 | GP-0048: Hilfe, häufige Fragen aufklappbar | 117 |
| 6.12.2026 09:06 | GP-0046: Eintrag-Detail im Stil der neuen Oberfläche | 118 |
| 6.12.2026 09:06 | DA-0028: „ca.“ höchstens einmal je Bildschirm in Stufe 2 | 121 |
| 6.12.2026 09:06 | GP-0047: eigene Mahlzeit und eigenes Lebensmittel als neue Formulare | 122 |
