# Theme-Werte zum Nachbau: Grundstil „Bonschiene“ (Empfehlung, Entwürfe v2)

Stand 14.12.2026, **Runde 2 nach Astra** (Menüleiste, Kochmodus, Einkauf, Kleinpunkte) und **nachgebessert nach Bewerter 2** (Schrift Golos Text statt Atkinson Hyperlegible, Lesbarkeit, Speichern/Prüfen/Einkauf neu) · Quelle: `entwuerfe.json` (stile[0].vars), Bilder `bilder/*-2.jpg` (Platz 1 je Bildschirm). Maße in pt (1 CSS-px = 1 pt bei 390 pt Breite).
Alles zentral im Theme halten (Nachtrag 17:00 Nr. 1), damit ein Wechsel auf einen anderen Grundstil ohne Umbau der Abläufe geht.

## 1. Farben

| Rolle | Hell | Dunkel | Verwendung |
|---|---|---|---|
| `bg` Edelstahl | #E4E7EA | #121416 | Bildschirmgrund |
| `card` Bon | #FFFFFF | #1E2124 | Bons (Karten), Zackenkante in derselben Farbe |
| `fg` Tinte | #111315 | #F1F3F4 | Text, 2-pt-Rahmen, aktive Segmente (Fläche) |
| `mute` | #454C53 | #A4ACB3 | Etiketten, Nebentext (6,8:1 auf bg hell, 8,5:1 auf Weiß) |
| `ac` Bonrot | #D2241A | #FF4B3E | Haupthandlung, Stempel „heute“/„prüfen“, Plus-Block; als Textfarbe (`acText`) nur auf Weiß/Grau (5,3:1) |
| `onAc` | #FFFFFF | #111315 | Schrift auf Bonrot |
| `ac2` | #111315 | #F1F3F4 | dunkle Kopfleisten („Alle Rezepte“, Einkaufsliste der Woche) |
| `onAc2` | #FFFFFF | #111315 | Schrift darauf |
| `sep` | #111315 (gestrichelt) | #5A6168 (gestrichelt) | Trennlinien in Bons |
| `rail` Schiene | #8E979E | #4A5258 | 6-pt-Schiene über den Tages-Bons |
| `bar` Menüleiste | #111315 | #000000 | Grund der Menüleiste |
| `barFg` / `barOn` | #D3D8DC / #FFFFFF | #C3C9CE / #FFFFFF | Reiter inaktiv (12:1 auf der Leiste) / aktiv |
| `hi` / `onHi` | #FFE1DC / #8E140D | #3A1512 / #FF8A80 | „Nicht sicher gelesen“-Feld |
| `ok` / `warn` | #1E7A3C / #9A4B00 | #4CC27A / #FFB454 | selten (gespeichert / Hinweis) |
| `dim` | #111315 @ 62 % | #000000 @ 70 % | Abdunkeln hinter dem Plus-Blatt |
| Speisefelder | #E0603E, #E9C547, #7FA650 mit Punktraster (Punkt 1,3 pt, Raster 6 pt, Schwarz 20 %) | gleich | kleine Bildfelder, bis echte Rezeptbilder da sind |

Kontraste (hell): fg/bg 15,6:1 · mute/bg 6,3:1 · weiß auf Bonrot 5,3:1 · onHi/hi 8,5:1. Keine Verläufe, keine Schatten, kein Glas.

## 2. Schriften (Lizenz SIL Open Font License 1.1 – Lizenztexte `OFL.txt` mit ins App-Bundle bzw. in die Danksagungen)

Beide Schriften stehen nicht im Stilregister und in keiner Entwurfs-Frage einer anderen App (grep 14.12.).

| Rolle | Familie | Gewicht | Datei (statische TTF) | PostScript-Name | Bezug |
|---|---|---|---|---|---|
| Titel (normale Schreibweise) | **Golos Text** | ExtraBold 800 | `GolosText-ExtraBold.ttf` | `GolosText-ExtraBold` | Quell-Repo `googlefonts/golos-text`, Ordner `fonts/ttf/` (Google Fonts selbst liefert nur die variable `GolosText[wght].ttf`; Lizenz `ofl/golostext/OFL.txt`) |
| Lesetext fett, Knöpfe, Zeilentitel | Golos Text | Bold 700 | `GolosText-Bold.ttf` | `GolosText-Bold` | wie oben (600-Stellen im Entwurf → Bold) |
| Lesetext | Golos Text | Regular 400 | `GolosText-Regular.ttf` | `GolosText-Regular` | wie oben |
| kurze Etiketten, Mengen, Tageskürzel | **JetBrains Mono** | ExtraBold 800 | `JetBrainsMono-ExtraBold.ttf` | `JetBrainsMono-ExtraBold` | Release-Paket `JetBrainsMono-2.304.zip`, Ordner `fonts/ttf/` (Lizenz `ofl/jetbrainsmono/OFL.txt`) |

Einbinden: Dateien nach `Apps/Rezeptheft/Resources/Fonts/`, in `project.yml` als Ressourcen, `UIAppFonts` in der Info.plist. In SwiftUI immer
`Font.custom(name, size:, relativeTo:)`, damit große Schrift (Dynamic Type) mitwächst. Beide Schriften haben Umlaute, ß, „“ und die Zeichen für FR/ES/IT/PT/NL/PL.

### Schriftstufen und Lesbarkeits-Regeln

| Stufe | Schrift | Größe / Zeilenhöhe | Extras | relativeTo |
|---|---|---|---|---|
| Titel (Bildschirm, Gericht) | Golos Text ExtraBold | 26–28 / 1,08 | **normale Schreibweise**, Laufweite −0,02 em | `.title` |
| Kochmodus-Schritt | Golos Text ExtraBold | 31 / 1,25 | – | `.largeTitle` |
| Zeilentitel (Rezept, Zutat) | Golos Text Bold | 17–19 / 1,3 | – | `.headline` |
| Lesetext | Golos Text Regular | 17 / 1,35 | – | `.body` |
| Mengen in Bon-Spalte | JetBrains Mono ExtraBold | 17 (Kochmodus 21) | rechtsbündig, Spalte 56–76 pt | `.body` |
| Etikett / Stempel | JetBrains Mono ExtraBold | 14–15 | GROSSBUCHSTABEN **nur für kurze Etiketten** (≤ 3 Wörter: „HEUTE · ABEND“, „ZUTATEN“, „DANACH“), Laufweite +0,04 em | `.subheadline` |
| Zweittext | Golos Text Regular | **mindestens 15** | Farbe `mute` (≥ 4,5:1) | `.subheadline` |
| Knopf | Golos Text Bold | 18 (Kochmodus 22; Dreier-Knöpfe 15) | – | `.headline` |
| Menüleiste | Golos Text Bold/SemiBold→Bold | 13, Symbole 26 | `barFg` hell | `.caption` |

Regeln: Farbe ist nie das einzige Zeichen (heute = Wort „heute“ + Fläche; frei = Wort „frei“ + gestrichelt; prüfen = Wort + Rot; erledigt = Haken +
durchgestrichen). Grauer Untertitel nur, wo er Information trägt (Herkunft in der Einkaufsliste, Mahlzeit im Plan).

## 3. Formen, Linien, Abstände

- **Eckenradius:** 0 überall (Bons, Knöpfe, Etiketten, Haken, Speisefelder, Plus-Block). Einzige Rundung: keine.
- **Rahmen:** Knöpfe zweiter Ordnung, Symbol-Quadrate, Segment-Umschalter, Haken: 2 pt `fg`. Bons selbst ohne Rahmen (weiß auf Grau).
- **Trennlinien:** 1 pt gestrichelt `sep` (Strich 4, Lücke 3), in Bons zwischen Zeilen.
- **Stempel-Etikett:** 1,5 pt Rahmen in `ac` (bzw. `fg`), Innenabstand 5/7 pt, Schrift Etikett-Stufe.
- **Zackenkante (abgerissener Bon):** unter einem Bon ein 8 pt hoher Streifen aus nach unten zeigenden Dreiecken, je 14 pt breit, Farbe `card`
  (SwiftUI: eigener `Shape` mit Zickzack-Pfad). Nur an Bons, die „abgerissen“ sind: Heute-Bon, Einkaufsbon, Rezept-Zutaten, Kochmodus-Schritt, Prüfen, Kochbuch-Liste.
- **Schiene:** 6 pt hoher Balken `rail`, volle Breite minus Rand.
- **Raster:** Rand links/rechts 16; Bon-Innenabstand 14–16; Abstand zwischen Bons 12; Zeilen in Bons 8–12 oben/unten.
- **Ziele:** Symbol-Quadrate 48 × 48 (Kochmodus-Schließen 52); Hauptknopf 56 (wichtige 60, Kochmodus 76); Haken 30–32; Zeilen ≥ 52 hoch.
- **Menüleiste (Runde 2, „Bon-Reiter“):** 86 hoch inkl. Home-Bereich, Grund `bg` (hell, nicht schwarz), oben 6-pt-Schiene `rail`. Links vier **ungleich breite**
  Reiter Start · Kochbücher · Plan · Einkauf (Symbol 22 + Text 13, Schrift `fg`; Innenabstand 7); der aktive Reiter ist ein weißer Bon (`card`) mit 3-pt-Strich
  `acText` oben und ExtraBold. Rechts, nach freiem Raum, ein **breiter Bon-Knopf „+ Rezept“** (52 hoch, Innenabstand 14, `ac`, ExtraBold 17). Kein mittiges Plus,
  keine fünf gleichen Felder. Gleiche Ziele wie bisher (Start · Kochbücher · Rezept+ · Plan · Einkauf).
- **Symbole:** eigene Linien-Symbole 22–24 pt, Strich 2,2 pt, eckige Enden (`lineCap .square`, `lineJoin .miter`) – keine SF-Symbole in Kreisen.

## 4. Markenzeichen (Start)

1. **Bonschiene der Woche:** unter dem Kopf eine 6-pt-Schiene, daran 7 Mini-Bons (je 47 × 84, gleichmäßig verteilt, Rand 18). Inhalt: Tageskürzel
   (Mono 15), Datum (Golos Bold 15), darunter ein 22 × 22-Speisefeld, wenn geplant, oder das Wort „frei“ (15). Heute: Fläche `ac`, Schrift `onAc` und das Wort „heute“.
   Frei: kein Grund, 1,5 pt gestrichelter Rahmen `fg`. Tippen öffnet den Tag im Plan.
2. **Einkaufsbon:** Bon (2 Posten) mit Kopfzeile „Einkauf · 14 offen“ (Golos ExtraBold 18, Zahl Mono) und „Zur Liste“ (Bonrot), darunter die 2 ersten zusammengezählten Zeilen
   (Menge rechtsbündig Mono 17 in 62-pt-Spalte, Zutat Bold, rechts „aus 2 Rezepten“ 15), Zackenkante unten.

## 5. Aufbau Platz 1 je Bildschirm

**Start – „Bonschiene der Woche“** (`bilder/start-2.jpg`)
- Kopf: Etikett „MO 14.12. · KW 51“, Titel „Diese Woche“; rechts **Suche** als 48er-Quadrat mit Rahmen und ein Zahnrad ohne Rahmen (Einstellungen/Profil). Kein Personensymbol.
- Markenzeichen 1 (Schiene mit 7 Tages-Bons).
- Heute-Bon: Stempel „HEUTE · ABEND“ links, „35 Min · 2 Portionen“ rechts (15, `mute`); Gerichtname Titel-Stufe 27; Knopfreihe 2 : 1 „Kochen ›“ (`ac`) und „Rezept“ (Rahmen). Zackenkante.
- Markenzeichen 2 (Einkaufsbon) mit **2 Posten** (Schrift 18) und „Zur Liste ›“. Kein Importzähler auf dem Start (steht nur im Plus-Blatt).
- „ZULETZT“ (Etikett) mit „3 von 5 Importen frei“ (15) rechts; 2–3 Zeilen: Rezeptname Bold links, Quelle als Stempel-Etikett rechts (INSTAGRAM, TIKTOK, KOCHBUCH); gestrichelt getrennt.
- Keine Begrüßung („Guten Abend“ aus der heutigen App entfernen); Suche als Symbol oben rechts öffnet die Suche über alle Rezepte.

**Rezept speichern – „Link gefunden + zwei Felder“** (`speichern-2.jpg`, umgebaut nach Bewerter 2)
- Blatt von unten (668 hoch), Ecken 0; Kopf „Neues Rezept holen“ (Titel 26) + Schließen-Quadrat 48.
- Liegt ein Link in der Zwischenablage: graues Feld (`bg`, Innenabstand 16) mit Stempel „LINK GEFUNDEN“ + „aus der Zwischenablage“ (15), Quelle erkannt
  („Instagram-Reel“, Bold 21), Link in Mono 16 (eine Zeile), Hauptknopf „Rezept einlesen ›“ 60 hoch, darunter „Zählt als 1 Import, nur wenn das Einlesen klappt.“ (15). Ohne Link: dasselbe Feld mit „Link einfügen“ als Hauptknopf; das Teilen-Menü (Teilen → Rezeptheft) bleibt der bevorzugte Weg.
- Darunter zwei breite Felder nebeneinander (je 150 hoch, 2-pt-Rahmen): „Foto: Kochbuch oder Bildschirmfoto“ (Etikett PLUS) und „Text einfügen aus Notizen“
  (Etikett FREI*); Symbol oben links, Text unten (Bold 18). Darunter Erklärzeile (15): „Plus = nur mit Rezeptheft Plus (35,99 € im Jahr). Frei* = zählt als Import.“
- „Lieber von Hand schreiben – immer frei“ als unterstrichener Textknopf (Bold 18, Ziel ≥ 48 hoch).
- Gestrichelter Kasten (Lochstreifen): 5 Quadrate 26 × 26 (benutzte gefüllt) + „Noch 3 kostenlose Importe bis Sonntag“ (Bold 16), darunter der Teilen-Tipp (15).

**Rezept prüfen – „Korrekturbon mit drei Antworten“** (`pruefen-2.jpg`, nachgebessert)
- Kopf: Zurück-Quadrat, Titel „Prüfen“, rechts „1 Angabe prüfen“ (ExtraBold 17, `acText`) – keine Genauigkeits-Prozentangabe.
- Bon: Rezeptname (Titel-Stufe, antippbar zum Ändern), „2 Portionen · 25 Min · Instagram“ (15, `mute`).
- Ganz oben im Bon jede unsichere Zeile als `hi`-Feld: Stempel „MENGE FEHLT“ (bzw. Grund), Originaltext (ExtraBold 18), darunter **drei gleich breite Knöpfe**
  52 hoch (Rahmen `onHi`, Schrift 15): „So übernehmen“ · „Menge ergänzen“ · „Original ansehen“ (keine erfundenen Mengen). Bei mehreren unsicheren Zeilen untereinander.
- Zutaten-Tabelle: Menge rechtsbündig in 70-pt-Spalte (Mono 17), Zutat Regular 17; nach 5 Zeilen „+ 5 weitere Zutaten“ (aufklappbar); Zackenkante. Darunter Zeile „Zubereitung · 5 Schritte – ansehen ⌄“ (aufklappbar, vor dem Speichern prüfbar).
- Darunter „KOCHBUCH“ mit Etiketten (gewählt = gefüllt `fg`), „+ NEU“. Hauptknopf unten fest, 60 hoch: „Speichern“.

**Rezept-Ansicht – „Rezept als Bon“** (`rezept-2.jpg`)
- Kopf: Zurück-Quadrat links, rechts Teilen und Mehr (ohne Rahmen).
- Bon: Speisefeld 72 × 72 (später echtes Bild, quadratisch, Ecken 0) + Titel + „40 Min · Webseite“ (15).
- Portionen: [−] 56er-Quadrat, Zahl Mono 30 + „Portionen“, [+] 56er-Quadrat; rechts Umschalter „g/ml | US“ (Segment, aktiv gefüllt `fg`).
- „ZUTATEN“ (Etikett), Tabelle wie beim Prüfen (Mengen passen sich beim Umrechnen sofort an); Zackenkante.
- „Zubereitung · 5 Schritte ›“ (ExtraBold 18) als Zeile, darunter Schritt 1 als Vorschau (rote Mono-Nummer); Notiz darunter (scrollt).
- Unten fest: „Planen“ (Rahmen, 1 Teil) + „Kochen ›“ (`ac`, 2 Teile, 60 hoch). Keine Nährwerte (bewusst, Soll §7).

**Kochmodus – „Große Tippflächen mit Ausgang“** (`kochmodus-2.jpg`, Runde 2: Zusammenführung aus Variante C und Astras Punkten)
- Kopf: Ausgang als Rahmen-Knopf „‹ Zitronen-Risotto“ (52 hoch, Bold 17); rechts Etikett „BILDSCHIRM AN“. Verlassen speichert den aktuellen Schritt; beim nächsten Öffnen „Bei Schritt 3 weitermachen“.
- Schrittzahl groß: „3“ Mono 56 in `acText`, daneben „von 5 · Stand wird gemerkt“ (Bold 18). Kein Fortschrittsbalken, keine Nummernleiste.
- Schritttext Golos ExtraBold 33 / 1,22.
- Menge des Schritts als zweite Ebene: weißer Bon mit „1 l“ Mono 34 + „Gemüsebrühe, heiß“ ExtraBold 23, Zackenkante.
- Timer-Knopf „Timer 18 Min starten“ (Rahmen, 56 hoch, Uhr-Symbol 26) – nur wenn der Schritt eine Zeit nennt. **Neue Funktion** (Zeit aus dem Text lesen, lokaler Wecker).
- Unten zwei Tippflächen über die volle Breite, 190 hoch, Trennlinie 2 pt oben: links „Zurück“ (1 Teil, `card`, Symbol 30), rechts „Weiter ›“ (2,2 Teile, `ac`, ExtraBold 30) mit „Danach: …“ (16) unten in der Fläche. Letzter Schritt: „Fertig gekocht“.

**Wochenplan – „Wochenschiene“** (`plan-2.jpg`)
- Kopf: Etikett „KW 51“, Titel „14.–20. Dezember“ (26); rechts zwei 48er-Quadrate ‹ ›.
- Dunkle Leiste (`ac2`) „Einkaufsliste aktualisieren“ (ExtraBold 17) + „6 Rezepte · nur Neues kommt dazu“ (15) – fügt nur fehlende Posten hinzu, keine Doppelten + Pfeil; führt zur Einkaufsliste.
- 6-pt-Schiene, darunter 7 Zeilen je 58 hoch, Abstand 8: links Tagesstempel 56 breit (Mono-Kürzel + Datum; heute `ac`), rechts nur die geplanten Mahlzeiten als weiße Bons („Abend“ 15 `mute`, heute „Abend · heute“, Name Bold 17), Zeilen ≥ 56 hoch; mehrere Mahlzeiten eines Tages **untereinander** (Abstand 4).
- Freier Tag: gestrichelter Kasten „+ Rezept einplanen“ (öffnet Auswahl Rezept/Freier Eintrag). Lange drücken auf einen Bon: Portionen, Entfernen.

**Einkaufsliste – „Einkaufsbon mit Laden-Knopf“** (`einkauf-2.jpg`, Runde 2)
- Kopf: Titel „Einkauf“; rechts Rahmen-Knopf „+ Eintrag“ (48 hoch). **Kein Segment-Umschalter.**
- Bon-Kopf dunkel (`ac2`): „Bon für KW 51“ (ExtraBold 19), „23 Posten aus 5 Rezepten“ (15), Textknopf „nach Gang · ändern“ (Sortierung: Gang / Rezept);
  rechts Knopf **„Im Laden ›“** (`ac`, 44 hoch) → Einzelansicht wie Variante E (eine Zutat groß, „Im Wagen“, die nächsten drei darunter, Liste jederzeit erreichbar).
- Bon-Körper weiß: Gänge als Trenner „— Obst & Gemüse —“ (Mono 15); Zeilen: Haken 32, Menge rechtsbündig 56 (Mono 17), Zutat Bold 18, darunter Herkunft
  „aus 2 Rezepten ⌄“ (15) – **aufklappbar** zu „Ofengemüse 1 · Risotto 2“.
- Eigener Abschnitt **„Ohne feste Menge“**: „Feta „etwas, nach Geschmack“ (Shakshuka) · Petersilie „frisch““ – wird nie zu einer Zahl zusammengezählt.
- Abhaken in beliebiger Reihenfolge; danach dunkle Leiste über der Menüleiste „Risottoreis abgehakt · ↶ Rückgängig“ (ca. 5 s), Erledigtes ans Gang-Ende.
- „Habe ich immer“ (Salz, Pfeffer, Olivenöl) unter dem Bon bzw. in den Einstellungen.

**Kochbücher – „Register mit großen Zahlen“** (`kochbuecher-2.jpg`)
- Kopf: Titel „Kochbücher“, rechts Rahmen-Knopf „+ Neu“.
- Suchfeld 52 hoch, 2-pt-Rahmen, weiß: „Titel oder Zutat suchen“.
- Dunkler Kopf-Bon (`ac2`) 72 hoch: „42“ Mono 34 + „Alle Rezepte“ Bold 20 + Pfeil.
- Bon mit allen Kochbüchern, je Zeile ≥ 60: Anzahl Mono 26 rechtsbündig in 50-pt-Spalte, Name Bold 19 (darf umbrechen), „zuletzt benutzt · Shakshuka“ (15) **nur beim zuletzt benutzten Buch**, Pfeil rechts; gestrichelte Trenner, Zackenkante.
- Fußnote „Ein Rezept kann in mehreren Kochbüchern stehen.“ Wischen nach links: Umbenennen / Löschen.

## 6. Was in der heutigen App zu ändern ist (Kurzliste)
- `Palette`/`HeftAppearance` (Papierweiß, Serifen, roter runder Plus) durch ein Theme mit den Werten oben ersetzen; Schrift-Dateien (Golos Text, JetBrains Mono) einbinden.
- Begrüßung auf Start entfernen (`home.greeting.*`), Kopf „Diese Woche“; neue Texte u. a. „Neues Rezept holen“, „Link gefunden“, „Rezept holen“, „Bon für Woche %@“, „%d Posten aus %d Rezepten“, „So lassen“, „Menge eintragen“ (neue Schlüssel, alle 8 Sprachen).
- Runden Plus-Knopf durch den eckigen Plus-Block ersetzen; Karten ohne Rahmen/Rundung + Zackenkante.
