# Entwurfs-Vorgaben Pendelplan (Getrennte Eltern) – für alle Bildschirm-Entwürfe

Name vorläufig **„Tando“** (Claude-Platz 1, Abstimmung mit Astra läuft; Plus-Abo heißt „Tando Plus“). Markenidee: **„Zwei Zuhause, ein ruhiger Takt.“** Die App ist der Fahrplan der Kinder zwischen zwei
Zuhause – sachlich, neutral, ohne Partei. Bildwelt: Fahrplan/Zeitband, Kerbe = Übergabe, Schlüssel, Rucksack, Waage. Zwei Zuhause = zwei Farben
(`--ac` = Zuhause A „bei mir“, `--ac2` = Zuhause B „beim anderen Elternteil“). Nie Herzen, Häuschen, Familien-Figuren, Regenbogen, Pastell.

## Technischer Vertrag jedes Entwurfs (Pflicht)
- Eine Datei `entwuerfe/html/<bildschirm>-<n>.html`, Inhalt = genau EIN `<div class="s">…</div>` mit eigenem `<style>` darin; Breite 390 px, Höhe 844 px, overflow hidden.
- Farben, Schriften, Ecken NUR über CSS-Variablen: `--bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --font-num --onac --lw`
  (kein fester Farbwert außer `transparent`; Mischungen per `color-mix(in srgb, var(--ac) 20%, var(--bg))` erlaubt). Keine Bilder, kein Skript,
  Symbole als kleine inline-SVG mit `stroke="currentColor"`. Höchstens ca. 8 KB. Klassennamen mit Präfix `b<bildschirm><n>-` (z. B. `.b1v3-kopf`), damit sich Entwürfe nicht stören.
- Lesetext ≥ 16 px, Nebentext ≥ 13 px, Tippflächen ≥ 44 px. Statusleiste oben (9:41) andeuten, Menüleiste unten (wo passend): **Heute · Plan · Ausgaben · Kinder · Ich**.
- Echte Beispielinhalte (deutsch): Kinder **Leo (8)** und **Mia (5)**; Elternteile **„ich“** und **„Jana“** (der andere Elternteil); Modell **Wechselmodell 2-2-5-5**;
  Übergabe **Mi 16. Dez · 16:30 · Kita Sonnenblume**; Bundesland **Bayern**; Ausgaben: **Winterjacke Leo 59,90 €** (50/50), **Kita-Beitrag Dezember 182,00 €** (Jana zahlt),
  **Brille Mia 120,00 €** (60/40, abgelehnt: Beleg fehlt), **Schwimmkurs Leo 26,40 €** (50/50), Saldo **„Jana schuldet dir 43,15 €“**; Anteil Dezember: **bei mir 15 Tage (48 %) · bei Jana 16 Tage (52 %)**.

## Kein KI-Look (bindend)
Höchstens 1 dieser Muster je Entwurf: gleich runde Karten mit weichem Schatten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im farbigen Kreis vor jeder Zeile;
„Guten Morgen, …“-Kopf; Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole; nur Systemschrift; überall Titel + grauer Untertitel;
gleiche Abstände überall; zentrierte Leer-Zustände; jede Seite nach derselben Schablone. Pflicht: bewusste Ungleichheit (heute groß, Rest klein), mind. 3 klar
verschiedene Schriftstufen, eigene Strichsymbole, zur Sache erfundene Anzeigen (Pendel-Leiste, Anteils-Waage, Kerbe, Stempel), Details mit Absicht. Tonfall ruhig, nie wertend.

## Eigenständig gegenüber dem Marktführer (OurFamilyWizard)
Varianten 2–5 unterscheiden sich vom Marktführer in mind. 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe, Gruppierung/Menge,
Aufteilung der Bildschirme). OFW-Muster, die wir NICHT übernehmen: Dashboard-Raster aus Kacheln mit Symbolen, Monatskalender als Start, Nachrichten-Postfach,
Ton-Messer, Plus-Knopf rund unten rechts. Variante 1 = **„So macht es der Marktführer (OurFamilyWizard)“**: Aufbau/Anordnung/Inhalte von OFW möglichst genau
nachgezeichnet (nur zum Vergleich, wird nie gebaut), aber auch über die CSS-Variablen gefärbt, keine OFW-Logos. Quellen für den OFW-Aufbau: `git show
origin/claude/project-thread-cznay1:docs/leitbild/videos/Pendelplan/video-0*.md` und `Apps/Pendelplan/LEITBILD.md`.

## Bildschirme (je 5 Varianten: v1 Marktführer, v2–v5 eigen)
1. **heute** – Start: bei wem sind Leo und Mia heute, nächste Übergabe (Tag, Uhrzeit, Ort, was mitgeben: Rucksack, Turnbeutel), Pendel-Leiste 14 Tage
   (Band in zwei Farben, Übergabe als Kerbe mit Uhrzeit), offene Punkte (1 Ausgabe offen, 1 Tauschwunsch Sa 19.12.), Knopf „Foto: Brief oder Beleg“.
2. **assistent** – Plan-Assistent Schritt 3 von 5: Modell wählen (7/7, 2-2-3, 2-2-5-5, jedes 2. Wochenende, Nestmodell, eigenes) mit Mini-Vorschau je Modell,
   darunter Ergebnis-Vorschau „bei dir 50 % · bei Jana 50 %“ und Weiter.
3. **ausgaben** – Ausgaben + Saldo: Saldo groß („Jana schuldet dir 43,15 €“), Anteils-Waage, Liste mit Status offen/bezahlt/abgelehnt, Aufteilung je Posten, Knopf Beleg fotografieren.
4. **foto** – Ergebnis nach Foto eines Elternbriefs: „3 Termine erkannt“ (Elternabend Do 7. Jan 19:00; Schulfrei Fr 22. Jan; Ausflug Tierpark Di 2. Feb, 8 € mitgeben),
   je Termin abhaken/ändern, Sicherheit sichtbar („Uhrzeit unsicher – bitte prüfen“), Zuordnung „wer bringt hin“, Übernehmen.
5. **kinder** – Kinder-Infos Mia: Ärztin, Allergie (Erdnuss), Medikament, Kita, Größen (Schuhe 28, Kleidung 110), Notfallkontakte, „zuletzt geändert“.
6. **bericht** – Bericht/Export: Zeitraum (1.–31. Dez), Bereiche wählen (Plan, Übergaben, Ausgaben, Absprachen), Vorschau der ersten Berichtsseite mit Prüfsumme,
   Hinweis „nur du entscheidest, wer ihn bekommt“, Knöpfe PDF teilen / Kalenderdatei (.ics).
7. **ich** – Profil: Sprache (Wie das iPhone, Deutsch, English, Français, Español, Italiano, Português, Nederlands, Polski), App-Sperre mit Face ID, Datensicherung als
   Datei, Bundesland, Tando Plus, Daten löschen, Hinweis „Alles bleibt auf diesem iPhone“.
8. **bezahl** – Ehrliche Bezahlseite: was gratis bleibt (Plan, Heute, Kinder), was Plus bringt (Ausgaben + Saldo, Foto-KI, Ferien je Bundesland, PDF-Berichte),
   3,99 €/Monat oder 29,99 €/Jahr, 7 Tage gratis, „Jana braucht kein Abo“, Wiederherstellen, Bedingungen.

## Grundstile (CSS-Variablen; Empfehlung = S1)
Siehe `stile.json` (gleicher Ordner). Entwürfe müssen in allen 5 Stilen funktionieren (hell und dunkel).
