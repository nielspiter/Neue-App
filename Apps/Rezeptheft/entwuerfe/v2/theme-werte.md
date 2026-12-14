# Theme-Werte zum Nachbau: Grundstil „Bonschiene“ (Empfehlung, Entwürfe v2)

Stand 14.12.2026 · Quelle: `entwuerfe.json` (stile[0].vars), Bilder `bilder/*-2.jpg` (Platz 1 je Bildschirm). Maße in pt (1 CSS-px = 1 pt bei 390 pt Breite).
Alles zentral im Theme halten (Nachtrag 17:00 Nr. 1), damit ein Wechsel auf einen anderen Grundstil ohne Umbau der Abläufe geht.

## 1. Farben

| Rolle | Hell | Dunkel | Verwendung |
|---|---|---|---|
| `bg` Edelstahl | #E4E7EA | #121416 | Bildschirmgrund |
| `card` Bon | #FFFFFF | #1E2124 | Bons (Karten), Zackenkante in derselben Farbe |
| `fg` Tinte | #111315 | #F1F3F4 | Text, 2-pt-Rahmen, aktive Segmente (Fläche) |
| `mute` | #495057 | #A4ACB3 | Etiketten, Nebentext (≥ 6:1 auf bg hell) |
| `ac` Bonrot | #D2241A | #FF4B3E | Haupthandlung, Stempel „heute“/„prüfen“, Plus-Block |
| `onAc` | #FFFFFF | #111315 | Schrift auf Bonrot |
| `ac2` | #111315 | #F1F3F4 | dunkle Kopfleisten („Alle Rezepte“, Einkaufsliste der Woche) |
| `onAc2` | #FFFFFF | #111315 | Schrift darauf |
| `sep` | #111315 (gestrichelt) | #5A6168 (gestrichelt) | Trennlinien in Bons |
| `rail` Schiene | #8E979E | #4A5258 | 6-pt-Schiene über den Tages-Bons |
| `bar` Menüleiste | #111315 | #000000 | Grund der Menüleiste |
| `barFg` / `barOn` | #A9B1B7 / #FFFFFF | #8E979E / #FFFFFF | Reiter inaktiv / aktiv |
| `hi` / `onHi` | #FFE1DC / #8E140D | #3A1512 / #FF8A80 | „Nicht sicher gelesen“-Feld |
| `ok` / `warn` | #1E7A3C / #9A4B00 | #4CC27A / #FFB454 | selten (gespeichert / Hinweis) |
| `dim` | #111315 @ 62 % | #000000 @ 70 % | Abdunkeln hinter dem Plus-Blatt |
| Speisefelder | #E0603E, #E9C547, #7FA650 mit Punktraster (Punkt 1,3 pt, Raster 6 pt, Schwarz 20 %) | gleich | kleine Bildfelder, bis echte Rezeptbilder da sind |

Kontraste (hell): fg/bg 15,6:1 · mute/bg 6,3:1 · weiß auf Bonrot 5,3:1 · onHi/hi 8,5:1. Keine Verläufe, keine Schatten, kein Glas.

## 2. Schriften (Google Fonts, Lizenz SIL Open Font License 1.1 – Lizenztext `OFL.txt` mit in das App-Bundle bzw. die Danksagungen)

| Rolle | Familie | Gewicht | Datei (statische TTF) | PostScript-Name | Bezug |
|---|---|---|---|---|---|
| Titel, Etiketten, Mengen | **JetBrains Mono** | ExtraBold 800 | `JetBrainsMono-ExtraBold.ttf` | `JetBrainsMono-ExtraBold` | statisch aus dem Release-Paket `JetBrainsMono-2.304.zip`, Ordner `fonts/ttf/` (Google Fonts liefert im Repo nur die variable `JetBrainsMono[wght].ttf`; Lizenz `ofl/jetbrainsmono/OFL.txt`) |
| (Reserve) | JetBrains Mono | Bold 700 | `JetBrainsMono-Bold.ttf` | `JetBrainsMono-Bold` | wie oben |
| Lesetext | **Atkinson Hyperlegible** | Regular 400 | `AtkinsonHyperlegible-Regular.ttf` | `AtkinsonHyperlegible-Regular` | google/fonts `ofl/atkinsonhyperlegible/` |
| Lesetext fett, Knöpfe | Atkinson Hyperlegible | Bold 700 | `AtkinsonHyperlegible-Bold.ttf` | `AtkinsonHyperlegible-Bold` | wie oben |

Einbinden: Dateien nach `Apps/Rezeptheft/Resources/Fonts/`, in `project.yml` als Ressourcen, `UIAppFonts` in der Info.plist. In SwiftUI immer
`Font.custom(name, size:, relativeTo:)`, damit große Schrift (Dynamic Type) mitwächst. Beide Schriften haben Umlaute, ß, „“ und die Zeichen für FR/ES/IT/PT/NL/PL.

### Schriftstufen (mind. 3 klar verschiedene)

| Stufe | Schrift | Größe / Zeilenhöhe | Extras | relativeTo |
|---|---|---|---|---|
| Titel (Bildschirm, Gericht) | JetBrains Mono ExtraBold | 26–28 / 1,08 | GROSSBUCHSTABEN, Laufweite −0,02 em | `.title` |
| Kochmodus-Schritt | Atkinson Bold | 31 / 1,25 | – | `.largeTitle` |
| Zeilentitel (Rezept, Zutat) | Atkinson Bold | 18–19 / 1,3 | – | `.headline` |
| Lesetext | Atkinson Regular | 17 / 1,35 | – | `.body` |
| Mengen in Bon-Spalte | JetBrains Mono ExtraBold | 16–17 | rechtsbündig, Spalte 58–76 pt | `.body` |
| Etikett / Stempel | JetBrains Mono ExtraBold | 12–13 | GROSSBUCHSTABEN, Laufweite +0,06 em | `.caption` |
| Nebentext | Atkinson Regular | 14 | Farbe `mute` | `.footnote` |
| Knopf | Atkinson Bold | 18 (Kochmodus 22) | – | `.headline` |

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
- **Menüleiste:** 86 hoch inkl. Home-Bereich, Grund `bar`; Reihenfolge Start · Kochbücher · [+] · Plan · Einkauf; aktiver Reiter mit 3-pt-Strich
  oben in `barOn`; die Mitte ist ein **eckiger Plus-Block** 78 × 58 in `ac`, 10 pt nach oben über die Leiste gezogen, Plus-Symbol 24 + Beschriftung „REZEPT“.
- **Symbole:** eigene Linien-Symbole 22–24 pt, Strich 2,2 pt, eckige Enden (`lineCap .square`, `lineJoin .miter`) – keine SF-Symbole in Kreisen.

## 4. Markenzeichen (Start)

1. **Bonschiene der Woche:** unter dem Kopf eine 6-pt-Schiene, daran 7 Mini-Bons (je 46 × 76, gleichmäßig verteilt, Rand 18). Inhalt: Tageskürzel
   (Mono 13–14), Datum (Atkinson Bold 14), darunter ein 22 × 22-Speisefeld, wenn geplant, oder „frei“. Heute: Fläche `ac`, Schrift `onAc`.
   Frei: kein Grund, 1,5 pt gestrichelter Rahmen `fg`. Tippen öffnet den Tag im Plan.
2. **Einkaufsbon:** Bon mit Kopfzeile „EINKAUF · 14 OFFEN“ (Mono) und „Zur Liste“ (Bonrot), darunter die 3 ersten zusammengezählten Zeilen
   (Menge rechtsbündig Mono 16 in 64-pt-Spalte, Zutat Bold, rechts „aus 2 Rezepten“ klein), Zackenkante unten.

## 5. Aufbau Platz 1 je Bildschirm

**Start – „Bonschiene der Woche“** (`bilder/start-2.jpg`)
- Kopf: Etikett „MONTAG 14.12. · WOCHE 51“, Titel „DIESE WOCHE“; rechts Profil als 48er-Quadrat mit Rahmen (kein Kreis).
- Markenzeichen 1 (Schiene mit 7 Tages-Bons).
- Heute-Bon: Stempel „HEUTE · ABEND“ links, „35 MIN · 2 P.“ rechts (Mono 14, `mute`); Gerichtname Titel-Stufe 27; Knopfreihe 2 : 1 „Kochen ›“ (`ac`) und „Rezept“ (Rahmen). Zackenkante.
- Markenzeichen 2 (Einkaufsbon).
- „ZULETZT GESPEICHERT“ (Etikett) mit „3 von 5 Importen frei“ rechts; 3 Zeilen: Rezeptname Bold links, Quelle als Stempel-Etikett rechts (INSTAGRAM, TIKTOK, KOCHBUCH); gestrichelt getrennt.
- Keine Begrüßung („Guten Abend“ aus der heutigen App entfernen), kein Suchfeld auf Start (Suche liegt in Kochbücher).

**Rezept speichern – „Link bereit + Import-Lochstreifen“** (`speichern-2.jpg`)
- Blatt von unten, fast volle Höhe (694), Ecken 0; Kopf „REZEPT SPEICHERN“ + Schließen-Quadrat 48.
- Liegt ein Link in der Zwischenablage: graues Feld (`bg`) mit Stempel „LINK BEREIT“, Link in Mono 16 (eine Zeile, abgeschnitten), Hauptknopf „Rezept lesen ›“ voll breit. Ohne Link: an derselben Stelle „Link einfügen“ als Hauptknopf.
- Darunter 4 Textzeilen ohne Symbole, je ≥ 64 hoch: „Text einfügen“, „Foto einer Kochbuch-Seite“ (Etikett PLUS), „Bildschirmfoto“ (PLUS), „Von Hand schreiben“ (FREI); Untertitel klein.
- Unten „IMPORTE DIESE WOCHE“: 5 Quadrate 30 × 30 (benutzte gefüllt `fg`, freie mit Rahmen) + „3 von 5 frei“; Satz „Von Hand schreiben zählt nicht …“ und der Teilen-Tipp.

**Rezept prüfen – „Korrekturbon“** (`pruefen-2.jpg`)
- Kopf: Zurück-Quadrat, Titel „PRÜFEN“, rechts „10/11 SICHER“ (Mono 14).
- Bon: Rezeptname (Titel-Stufe, antippbar zum Ändern), Zeile „2 P. · 25 MIN · INSTAGRAM.COM/…“ (Mono 13, `mute`).
- Ganz oben im Bon jede unsichere Zeile als `hi`-Feld: Stempel „NICHT SICHER GELESEN“, „Ändern“ rechts, darunter der Originaltext + „Menge fehlt“.
- Zutaten-Tabelle: Menge rechtsbündig in 70-pt-Spalte (Mono 16, „–“ wenn keine Menge), Zutat Regular 17; gestrichelte Trenner; Zackenkante.
- Darunter „KOCHBUCH“ mit Etiketten zum Antippen (gewählt = gefüllt `fg`), „+ NEU“. Hauptknopf unten fest, 60 hoch: „Speichern · 5 Schritte gelesen“.

**Rezept-Ansicht – „Rezept als Bon“** (`rezept-2.jpg`)
- Kopf: Zurück-Quadrat links, rechts Teilen und Mehr (ohne Rahmen).
- Bon: Speisefeld 72 × 72 (später echtes Bild, quadratisch, Ecken 0) + Titel + „40 MIN · WEBSEITE“.
- Portionen: [−] 56er-Quadrat, Zahl Mono 30 + „Portionen“, [+] 56er-Quadrat; rechts Umschalter „g/ml | US“ (Segment, aktiv gefüllt `fg`).
- „ZUTATEN · FÜR 4“, Tabelle wie beim Prüfen (Mengen passen sich beim Umrechnen sofort an); Zackenkante.
- „ZUBEREITUNG · 5 SCHRITTE ›“ als Zeile, darunter Schritt 1 als Vorschau (rote Mono-Nummer); Notiz darunter (scrollt).
- Unten fest: „Planen“ (Rahmen, 1 Teil) + „Kochen ›“ (`ac`, 2 Teile, 60 hoch). Keine Nährwerte (bewusst, Soll §7).

**Kochmodus – „Ein Bon pro Schritt“** (`kochmodus-2.jpg`)
- Kopf: Schließen-Quadrat 52; rechts Rezeptname (Etikett) + „Bildschirm bleibt an“.
- Nummernfelder 1–5 je 52 hoch in einer Reihe: erledigte weiß mit durchgestrichener Ziffer, aktuelle `ac`, kommende mit Rahmen; antippbar zum Springen.
- Großer Bon: „SCHRITT 3 VON 5“ (Etikett rot), Schritttext Atkinson Bold 31; „IN DIESEM SCHRITT“ + Zutaten des Schritts (Menge Mono 20 + Name Bold 20). Zackenkante.
- Darunter gestrichelter Kasten „DANACH“ mit dem nächsten Schritt (Bold 17).
- Unten fest: „‹ Zurück“ (Rahmen, 1 Teil) + „Weiter ›“ (`ac`, 2 Teile), beide 76 hoch; letzter Schritt: „Fertig gekocht“. Bildschirmsperre aus.

**Wochenplan – „Wochenschiene“** (`plan-2.jpg`)
- Kopf: Etikett „14.–20. DEZEMBER“, Titel „WOCHE 51“; rechts zwei 48er-Quadrate ‹ ›.
- Dunkle Leiste (`ac2`) „EINKAUFSLISTE DIESER WOCHE“ + „6 Rezepte · gleiche Zutaten zusammengezählt“ + Pfeil; führt zur Einkaufsliste.
- 6-pt-Schiene, darunter 7 Zeilen je 58 hoch, Abstand 8: links Tagesstempel 56 breit (Mono-Kürzel + Datum; heute `ac`), rechts nur die geplanten Mahlzeiten als weiße Bons (Etikett „ABEND“ + Name Bold 16), bei zwei Einträgen 1,7 : 1.
- Freier Tag: gestrichelter Kasten „+ Rezept einplanen“ (öffnet Auswahl Rezept/Freier Eintrag). Lange drücken auf einen Bon: Portionen, Entfernen.

**Einkaufsliste – „Kassenbon, zusammengezählt“** (`einkauf-2.jpg`)
- Kopf: Etikett „14 OFFEN · 3 ERLEDIGT“, Titel „EINKAUF“; rechts Rahmen-Knopf „+ Eintrag“ (48 hoch).
- Umschalter „nach Gang | nach Rezept“ voll breit.
- Ein Bon über die ganze Liste: Gang-Überschriften zentriert „— OBST & GEMÜSE —“ (Mono 13); Zeilen: Haken 32 (eckig, 2 pt), Menge rechtsbündig 58 (Mono 17), Zutat Bold 18 + „aus 2 Rezepten“ klein bzw. rot „prüfen: dazu „etwas Feta““.
- Erledigte Zeilen ans Ende des Gangs, 50 % Deckkraft, durchgestrichen. Zackenkante unten.
- Unter dem Bon: „Habe ich immer (ausgeblendet): Salz · Pfeffer · Olivenöl“ (antippen = Liste bearbeiten).

**Kochbücher – „Register mit großen Zahlen“** (`kochbuecher-2.jpg`)
- Kopf: Titel „KOCHBÜCHER“, rechts Rahmen-Knopf „+ Neu“.
- Suchfeld 52 hoch, 2-pt-Rahmen, weiß: „Titel oder Zutat suchen“.
- Dunkler Kopf-Bon (`ac2`) 72 hoch: „42“ Mono 34 + „Alle Rezepte“ Bold 20 + Pfeil.
- Bon mit allen Kochbüchern, je Zeile ≥ 64: Anzahl Mono 26 rechtsbündig in 50-pt-Spalte, Name Bold 19, darunter „zuletzt: Shakshuka“ klein, Pfeil rechts; gestrichelte Trenner, Zackenkante.
- Fußnote „Ein Rezept kann in mehreren Kochbüchern stehen.“ Wischen nach links: Umbenennen / Löschen.

## 6. Was in der heutigen App zu ändern ist (Kurzliste)
- `Palette`/`HeftAppearance` (Papierweiß, Serifen, roter runder Plus) durch ein Theme mit den Werten oben ersetzen; Schrift-Dateien einbinden.
- Begrüßung auf Start entfernen (`home.greeting.*` bleibt für andere Sprachen ungenutzt oder wird gelöscht), Kopf „Diese Woche“ (neuer Schlüssel nötig, DE + EN …).
- Runden Plus-Knopf durch den eckigen Plus-Block ersetzen; Karten ohne Rahmen/Rundung + Zackenkante.
