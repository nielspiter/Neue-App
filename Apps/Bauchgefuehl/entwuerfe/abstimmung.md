# Design-Abstimmung Claude ⇄ Astra · Schwangerschaft (Bauchgefühl)

Ablauf nach SOLL.md Nachtrag 17:45 / 18:15. Ergebnis gilt nach 18:15 A als vom Inhaber freigegeben; alle anderen Entwürfe bleiben erhalten
(`auswahl.html`, `varianten.json`, `stile.json`, `stile-neu.json`).

## Runde 0 · Claude (App-Chat + Unter-Agent ohne Vorwissen), 14.12.2026 ca. 20:00 Wien
- Platz 1 je Bildschirm: neuer Entwurf Y im Grundstil „Mutterpass“ (alle 6 Bildschirme). Punkte und Abstand: `bewertung.md`.
- Unter-Agent blind: Y „Agentur“, Z (alter Platz 1) „KI-Standard“; kein Bildschirm von Y wirkt wie Kopie des Marktführers.

## Runde 1 · Astra blind
Auftrag `docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-auftrag.md` (cznay1), Lauf `design-schwangerschaft-1`. Ergebnis: ausstehend.
Bis dahin wird mit Y gebaut (Nachtrag 17:45: Bauen läuft parallel mit dem besten Stand).
Zuordnung in den Astra-Bildern (nur hier, Astra kennt sie nicht): Bildschirm 1, 3, 5 → Y = „Mitte“, Z = „Rechts“; Bildschirm 2, 4, 6 → Y = „Rechts“, Z = „Mitte“.

## Astra entwirft selbst (SOLL.md Nachtrag 18:35)
Auftrag `docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md` (cznay1), Lauf `frage-design-schwangerschaft-entwurf-1`: 12 Varianten + 1 Grundstil,
ohne Kenntnis unserer Entwürfe. Danach: Astras HTML nach `entwuerfe/astra/` rendern, dann gemeinsame blinde Wahl über alle Entwürfe (bis 3 Runden).

## Runde 1 · Astra blind (Ergebnis 14.12. 19:23 UTC, 0,28 $) → EINIGUNG
Astra wählt auf allen 6 Bildschirmen unseren Entwurf Y (Mutterpass): Heute 4,05 · Wehen 4,20 · Woche 4,30 · Werkzeuge 4,20 · Ich 3,70 · Ergebnis 3,55.
Blindurteil „Agentur“, Sperrregeln 1–4 bestanden, Grundstil Platz 1 Mutterpass (Drehscheibe am generischsten, Fotoalbum passt am wenigsten).
Übernommene Einwände (hoch): Prüfknopf im Wehen-Timer ausgeblendet; Unsicherheit direkt beim Urteil; Tageszahl aus einer Rechnung (die App rechnet bereits so,
nur das Entwurfsbild hatte 109 statt 115); Stempel sparsam; keine Behauptung „Der Rest passt“. Volltext: `docs/qualitaet/gegenlesen/frage-design-schwangerschaft-1.md` (cznay1).

## Astra-Entwürfe (Lauf frage-design-schwangerschaft-entwurf-1)
Grundstil „Nachtmaß“ (dunkles Marineblau, Signalgelb, DM Sans / Source Serif 4) und 12 Varianten: `astra/` (HTML, Bilder, `astra-alle.jpg`).

## Runde 2 · gemeinsame Wahl über alle Entwürfe (Vergleichsbilder `vergleich/`, Schlüssel `vergleich/schluessel.json`)
- Claude-Unter-Agent blind: höchste Punkte für Astras dunkle Familie (25,05 gegen 22,95), aber Blindurteil „eher nah am KI-Standard (60:40)“; helle Familie
  „eher Agentur“. Nach 18:15 B (Kriterium E, KI-Look → nicht Platz 1) bleibt Mutterpass Platz 1.
- Übernommen aus Astras Entwürfen: „Wehen messen“ als Hauptknopf auf Werkzeuge, Plus-Marke nicht rot, Rückfrage statt Behauptung bei der Essens-Prüfung (Baustein
  vorhanden), Nachtfassung über die dunklen Pass-Farben.
- Astra Runde 2 eingereicht (`frage-design-schwangerschaft-2`); Ergebnis ausstehend.

## Runde 2 · Astra (14.12., frage-design-schwangerschaft-2) → EINIGUNG
Blindurteil Astra: helle Familie 85 % Agentur, dunkle „Nachtmaß“ 65 % KI-Standard (stimmt dem Claude-Unter-Agenten zu). Endurteil: heller Grundstil
gewinnt als Designsystem, Nachtmaß als Quelle für funktionale Verbesserungen; keine weitere Grundstilrunde.
Verbindlich (hoch): Essen = Prüf- und Rückfragelogik aus 6/K1 (Ja/Nein/Unklar, Unbekanntes offen lassen; in der App vorhanden, „weiß ich nicht“ bleibt Gelb);
Wehen = Warnzeichen und Anruf oben, kein Zielwert, Timer + Knopf unten (gebaut, Prüfknopf ausgeblendet); Datenschutzsatz einheitlich (tools.footer angepasst);
kleine Schrift vermeiden; Plus nicht rot (gebaut); „Käufe wiederherstellen“ im Profil (Kern-Einstellungen).
Platz 1 je Bildschirm (Gestaltung): Heute 1/K1, Wehen 2/K2, Woche 3/K3, Werkzeuge 4/K1, Ich 5/K3, Essen 6/K2 – alle im Mutterpass-Stil (siehe Schlüssel).

## Projektstandard Design 23:25 (Vorrang vor allen älteren Stilregeln) → Neubau „Trinota leicht“ (15.12. ca. 04:00 Wien)
Mutterpass verletzt den Standard (Stempel, Papier, Großbuchstaben-Etiketten, dunkle Bänder) → neu: Weiß/#F6F7F9, feine Karten (Radius 20, Schatten 0 4 16 .05),
SF Pro (große Zahlen SF Pro Rounded leicht), Akzent **Malve #B43E7C** (Tönung #F8EBF2; Koralle = Calendula, Tintenblau = Restitu belegt), Pillen-Knöpfe.
Funktionen und Abläufe unverändert; alle Bildschirme folgen über die zentralen Werte (`Sources/Style.swift`). Entwurf `trinota-v2.html`, Bilder `bilder-v2/`.
Blindtest Claude-Unter-Agent Runde 1: (a) knapp nein, (b) knapp KI, (c) nein; 77/100. Umgesetzt: Nummern → feine Symbole, 40 Säulen → ruhige Drittel-Linie,
Lineal entfernt, Plus grau mit Schloss, Wehen-Werte bei großer Schrift untereinander, ein Hauptknopf + Textknopf beim Ergebnis. Astra-Blindtest: `frage-design-trinota-v2-1`.
Logo-Farben angepasst: Malve-Grund, weißes Heft, Stempelscheibe Tinte (#111827) mit weißem T (`marke/logo-trinota.svg`; alte Fassung `logo-trinota-mutterpass.svg`).
Blindtest Claude mit ECHTEN App-Fotos (docs/screenshots, Lauf 49454522064): (a) ja mit Einschränkung, (b) eher KI, (c) nein, 74/100. Umgesetzt: gewählte Woche als
Malve-Pille (kein dunkler Block), „Darf ich das essen?“ als Karte auf Heute, Schnellwege auf zwei gekürzt, Wehen-Knopf auf Werkzeuge als helle Karte,
Bezahlseiten-Symbol Teller statt Herz. Astra-Blindtest wartet auf OpenAI-Guthaben.
