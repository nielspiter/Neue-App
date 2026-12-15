# Theme-Werte zum Nachbau: Grundstil „Safranfaden“ (Empfehlung, Entwürfe v3)

Stand 15.12.2026 · nach `koordination/DESIGN_STANDARD.md` (cznay1). Ersetzt `../v2/theme-werte.md` („Bonschiene“) vollständig.
Alles zentral im Theme halten (`Theme` + `LayoutVariants` im Kern nicht ändern, App-eigene Werte in der App), damit Stil 2/3 ohne Umbau der Abläufe tauschbar bleibt.
Keine eigenen Schriftdateien mehr: nur iOS-Systemschrift (SF Pro, Zahlen SF Pro mit `.monospacedDigit()`).

## 1. Farben

| Rolle | Hell | Dunkel | Verwendung |
|---|---|---|---|
| `bg` | #F6F7F9 | #0B0B0F | Bildschirmgrund (kühles Hellgrau / echtes Dunkel) |
| `card` | #FFFFFF | #16171C | Karten, Blatt „Rezept holen“, Menüleiste |
| `ink` | #111318 | #F2F3F5 | Text, Hauptknopf-Fläche, abgehakte Felder |
| `sub` | #6B7280 | #9CA3AF | Nebentext (4,5:1 auf #F6F7F9, 4,8:1 auf Weiß, 7,7:1 dunkel) |
| `line` | #ECEDF0 | #26272E | Trennlinien 1 pt |
| `line2` | #D9DCE1 | #34363F | Ränder von Abhakfeldern, Zweitknöpfen, Tageringe |
| `soft` | #EEF0F3 | #1F2027 | Zweitknopf-Fläche („Rezept“, „Planen“), Aufklapp-Flächen, Portionen-Leiste |
| `accent` Safran | #F59614 | #FFAD3D | heutiger Tag (Kreis), Punkte geplanter Mahlzeiten, Fortschritt Kochmodus, Timer-Ring, Plus-Zeichen in „+ Rezept“, Markierstrich an der Rückfrage |
| `onAccent` | #111318 | #111318 | Schrift auf Safran (8,2:1) – **nie Weiß auf Safran, nie Safran als Schrift** |
| `tint` | #FFF2DC | #3A2A10 | Herkunft-Pille „aus 2 Rezepten“, aktiver Reiter, „1 Rückfrage“ |
| `onTint` | #111318 | #FFE3B8 | Schrift darauf |
| `primary` (Hauptknopf) | #111318 | #F2F3F5 | „Jetzt kochen“, „Rezept einlesen“, „Rezept speichern“, „Weiter“ (Kochmodus) |
| `onPrimary` | #FFFFFF | #0B0B0F | Schrift darauf |
| `askBg` | #F1F2F5 | #1F2027 | Rückfrage-Feld beim Prüfen (+ 4-pt-Strich links in `accent`) |
| `dim` | #111318 @ 32 % | #000000 @ 55 % | Abdunkeln hinter dem Blatt „Rezept holen“ |
| Fehler (selten) | #D92D45 | #FF6B7D | nur echte Fehler (Einlesen fehlgeschlagen), nie für „ohne feste Menge“ |

Kontraste hell: ink/bg 17:1 · sub/bg 4,5:1 · Weiß auf primary 18,6:1 · onAccent/accent 8,2:1. Keine Verläufe, kein Glas.
Speisebilder: echte Rezeptbilder (aus dem Import) quadratisch, Radius 12–16; ohne Bild: Fläche `soft` mit Linien-Symbol `fork.knife` in `sub`.

## 2. Schrift (SF Pro über Text-Stile, Dynamic Type an)

| Rolle | SwiftUI | Größe (Standard) | Gewicht | Beispiel |
|---|---|---|---|---|
| Seitentitel | `.largeTitle` | 30–34 pt | `.semibold` | „Diese Woche“, „Kochbücher“ |
| Rezeptname groß | `.title` | 26–28 pt | `.semibold` | „Zitronenrisotto“ |
| Abschnitt | `.title3` | 20–22 pt | `.semibold` | „Zutaten“, „Montag, 14. Dezember“ |
| Zeilentitel | `.headline` | 17 pt | `.semibold` | „Einkauf“, „Schnell & warm“ |
| Lesetext | `.body` | 17 pt | `.regular` | Zutaten, Schritte |
| Nebentext | `.subheadline` | 15 pt | `.regular`, Farbe `sub` | „2 Portionen · von kuechenliebe.de“ |
| Kleintext | `.footnote` | 13 pt | `.regular`, `sub` | „Instagram · 25 Min“ |
| Reiter | `.caption2` | 11 pt | `.medium` (aktiv `.semibold`) | „Kochbücher“ |
| Große Zahl | `.system(size: 44…64, weight: .light)` + `.monospacedDigit()`, an `.largeTitle` skaliert (`@ScaledMetric`) | 44–64 pt | `.light` (300) | „35 Minuten“, „14 offen“, „42“, Schritt „3“ |
| Mengen | `.title2` + `.monospacedDigit()` | 22–24 pt | `.light` | „700 g“ |
| Kochmodus-Schritt | `.title2` | 24 pt (Text), Titel 34 pt `.semibold` | `.regular` | „Immer eine Kelle …“ |

Laufweite Titel −0,02 em (`.tracking(-0.5)`), keine Großbuchstaben-Etiketten, keine Kursiv-Auszeichnung.

## 3. Formen, Schatten, Abstände

| Wert | Größe |
|---|---|
| Karten-Radius | 20 pt (`RoundedRectangle(cornerRadius: 20, style: .continuous)`), kleine Flächen 14–16 |
| Knöpfe | Kapsel (`Capsule()`), Höhe 56 (Hauptknopf), 44 (Zweitknopf klein), Kochmodus 64 / Weiter-Fläche 150 hoch |
| Schatten Karten | `color: .black.opacity(0.05), radius: 8, y: 4` (entspricht 0 4 16 rgba(0,0,0,.05)); im Dunkelmodus keiner, stattdessen 1-pt-Linie `line` |
| Linien | 1 pt `line`; Abhakfeld 36×36, Radius 11, Rand 1,6 pt `line2`; abgehakt: Fläche `ink`, Haken weiß |
| Symbole | SF Symbols, `.font(.system(size: 20, weight: .regular))`, Strich einheitlich, Farbe `ink` bzw. `sub` |
| Raster | 8er: Rand 16 (Karten) / 20 (Text), Abstand zwischen Karten 12, in Karten 16–20, Zeilen 11–14 oben/unten |
| Menüleiste | weiß (`card`), 1-pt-Linie oben, 4 Reiter links (Symbol 22 + Wort 11), aktiver Reiter mit Kapsel 52×30 in `tint`; rechts Kapsel „+ Rezept“ 44 hoch, Rand `line2`, Plus in `accent` – nicht schwarz, kein rundes Plus in der Mitte |

## 4. Bildschirme (Platz 1) – Aufbau

**Start**
- Kopf: Datum klein (`sub`) über Titel „Diese Woche“; rechts zwei runde Knöpfe Suche, Zahnrad.
- Karte Wochenstreifen: 7 Spalten (Kürzel, Tageszahl, darunter je geplanter Mahlzeit ein 5-pt-Punkt `accent`, frei = Ring `line2`); heute = Safran-Kreis 40 pt; Tippen wechselt den Tag der Heute-Karte.
- Heute-Karte: „Heute Abend“, Rezeptname `.title`, Quelle; rechts große leichte Zahl „35 Minuten“; darunter Kapsel „Jetzt kochen“ (breit) + „Rezept“ (`soft`).
- Ist heute nichts geplant: Heute-Karte zeigt das zuletzt gespeicherte Rezept mit „Heute kochen“ / „Einplanen“ (Alternative B).
- Karte Einkauf: „Einkauf · 14 offen“, „Liste ›“, zwei Zeilen Menge (groß, leicht) + Zutat + Pille „aus 2 Rezepten“.
- „Zuletzt gespeichert“: 2 Zeilen mit Bild 44, Name, „Instagram · 25 Min“.

**Rezept holen (Blatt)**
- Blatt mit Griff, Titel „Rezept holen“, Schließen rund.
- „Aus dem Internet“: erkannter Link als Fläche (`bg`, Linie) mit Pille „Link erkannt“, Quelle als Satz („Instagram-Reel von @…“), Kapsel „Rezept einlesen“, direkt darunter 5 Striche Kontingent + „Noch 3 von 5 Importen frei bis Sonntag. Zählt nur, wenn das Einlesen klappt.“
- Ohne erkannten Link an derselben Stelle Feld „Link einfügen“ + „Einfügen“ (Alternative B).
- Gruppen „Aus einem Bild“ (Kochbuchseite · nur mit Plus, Bildschirmfoto · nur mit Plus) und „Mit eigenen Worten“ (Text einfügen · 1 Import, Selbst schreiben · kostenlos, ohne Limit) als Zeilen mit Symbol.
- Fußzeile: Teilen-Hinweis, „Kein Konto nötig“.

**Prüfen**
- Kopf „Abbrechen“ + Pille „1 Rückfrage“; Rezeptname, „2 Portionen · 25 Min · Instagram“.
- Zutaten als Tabelle Menge | Einheit | Zutat, „Bearbeiten“ rechts.
- Die unsichere Zeile klappt an Ort und Stelle auf (`askBg`, Safran-Strich links): Frage, „Im Original steht nur …“, Auswahl-Kapseln „400 g / 800 g / Andere“, „Ohne Größe übernehmen“, „Original ansehen“.
- „etwas Feta, nach Geschmack“ ist keine Rückfrage: Nebenzeile „ohne feste Menge · wird so übernommen“.
- „+ 5 weitere“, „Zubereitung · 5 Schritte ›“, Kochbuch als Kapseln, unten „Rezept speichern“.

**Rezept**
- Kopf: Zurück, Teilen, „…“ (darin Einheiten g/ml ↔ US).
- Name `.largeTitle`, Pille Quelle („kuechenliebe.de“, antippbar), Kochbuch; rechts große Zahl Minuten.
- Leiste Portionen − 2 + (`soft`, Kapsel).
- Zutaten: Name links, Menge rechts fett mit gleich breiten Ziffern; „Zum Einkauf ›“.
- Zubereitung: Schritt mit Mengen fett im Text; unten fest „Planen“ + „Jetzt kochen“.

**Kochmodus** (ohne Menüleiste, Bildschirm bleibt an)
- Kopf: Schließen + Rezeptname, rechts „Bildschirm bleibt an“; 5 feine Segmente (erledigt `ink`, aktuell `accent`).
- Große leichte Schrittzahl „3“ + „von 5 · Stand wird gemerkt“; Schritt-Titel 34 pt; Anweisung 24 pt mit Ziel in Worten.
- Karte „Für diesen Schritt“: Menge groß leicht + Zutat.
- Kapselzeile „etwa 18 Min · ungefähre Garzeit“ + „Timer starten“; laufender Timer = Ring + Restzeit (Alternative B).
- Unten fest 150 pt: „Zurück“ (schmal) | „Weiter →“ + „Danach: …“ (breit, `primary`).

**Wochenplan**
- Kopf: „KW 51 · 7 Mahlzeiten aus 5 Rezepten“, Titel „14.–20. Dezember“, Pfeile.
- Karte „Einkaufsliste ergänzen · 2 neue Zutaten · 1 Menge geändert“ + Kapsel „Ansehen“ (Text richtet sich nach der echten Abgleich-Logik).
- 7 Zeilen: links Tag (Kürzel + Zahl, heute Safran-Kreis), rechts Karte je Tag mit Mahlzeiten (Art, Name, „35 Min · 2 Port.“); freie Tage gestrichelt „+ Rezept einplanen“.
- Tippen auf den Tag: weitere Mahlzeit; Tippen auf die Karte: Tagesblatt mit Portionen, Dauer, „Ändern“ (Alternative B).

**Einkauf**
- Titel „Einkauf“, „+ Artikel“; große leichte Zahl „14“ + „offen · aus 5 Rezepten“, „Nach Gängen ⌄“.
- Gänge als kleine Überschrift; Zeile: Menge (groß, leicht) + Artikel, darunter Pille „aus 2 Rezepten ⌄“ (aufgeklappt: Rezept + Teilmenge auf `soft`); Abhakfeld 36 pt rechts, ganze Zeile tippbar.
- Bestimmte + unbestimmte Teilmenge in einer Zeile („200 g Feta“ / „+ etwas nach Geschmack“); nur unbestimmt: „Petersilie, frisch · ohne feste Menge“ voll abhakbar.
- Nach dem Abhaken 5 s Leiste „Risottoreis abgehakt · Rückgängig“ (dunkle Kapsel über der Menüleiste).
- Optional „Im Laden“: ein Gang je Seite, Felder 48 pt, „Nächster Gang“, Überspringen, Suchen (Alternative B).

**Kochbücher**
- Titel „Kochbücher“, rechts „+ Kochbuch anlegen“; Suchfeld „Titel oder Zutat suchen“.
- Karte „Alle Rezepte · auch ohne Kochbuch“ mit großer Zahl „42“.
- Liste der Bücher: Name, zwei Beispielrezepte, große leichte Zahl, Aufklapp-Pfeil; aufgeklappt 3 Rezepte mit Dauer + „Alle 12 öffnen“.
- Fußnote „Ein Rezept kann in mehreren Kochbüchern stehen.“

## 5. Andere Grundstile (für einen späteren Wechsel)

| Wert | Stil 2 „Wasserblau“ | Stil 3 „Rote Bete“ |
|---|---|---|
| bg / card | #FFFFFF / #F6F7F9 (Flächen ohne Schatten) | #FFFFFF / #FFFFFF + Linie #ECEDF0 |
| accent hell / dunkel | #3B7BF5 / #6EA2FF (Text #2A66E0) | #D936B5 / #F27AD8 (Text #B8269A) |
| tint hell / dunkel | #EAF1FE / #12233F | #FCEAF8 / #3A1233 |
| primary | #2A66E0 (Weiß darauf 5,2:1) | #111318 |
| onAccent | #FFFFFF | #FFFFFF |
