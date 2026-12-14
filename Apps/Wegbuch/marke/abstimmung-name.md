# Kilovia (Wegbuch): Abstimmung Name und Symbol, Runde 1 (14.12.2026)

**Kurz gesagt:**
- **Der Name bleibt „Kilovia“.** Er liegt knapp vor Kilomo (Claude) und ViaFolio (Astra). In der App muss deshalb nichts umbenannt werden.
- **Das Symbol wechselt.** Platz 1 ist Astras **„Straßenbuch“**: ein aufgeschlagenes Buch, dessen Seiten eine Straße bilden. Es wird in die
  Farben des Grundstils „Straßenatlas“ umgefärbt. Claudes Kilometerstein kommt nur auf Platz 3. Die beiden blinden Prüfer finden ihn bei
  kleiner Größe unklar, er erinnere an eine Wahlurne oder einen Zettel.
- Dieses Ergebnis gilt ohne Rückfrage. Offen bleibt die **Hürde vor der Veröffentlichung**, siehe unten.

## Verfahren
- **Kandidaten:**
  - 8 Namen von Claude (`namen-claude.md`, Platz 1–7 und 10, ohne die Namen, die im Store schon „belegt“ sind)
  - 8 Namen von Astra (`docs/qualitaet/gegenlesen/frage-name-wegbuch-1.md` auf `cznay1`)
  - 7 Symbole: Claude 1–3 und Astra A–D. Astras SVGs liegen unverändert als `logo-astra-A…D.svg` vor.
- **Bewerter:** Es zählt der **Mittelwert der drei Bewerter**. Die eigenen Punkte der Urheber (Claude 16/20, Astra 18/20) sind nicht
  eingerechnet, weil sie andere Kriterien haben und eigene Vorschläge betreffen.
  1. Der App-Chat (Claude). Er kennt die Urheber.
  2. Zwei unabhängige `claude -p`-Läufe **ohne Angabe der Urheber**, die Namen je Lauf in anderer Reihenfolge. Die Symbole sahen sie nur als
     X1–X7 auf einem Bogen in 180/60/40/29 px, hell und dunkel (`bilder/symbole-blind-runde1.png`, Zuordnung `symbole-blind-zuordnung.json`).
     Auftrag und Antworten liegen in `werkzeuge-abstimmung/`.
- **Kriterien Name** (je 1–5, gleich gewichtet, höchstens 25 Punkte):
  - V: weltweit verständlich und aussprechbar in DE EN FR ES IT PT NL PL
  - S: keine schlechte Bedeutung
  - B: Bezug zu Fahrten und Kilometern
  - U: unterscheidbar von Driversnote, MileIQ und Vimcar
  - M: merkbar
- **Kriterien Symbol** (je 1–5, höchstens 20 Punkte):
  - K: klar bei 60 und 29 px
  - F: sagt „Fahrtenbuch“
  - E: eigenständig, kein KI- oder Stock-Look
  - G: passt zum Grundstil „Straßenatlas“ (Gelb/Schwarz, Blau als Zweitfarbe) oder lässt sich umfärben

## Rangliste Namen
| Platz | Name | von | App-Chat | Prüfer 1 | Prüfer 2 | **Mittel /25** | V | S | B | U | M | wichtigster Einwand |
|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **1** | **Kilovia** | Claude | 21 | 19 | 22 | **20,7** | 4,7 | 4,3 | 4,3 | 3,7 | 3,7 | „Kilo“ ist auch Gewicht und Drogen-Slang (schwach); viele „Kilo…“-Apps |
| 2 | Kilomo | Claude | 20 | 21 | 20 | 20,3 | 5,0 | 4,7 | 3,7 | 3,3 | 3,7 | wirkt verspielt; Kilimo (Bewässerungs-Plattform); Gewicht statt Kilometer |
| 3 | ViaFolio | Astra | 20 | 19 | 21 | 20,0 | 4,0 | 5,0 | 3,7 | 3,7 | 3,7 | lang; Binnen-Großbuchstabe geht beim Hören verloren; „Via“ (Fahrdienst) und „Folio“ vielfach besetzt; DE liest „Folie“ |
| 4 | Etapo | Claude | 20 | 21 | 18 | 19,7 | 4,7 | 4,3 | 3,3 | 3,3 | 4,0 | ETAP (britische Kfz-Versicherungs-App), Tapo (TP-Link); IT „tappo“ = Korken |
| 5 | OdoMark | Astra | 17 | 19 | 18 | 18,0 | 3,0 | 4,3 | 3,7 | 3,3 | 3,7 | „Odo“ kennt in DE/AT kaum jemand (dort „Tacho“); Odoo, D-Mark |
| 6 | Tarmo | Claude | 17 | 19 | 17 | 17,7 | 4,3 | 4,0 | 2,0 | 3,3 | 4,0 | kein Fahrtbezug außer EN „tarmac“ |
| 7 | Viario | Astra | 15 | 20 | 17 | 17,3 | 3,7 | 4,7 | 3,0 | 2,7 | 3,3 | in ES/IT ein normales Wort (schwach schützbar), „Vario“ |
| 8 | Balizo | Claude | 18 | 18 | 16 | 17,3 | 3,7 | 4,0 | 2,3 | 4,3 | 3,0 | nur FR/ES/PT verstehen „Bake“; ES „balazo“ = Schuss |
| 9 | Kilora | Astra | 16 | 18 | 17 | 17,0 | 4,0 | 3,7 | 2,7 | 3,3 | 3,3 | klingt nach Kosmetik/Pharma, Gewicht |
| 10 | Vianto | Claude | 16 | 17 | 18 | 17,0 | 4,3 | 4,3 | 2,0 | 3,0 | 3,3 | Viant, Vianova; ES „viento“ |
| 11 | Logiro | Astra | 12 | 17 | 19 | 16,0 | 3,0 | 3,7 | 2,7 | 3,3 | 3,3 | „g“ je Sprache anders; Giro = Bank; PT „logro“ = Betrug |
| 12 | Hito | Claude | 15 | 17 | 15 | 15,7 | 3,3 | 4,0 | 1,7 | 2,7 | 4,0 | Bezug nur auf Spanisch; „Hit“ |
| 13 | Linvia | Astra | 16 | 17 | 14 | 15,7 | 4,0 | 3,7 | 1,7 | 3,7 | 2,7 | kaum Bezug; IT „l'invia“ = „schickt es“ (passt schlecht zu „Daten bleiben auf dem Gerät“) |
| 14 | Odova | Claude | 14 | 16 | 16 | 15,3 | 3,7 | 3,3 | 2,3 | 3,3 | 2,7 | „Moldova“, PT „ova“ = Rogen |
| 15 | TallyVia | Astra | 14 | 17 | 15 | 15,3 | 2,3 | 4,7 | 2,3 | 3,3 | 2,7 | „tally“ versteht nur, wer Englisch spricht |
| 16 | Folio7 | Astra | 14 | 14 | 12 | 13,3 | 2,7 | 4,3 | 1,3 | 2,3 | 2,7 | die Ziffer klingt in jeder Sprache anders |

**Platz 1 Name: Kilovia.** Einfach gesagt: Man hört „Kilometer“ und „Weg“, und zwar in allen acht Sprachen gleich und ohne Erklärung. Kein
anderer Name hat so viel Bezug zu Fahrten (B 4,3). Die Abstände sind klein, nur 0,4 Punkte zu Kilomo und 0,7 zu ViaFolio. Weil es keinen
klar besseren Namen gibt, bleibt der bisherige. Das spart auch den Umbau. Der Prüfer, der Kilovia am besten bewertet, hält es für den Namen ohne
bekannte Kollision. Der kritischere Prüfer bemängelt die vier Silben und die vielen „Kilo…“-Apps.

**Nicht genommen, obwohl nah dran:**
- **Kilomo** wirkt für eine App, mit der man dem Finanzamt Fahrten nachweist, zu verspielt (Prüfer 1).
- **ViaFolio** gefällt als Paar mit dem Straßenbuch am besten (Prüfer 2: Paar-Note 5). Als Name ist es aber länger, im Deutschen unklar
  („Folio/Folie“), und beide Wortteile sind laut Astra selbst „stark besetzt“ (Prüfpriorität hoch).

## Rangliste Symbole
| Platz | Symbol | von | App-Chat | Prüfer 1 | Prüfer 2 | **Mittel /20** | K | F | E | G | Einwand |
|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **1** | **A Straßenbuch** (X3) | Astra | 17 | 16 | 16 | **16,3** | 4,3 | 4,3 | 3,3 | 4,3 | „Buch + Straße“ ist ein bekanntes Motiv, könnte als Atlas- oder Lese-App gelten |
| 2 | B Zähler mit Haken (X7) | Astra | 15 | 16 | 15 | 15,3 | 3,7 | 4,0 | 3,7 | 4,0 | „00“ bei 29 px klein, wie ein Spielstand; gelber Haken widerspricht „Gelb = offen“ |
| 3 | 1 Kilometerstein (X4) | Claude | 18 | 13 | 11 | 14,0 | 3,0 | 3,3 | 3,3 | 4,3 | zu viele Teile; bei 29 px „Brei“; Wahlurne, Aufgaben-App |
| 4 | C Lückenlose Linie (X1) | Astra | 12 | 15 | 14 | 13,7 | 4,0 | 1,7 | 4,0 | 4,0 | wird als Monogramm „LS/LE“ gelesen, kein Fahrtbezug |
| 5 | D Straßenregister (X5) | Astra | 14 | 14 | 12 | 13,3 | 3,0 | 3,7 | 3,0 | 3,7 | bei kleiner Größe nur noch eine Notiz-App |
| 6 | 2 Mittellinie wird Haken (X2) | Claude | 13 | 9 | 9 | 10,3 | 4,3 | 1,3 | 1,3 | 3,3 | klassisches Aufgaben-Symbol |
| 7 | 3 Leitpfosten (X6) | Claude | 12 | 9 | 9 | 10,0 | 4,0 | 1,3 | 1,3 | 3,3 | Balkendiagramm (Aktien-App) |

Selbst ohne die Stimme des App-Chats (der seinen Kilometerstein mit 18 am höchsten bewertet hatte) liegt das Straßenbuch vorn, mit 16,0 zu 12,0.

**Platz 1 Symbol: „Straßenbuch“ (Idee Astra A), umgefärbt auf den Straßenatlas.** Einfach gesagt: Das Bild zeigt ohne Worte ein Fahrtenbuch,
nämlich ein Buch, in dem eine Straße liegt. Es ist auch auf 29 px noch zu erkennen. Beide Prüfer haben unabhängig vorgeschlagen, es auf
Gelb/Schwarz umzufärben.

**Passt es zu Kilovia?** Ja. „via“ ist die Straße, das Buch ist das Fahrtenbuch, und der Mittelstreifen steht für die Kilometer. Prüfer 2 gab
dem Paar Kilovia + Zähler eine 4. Das Straßenbuch ist als Symbol aber klar stärker (16,3 zu 15,3) und braucht keine Ziffern, die man für einen
echten Kilometerstand halten könnte.

**Umgefärbte Dateien (neu in `marke/`):**
| Datei | Fassung | Farben |
|---|---|---|
| `logo-platz1-strassenbuch.svg` | **hell (Hauptfassung)** | Gelb `#FFC72C` als Grund, Buch Schwarz `#1B1B1B`, Mittelstreifen Logo-Blau `#1450A0` |
| `logo-platz1-strassenbuch-dunkel.svg` | dunkel | Schwarz als Grund, Buch `#E8E8E8`, Mittelstreifen Gelb |
| `logo-platz1-strassenbuch-getoent.svg` | getönt (iOS 18) | Graustufen |
| `logo-platz1-strassenbuch-schwarz.svg` | Reserve | Schwarz als Grund, Buch Weiß, Mittelstreifen Gelb |
| `bilder/vergleich-platz1-strassenbuch.png` | Probebogen | alle Fassungen in 180/60/40/29 px, dazu Astras Original und Claudes Kilometerstein |

Die gelbe Hauptfassung hebt sich auf dem Startbildschirm am stärksten ab. Sie ist am weitesten vom blauen Marktführer entfernt und trägt die
Straßenatlas-Farben direkt. Die Geometrie stammt unverändert von Astra, nur die Farben sind getauscht.

## Folgen für App und Design (nur aufgeschrieben, nichts geändert)
**Name:** Er bleibt „Kilovia“. `project.yml` (`CFBundleDisplayName`, Z. 32), `Sources/Recipe.swift` (`displayName`, Z. 44), `InfoPlist.strings`
und `Localizable.strings` bleiben, wie sie sind.

**Symbol:** Das tauscht der App-Chat, der die Swift- und Resources-Dateien betreut:
1. `marke/render_appicon.js`, Liste `paare` (Z. 11):
   - `logo-claude-1.svg` → `logo-platz1-strassenbuch.svg`
   - `logo-claude-1-dunkel.svg` → `logo-platz1-strassenbuch-dunkel.svg`
   - `logo-claude-1-getoent.svg` → `logo-platz1-strassenbuch-getoent.svg`

   Danach das Skript ausführen und den Alphakanal entfernen (Befehl steht im Kopf des Skripts). Es überschreibt
   `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`, `icon-dark.png` und `icon-tinted.png`.
2. `marke/LIESMICH.md` und `markenidee.md`: Die Markenidee „Kilometerstein mit gelber Kappe“ wird zu **„Kilovia: jeder Kilometer auf dem
   Weg, sauber im Buch“** (Bild: Straße im aufgeschlagenen Buch, Mittelstreifen). Wird vom App-Chat nachgezogen, sobald er das Symbol tauscht.
3. **Design:** Das Zusatzkriterium M in `entwuerfe/abstimmung.md` heißt bisher „passt zu Kilovia (Kilometerstein, gelbe Kappe)“. Ab Runde 2
   heißt es „passt zu Kilovia (Straße im Buch, gelber oder blauer Mittelstreifen, Gelb/Schwarz)“. Der Vorschlag aus Runde 1 Nr. 11, das
   Menü-Symbol „Eingang“ als Kilometerstein zu zeichnen, entfällt. Ersatz: Eingang als offenes Buch mit Mittelstreifen.

## Hürde vor der Veröffentlichung (nicht prüfbar in dieser Umgebung)
- Markenregister DPMA, EUIPO/TMview, USPTO und WIPO für „Kilovia“ (Klassen 9 und 42) sowie ähnliche Schreibweisen wie Kilovía, Kilo Via und
  Kylovia. Bekannt sind nur Treffer aus der Websuche (keiner identisch).
- App-Store-Namensprüfung in App Store Connect (Name reservieren) und Suche im Store nach „Kilovia“ und „Kilo via“.
- Domains (.app, .com, .de): DNS ist in der Umgebung abgeschaltet.
- Muttersprachler: Je Sprache einmal hören, aufschreiben und spontan die Kategorie nennen lassen. Das gilt besonders für PT-BR, ES-MX, FR und
  PL (Umgangssprache).
- Symbol: Ähnlichkeitssuche nach „Buch + Straße“-Symbolen im App Store (Atlas-, Reise-, Lese-Apps) und eine Probe auf einem echten iPhone.

→ Eintrag in `koordination/HUERDEN.md` durch die Steuerung oder den App-Chat. In diesem Auftrag wurde nur unter `marke/` und `entwuerfe/`
geschrieben.

## Grenzen
- Nur zwei blinde Prüfläufe, beide vom selben Modell, und keine Muttersprachler.
- Die Abstände bei den Namen (20,7 / 20,3 / 20,0) liegen innerhalb der Messunschärfe. Entschieden hat die Regel „höchstes Mittel“, und bei
  so knappem Stand spricht der geringere Umbau für den bisherigen Namen.
- Die Werkzeug-Skripte in `werkzeuge-abstimmung/` zeigen auf den Arbeitsordner dieser Sitzung. Sie dienen nur als Nachweis.

## Runde 2 (Astra, `frage-name-wegbuch-2`, 14.12.2026 22:10 UTC) – Ergebnis, übernommen 15.12.2026
- **Name: Kilovia bleibt** (Astra stimmt zu; ViaFolio kein ausreichender Grund für Umbau). Sprachrisiko „Kilo = Gewicht“ klein;
  Schreibweise vor Veröffentlichung in ES-MX, PT-BR, PL prüfen (Quilovia, Kilowia, Kilobia) → Hürde.
- **Symbol:** Farbsystem bestätigt. Bedingung „Mittelstreifen immer auf ausgesparter Fahrbahn“ ist erfüllt (hell Blau auf Gelb,
  dunkel Gelb auf Schwarz, getönt Grau auf Dunkel) – eingesetzte Fassung bleibt.
- **Markenidee kürzer (Astra):** „Kilovia bringt jede Fahrt von der Straße ins Buch.“ Markenzeile DE „Jede Fahrt. Ein Fahrtenbuch.“,
  EN „Every trip. One logbook.“ → übernommen (Store-Texte).
- **Menü-Symbol Eingang als Buch:** ja, Beschriftung bleibt (umgesetzt in `WegGlyphs.swift`).
- Damit ist die Namens-/Symbol-Abstimmung abgeschlossen (2 Runden, Einigung).
