# Begründung Lucevia (früher „Bibel & Glaube“): Entscheidungen, Alternativen, Vorbereitetes

Stand 17.12.2026 · nach `koordination/ENTSCHEIDUNGSWEG.md` Nr. 8–11 (Zweig `claude/project-thread-cznay1`) · Zweig `claude/bibel-leitbild`.
Alle Fragen unten wurden **von Claude entschieden (Empfehlung)**, wo nicht anders vermerkt. Niels kann jede Wahl ändern; dann wird nur dieser Punkt
umgebaut. Der kurze Entscheidungsweg mit Uhrzeiten steht in `koordination/entscheidungen/bibel.md` (Zweig `claude/project-thread-cznay1`).

**Quellen der Belege:** Leitbild YouVersion (`LEITBILD.md`), Soll-Konzept (`SOLL.md`), Design-Abstimmung Runde 1 (`entwuerfe/abstimmung.md`,
Claude-Prüfer + Astra, Einigung in Runde 2), Blindtest v2 nach Projektstandard Design (`entwuerfe/abstimmung-v2.md`, `entwuerfe/v2/urteil-claude-v2.md`,
Schlüssel `entwuerfe/v2/schluessel-v2.json`; Astra hatte kein Guthaben, deshalb nur Claude-Prüfer), Marke (`marke/README.md`, zwei Blindrunden),
Lizenzen (`LIZENZ.md`), Projektstandard Design (`koordination/DESIGN_STANDARD.md` auf `cznay1`).

**Wie die Bilder zu lesen sind:** Die Entwurfsbilder in `entwuerfe/v2/bibel-v2-N.jpg` zeigen je Bildschirm sechs Varianten A–F nebeneinander (blind gemischt).
Welcher Buchstabe welche Variante ist, steht im Schlüssel und hier im Text. Punktzahlen = gewichtete Summe des Blindtests v2 (1–5).
Ältere Entwürfe (vor dem Projektstandard, mit Creme/Serifen, heute nicht mehr erlaubt) liegen in `entwuerfe/bilder/` und `entwuerfe/abstimmung/`.

**Bildschirmfotos der gebauten App:** vorhanden sind nur Heute, Lesen, Pläne und Ich (DE und 7 weitere Sprachen). Für Stelle wählen, Tag geschafft,
Einstellungen/Sprache, Bezahlseite und Fragebogen gibt es noch **kein** Foto der gebauten Fassung (Foto-Läufe ohne Mac-Rechner abgebrochen bzw. kein
Eintrag in `screenshots.txt`); dort steht der Hinweis „Foto fehlt“.

---

## Teil 1 · Die ganze App

### 1.1 Name: **Lucevia**
- **Gewählt:** Lucevia (*luce* = Licht, *via* = Weg; „Dein Wort ist meines Fußes Leuchte und ein Licht auf meinem Wege“, Ps 119,105). Der Name bleibt in allen
  8 Ländern gleich, darunter ein Untertitel je Sprache (DE „Bibel lesen, still & privat“).
- **Warum:** 7 Zeichen, in allen 8 Sprachen sprechbar, keine peinliche Bedeutung bekannt, nicht YouVersion-ähnlich (kein „You“, kein „Bible App“).
  Websuche 17.12. ohne gleichnamige App, Marke oder Website. Blindprüfung nach einer Verbesserungsrunde: Lucevia Ø 30,5 vor Lucerna 30,0.
- **Annahmen:** Der Name ist im App Store und im Markenregister frei. **Nicht geprüft** (Datenbanken aus der Arbeitsumgebung gesperrt): App-Store-Namenssuche,
  DPMA/EUIPO/USPTO Klasse 9 und 41, Domains.
- **Alternativen** (Logos für Namen gibt es nicht einzeln; die Logos unten passen zu allen Licht-Namen):
  - **Lucerna** (Ø 30,0, lat. „Lampe“, Wort aus der Vulgata zu Ps 119,105) – *besser, wenn* die Markenprüfung ergibt, dass „Lucernia“ (vorhandene Bibel-App,
    ein Buchstabe Unterschied) kein Hindernis ist; der Wortsinn ist der schönste.
  - **Matina** (Ø 29,0, an ital. *mattina* = Morgen) – *besser, wenn* Lucevia markenrechtlich scheitert und ein frei klingender Morgen-Name ohne Bibelbezug reicht.
  - **Aurela** (27,5), **Lumivia** (27,0, Nähe zu Lichtmarken), **Albor** (26,5); vergeben bzw. durchgefallen: Selah, Lectio, Lumen, Verso, Lampa, Verbia, Oriel.
  - Bisheriger Name **„Bibel & Glaube“** – *besser, wenn* die App nur im deutschsprachigen Raum erscheinen soll (sagt sofort, was die App ist, ist aber nicht schützbar).
- **Vorbereitet:** Name steht in einer Stelle (`Sources/Recipe.swift` `displayName`) plus Texte in 8 Sprachen (`werkzeuge/texte.py`, `InfoPlist.strings`) und
  `STORE.md`. Ordner, Bundle-ID und Abo-IDs behalten den alten Namen, ein Namenswechsel braucht also keinen neuen App-Eintrag.

### 1.2 Logo: **Öllampe mit goldener Flamme auf Indigo**

| Gewählt | Probe auf dem Startbildschirm |
|---|---|
| ![Logo Öllampe hell](marke/logo-gewaehlt-lucevia-hell.png) | ![Startbildschirm mit Öllampe](marke/startbildschirm-gewaehlt-lucevia-hell.png) |

- **Warum:** zeigt wörtlich das Licht aus Ps 119,105 und damit den Namen; biblisch ohne Kreuz-Klischee; anders als das Buch-Symbol fast aller Bibel-Apps
  und anders als YouVersion (rotes/braunes Quadrat mit Buch). Blindprüfer und Claude einig: Ø 32,0, bei 60 px hell und dunkel klar erkennbar.
- **Annahme:** Indigo + Gold wirkt auf dem Startbildschirm ruhig, nicht kirchlich-schwer.
- **Alternativen:**
  - **A Weg zum Licht** (Ø 30,5) ![Weg zum Licht](marke/logo-a-weglicht-hell.png) – *besser, wenn* die App stärker als „Weg/Begleiter“ verstanden werden soll als als „Licht“.
  - **D „L“ mit Flamme** (Ø 29,5) ![L mit Flamme](marke/logo-d-lweg-hell.png) – *besser, wenn* der Name Lucevia bekannter werden soll als das Bild (Buchstaben-Marke).
  - **B Buch mit Lesebändchen** (Ø 28,5) ![Buch mit Lesebändchen](marke/logo-b-buchweg-hell.png) – *besser, wenn* Nutzer im App Store sofort „Bibel“ erkennen sollen (passt zum Lesebändchen der Menüleiste).
- **Vorbereitet:** alle vier Logos als SVG und PNG, hell und dunkel, plus Startbildschirm-Proben (`marke/`). Wechsel = PNG in
  `Resources/Assets.xcassets/AppIcon.appiconset/icon.png` ersetzen. Formen: `werkzeuge/gen_marke.py`.

### 1.3 Grundstil: **Projektstandard Design (weiß, leicht, Indigo)**

![Grundstile im Vergleich (früher)](entwuerfe/stile/stil-1.png)

- **Gewählt:** weißer Grund (dunkel #0B0B0F), Flächen #F6F7F9, Haarlinien #ECEDF0, Radius 16, Pillen-Knöpfe, Systemschrift SF Pro für alles Bedienbare,
  **Literata nur für den Bibeltext** (Schrift für langes Lesen am Bildschirm), keine Großbuchstaben-Etiketten. Zwei Markenzeichen: das **Lesebändchen**
  über dem aktiven Menüplatz und die **wachsenden Buchrücken** als Fortschritt.
- **Warum:** Vorgabe des Inhabers vom 14.12. („leicht, menschlich, wie Cal AI, nicht Papyrus/altbacken“, `DESIGN_STANDARD.md`). Blindtest v2: Gesamtkombination
  „leicht, modern, hochwertig: ja · menschliches Studio · keine YouVersion-Kopie im Aussehen“. Serifen nur im Lesetext, weil die Zielgruppe (oft über 50) lange
  Kapitel liest; Kontraste gerechnet 16,3:1 (Text) und 8,2:1 (Nebentext).
- **Annahme:** Die Serifenschrift im Bibeltext gilt nicht als „Serifen-Titel“ im Sinne des Standards (dort verboten sind Serifen in Titeln).
- **Alternativen** (frühere Grundstile, alle in `entwuerfe/frage-entwuerfe.json` mit Farbwerten; Bild jeweils die ganze Entwurfsseite in diesem Stil):
  - **Laudes – Morgenlicht** (bis 15.12. gebaut: kühles Hellblau-Weiß #F2F5FA, Familjen Grotesk, 2-px-Ecken) ![Laudes](entwuerfe/stile/stil-1.png) – *besser, wenn* Niels eine eigenwilligere, eckigere
    Gestalt will; sie ist näher am Stundenbuch, verstößt aber gegen „keine Kapitälchen-Etiketten“ und ist weniger „leicht“.
  - **Gesangbuch** (schwarz-weiß, feine Linien, große Liednummern) ![Gesangbuch](entwuerfe/stile/stil-4.png) – *besser, wenn* die Zielgruppe gezielt Gemeinde-Menschen mit Gesangbuch-Gewohnheit sind.
  - **Siegellack – Klosterkerze** (dunkel, Siegelrot) ![Siegellack](entwuerfe/stile/stil-3.png), **Bleiglas** (Weinrot/Smaragd) ![Bleiglas](entwuerfe/stile/stil-2.png), **Flugblatt** (Plakat, Slab-Schrift) ![Flugblatt](entwuerfe/stile/stil-5.png) –
    *besser nur*, wenn der Projektstandard für diese App aufgehoben würde (dunkle bzw. rote Grundtöne sind dort verboten).
  - Ganz früh: **„Papier & Tinte“** (Creme + Tannengrün, `entwuerfe/bilder/platz-7.jpg`) – heute durch den Standard ausgeschlossen (Creme verboten).
- **Vorbereitet:** Alle Farben an einer Stelle (`enum Palette` in `Sources/Recipe.swift`, hell + dunkel), Schriften über `AppFont` (`Views/Components.swift`);
  die Laudes-Werte stehen als Kommentar-Verweis dort. Ein Stilwechsel ist ein Tausch der Werte, kein Umbau der Bildschirme.

### 1.4 Farbe: **Indigo #2D3A9E** (dunkel #8E9BFF), Gold #E2A23B nur klein
- **Warum:** Indigo = Dämmerung/Morgen der Markenidee, im Stilregister für diese App eingetragen (keine andere App hat Indigo). Gold ist nur die Flamme:
  Serie und Markierfarbe, nie Text, nie Knopf. Blindtest v2 verlangte ausdrücklich: zweite Akzentfarbe (Orange/Gelb) streichen, Auswahl Indigo statt Schwarz.
- **Annahme:** Indigo wirkt nicht „Bank/Behörde“, weil die Flächen hell bleiben und Indigo nur für Knöpfe, Auswahl und Bändchen gebraucht wird.
- **Alternativen:**
  - **Petrol-Türkis** (kühl, ruhig) – *besser, wenn* Indigo neben anderen Apps des Inhabers zu ähnlich wirkt; Bild: Start-A1 in `entwuerfe/bilder/Start-A1.jpg` (petrolfarbene Fläche, älterer Stil).
  - **Schwarz/Monochrom** mit Gold – *besser, wenn* die App noch stiller und „buchartiger“ wirken soll; Bild: Variante F in `entwuerfe/v2/bibel-v2-1.jpg` (schwarze Karte, dort als zu schwer bewertet).
  - Tannengrün („Papier & Tinte“) – nur als kleiner Akzent erlaubt, Bild `entwuerfe/bilder/platz-7.jpg`.
- **Vorbereitet:** `Palette.accent` und `Resources/Assets.xcassets/AccentColor.colorset`; die Markierfarben getrennt in `MarkColor`.

### 1.5 Bezahlmodell: **Lucevia Plus 24,99 €/Jahr oder 3,99 €/Monat, 7 Tage gratis testen, kein Wochenabo**
- **Gratis für immer:** ganze Bibel in allen 8 Übersetzungen, Suche, Tagesvers, Markieren, Lesezeichen, **1 aktiver Leseplan, 5 Notizen, 1 Gebetsanliegen**.
- **Mit Plus:** beliebig viele Pläne gleichzeitig, Notizen ohne Grenze, ganze Gebetsliste mit „erhört“, Notizen als Text teilen/ausgeben.
- **Warum:** Das Leitbild YouVersion ist ganz gratis (Spenden). Deshalb kommt der Preis aus dem bezahlten Umfeld (Preis-Regel Handbuch Teil E): Scroll The Bible
  19,99–39,99 $/Jahr bzw. 3,99–4,99 $/Monat, Bible Chat Lite 19,99 $/Jahr, Premium 39,99–59,99 $. 24,99 € liegt in der unteren Mitte. Der Bibeltext ist nie
  hinter der Bezahlseite (ehrlich; Sperrfehler im SOLL; gemeinfreier Text). Bezahlt wird für Ordnung und Tiefe (viele Pläne, viele Notizen), also für Menschen mit
  festem Lese-Ritual – genau der Moment „zweiter Plan“ aus dem Bedarfsblatt.
- **Annahmen:** Belegstärke dünn (Rangliste: „in DE wenig Nachfrage“). Rückstellregel aus `SOLL.md`: unter 1 % Zahlende nach 3 Monaten → überdenken.
  Die App-Store-Preise müssen in App Store Connect noch angelegt werden (Inhaber).
- **Alternativen:**
  - **Ganz gratis mit freiwilliger Spende** (wie YouVersion) – *besser, wenn* Reichweite und Bewertungen wichtiger sind als Einnahmen.
  - **Einmalkauf** (z. B. 14,99 €, alles frei) – *besser, wenn* die Zielgruppe Abos ablehnt; kirchennahe Nutzer reagieren oft empfindlich auf Abos.
  - **Höherer Preis 29,99–39,99 €/Jahr** (Scroll The Bible) – *besser, wenn* später echte Mehrwerte wie Hörbibel oder Vergleich mehrerer Übersetzungen hinzukommen.
  - **Gratis-Umfang enger/weiter** (z. B. 3 statt 5 Notizen, oder Gebetsliste ganz gratis) – *besser, wenn* die Messung zeigt, dass kaum jemand an die Grenze stößt bzw. viele verärgert sind.
- **Vorbereitet:** Grenzen an einer Stelle (`enum FreeLimits` in `Sources/Models.swift`: `notes = 5`, `activePlans = 1`; Gebete in `DiscoverView.add()`),
  Preise/Testtage in `AppRecipe.config` (`Recipe.swift`). Ein Einmalkauf ist im Kern **nicht** vorbereitet (nur Abos).

### 1.6 Datenweg: **nur auf dem iPhone, kein Konto, kein Netz**
- **Gewählt:** Alles (Markierungen, Notizen, Lesezeichen, Gebete, Pläne, Fortschritt, Fragebogen, Einstellungen) liegt nur auf dem Gerät (SwiftData/UserDefaults).
  Die Bibeltexte sind in der App, die App braucht kein Internet, keine KI, keinen Proxy. Teilen eines Verses nur über das Teilen-Menü von iOS.
- **Warum:** eigener Nutzen nach Apple-Regel 4.3 („stille, private Bibel-App“ gegenüber YouVersion mit Konto, Freunden, öffentlichen Notizen); Inhaber 13.12.:
  kein Teilen über iCloud; Projektregel „Nutzerdaten nur lokal“; Datenschutzseite kann ehrlich sagen „wir erfassen nichts“.
- **Annahme:** Nutzer akzeptieren, dass Einträge beim Gerätewechsel nur über das iPhone-Backup mitkommen.
- **Alternativen:**
  - **Abgleich über die eigene iCloud des Nutzers** (nur eigene Geräte, nicht mit anderen) – *besser, wenn* viele Nutzer iPhone + iPad haben; im Entscheidungsweg 14.12.
    als möglicher 2. Schritt vermerkt. Nicht gebaut.
  - **Konto mit eigenem Server und Webversion** (wie YouVersion) – *besser nur*, wenn Gemeinschaftsfunktionen gewünscht wären; widerspricht dem Kern der App.
- **Vorbereitet:** nichts für Abgleich; „Notizen als Text ausgeben“ (Plus) ist der heutige Weg, Daten mitzunehmen.

### 1.7 Bibeltexte je Sprache: **nur gemeinfreie Übersetzungen, alle in der App**

| Sprache | Gewählt | Warum | Alternative (wann besser) |
|---|---|---|---|
| DE | **Lutherbibel 1912** | bekanntester gemeinfreier deutscher Text, eBible „public domain“ | Elberfelder 1905, Textbibel 1906, Menge 1939 – *besser für* wortgetreues Studium bzw. leichtere Sprache; vor Aufnahme einzeln belegen. Luther 2017/Schlachter 2000 nur mit Verlagslizenz (Geld). |
| EN | **Berean Standard Bible** | modernes Englisch, seit 30.4.2023 CC0 | KJV – in Großbritannien Kronrecht, nur ohne UK-Store; World English Bible – *besser für* noch freiere Lizenz, Name aber geschützt. |
| FR | **Louis Segond 1910** | Standard der gemeinfreien französischen Bibeln | – |
| ES | **Reina-Valera 1909** | gemeinfrei (nicht RVR 1960, die ist geschützt) | RVR 1960 – *besser* für Vertrautheit, nur mit Lizenz. |
| IT | **Riveduta 1927** (Luzzi) | gemeinfrei seit 2019 | – |
| PT | **Almeida Revista e Corrigida 1911** (seit 22.12.2026) | gemeinfrei, bekannteste portugiesische Tradition, vollständig | Bíblia Portuguesa Mundial – *war gewählt*, ist aber maschinell übersetzt (Ps 42,1 „Como as calças de veado“). |
| NL | **Statenvertaling** (Fassung 1888) | klassische NL-Bibel, CrossWire Public Domain | bis 16.12.: englische BSB als Notlösung; Leidse Vertaling 1917 (gemeinfrei, Datei fehlte). |
| PL | **Biblia Gdańska** (Ausgabe 1881) | klassische PL-Bibel, gemeinfrei | bis 16.12.: englische BSB; Uwspółcześniona Biblia Gdańska nur mit Lizenz (© 2018). |

- **Annahme:** Lizenzlage durch eBible-/CrossWire-Metadaten belegt; die CrossWire- und eBible-Lizenzseiten selbst konnten nicht direkt gelesen werden (gesperrt).
  Prüfsummen in `LIZENZ.md`. Keine Aussage „theologisch geprüft“; Druckfehler der Vorlagen bleiben möglich.
- **Vorbereitet:** Weitere Texte = Datei in `Resources/Bibel/` + ein Fall in `enum Translation` (`Sources/Bible.swift`); Umwandlung `werkzeuge/bibel_umwandeln.py`.
  Voreinstellung folgt der App-Sprache, jede Übersetzung ist in jeder Sprache wählbar (Einstellungen → Übersetzung).

---

## Teil 2 · Je Bildschirm

### 2.1 Heute (Startseite)

![Heute, gebaut](../../docs/screenshots/BibelGlaube-3-heute.jpg)

Gewählt: **„Das offene Tagesblatt“** (Astra-Entwurf X, v2-Variante A) mit dem Kopf „große Tageszahl“ aus dem Kalenderblatt.
Hinweis zum Foto: Auf dem bisherigen Foto verdeckt die Meldung „Neues Abzeichen“ die große Tageszahl. **Erledigt 17.12.:** Im Foto-Modus (`-seedDemo YES`)
werden Abzeichen still freigeschaltet, ohne Meldung (`Achievements.evaluate` in `BibelGlaubeApp.swift`); im normalen Betrieb unverändert. Sichtbar ab dem nächsten Foto-Lauf.

- **Nutzerziel:** App öffnen und ohne Tippen sehen, was heute dran ist: Tagesvers und heutiger Plan-Tag; mit einem Tipp lesen.
- **Warum:**
  - Leitbild YouVersion: Startseite mit Vers des Tages und aktiven Plänen – vertraut; Schwäche laut AppleVis-Bewertung „unübersichtlich“ (Freunde, Videos,
    Beiträge). Lucevia zeigt nur Vers → Plan → ein Knopf.
  - SOLL Vorsprung V2: Tagesvers und Plan-Tag ohne Tippen, Plan-Tag in 2 Tipps (Kapitel abhaken direkt auf Heute).
  - Blindtest v2: Platz 1 mit 4,25 knapp vor Kalenderblatt 4,20; besteht alle drei Blindfragen. Die Buchrücken-Stufen sind ein eigenes Bild statt
    Fortschrittsring (Ring = „KI-Standard“).
  - Apple-Regel 4.3: kein Feed, kein Konto – sichtbar anderer Nutzen als YouVersion.
- **Annahmen:** Die meisten haben genau einen aktiven Plan; die Serie (Tage in Folge) soll leise bleiben (keine Flamme als Druckmittel).
- **Alternativen** (Bild: alle sechs Varianten) ![Heute: Varianten A–F](entwuerfe/v2/bibel-v2-1.jpg)
  - **D Kalenderblatt** (4,20; Platz 1 der Abstimmung 14.12.) – *besser, wenn* der Tag als „Abreißblatt“ mit Serie oben rechts und den Kapiteln als Haken-Liste
    im Vordergrund stehen soll (für sehr regelmäßige Leser).
  - **C Tageslauf wie ein Stundenbuch** (3,80) – *besser, wenn* Gebet und Abendlektüre so wichtig sind wie der Morgen; braucht aber die Drei-Plätze-Leiste.
  - **E Andachtsbuch** (4,05, bis 14.12. gebaut) – *besser, wenn* Weiterlesen, Serie und Gebet als gleichwertige Zeilen gewünscht sind; wirkte im Test eher „KI-Standard“.
  - Nicht empfohlen: B (volle Indigo-Fläche, oranger Reiter), F (schwarze Karte, Reiter oben).
- **Vorbereitet:** Kalenderblatt-Teile stecken schon im gebauten Bildschirm (große Tageszahl, abhakbare Kapitel über `PlanEnrollment.doneParts`).
  Die Komponenten `WeekStrip` und `StreakBadge` aus früheren Fassungen liegen ungenutzt in `Views/Components.swift`. Keine Umschaltung im Code; die Varianten
  liegen als HTML in `entwuerfe/frage-entwuerfe.json` bzw. Erzeuger `werkzeuge/gen_v2_bilder.py`.

### 2.2 Lesen (Kapitel, Vers markieren)

![Lesen, gebaut](../../docs/screenshots/BibelGlaube-4-lesen.jpg)

Gewählt: **„Leiste im Text“** (v2-Variante B). Das Foto zeigt das Kapitel ohne gewählten Vers; die Leiste öffnet sich beim Antippen eines Verses direkt darunter.
Dunkel-Foto `9-lesen-dunkel` ist in `screenshots.txt` vorgesehen, aber noch nicht erzeugt.

- **Nutzerziel:** ruhig lesen, Vers in 2 Tipps markieren, Notiz/Lesezeichen/Kopieren/Teilen, Kapitel wechseln.
- **Warum:**
  - Leitbild: Kopf mit Buch/Kapitel und Übersetzung, „Aa“ für Schrift, Wischen/Pfeile – übernommen, weil vertraut (Tipps wie YouVersion: Vers 1, Farbe 2).
  - Unterschied zum Leitbild: Werkzeuge erscheinen **im Text unter dem Vers** statt als Leiste unten; der Text bleibt sichtbar. Die Leiste unten wurde im
    Blindtest v2 als „YouVersion-Kopie“ gewertet (Variante C).
  - Blindtest v2: Platz 1 mit 4,50; Abstimmung 14.12.: Claude + Astra einig (mit Bedingungen).
  - Lesbarkeit über 50: Literata, Standardgröße 18 pt, Menüleiste beim Lesen ausgeblendet.
- **Annahmen:** Die meisten markieren selten mehrere Verse auf einmal; sehr große Schrift wird genutzt (deshalb senkrechte Werkzeugliste).
- **Alternativen** ![Lesen: Varianten A–F](entwuerfe/v2/bibel-v2-2.jpg)
  - **F Die Randglosse** (Astra X, 4,35) – *besser, wenn* Notizen beim Lesen dauerhaft sichtbar sein sollen (Studium, iPad, große Bildschirme).
  - **A Vers-Karte** (4,35) – *besser für* sehr große Schrift und unsichere Nutzer: der gewählte Vers groß, Farben und Aktionen als beschriftete Liste.
  - **E Randspalte** (3,85) – *besser, wenn* Vers-für-Vers-Studium wichtiger ist als Lesefluss.
- **Vorbereitet:** Bei Bedienungshilfe-Schriftgrößen stellt der Code die Werkzeuge schon untereinander (`AnyLayout` in `Views/ReaderView.swift`, aus der Vers-Karte
  übernommen). Randglosse/Randspalte nur als Entwurf (Bild + HTML).

### 2.3 Stelle wählen (Buch und Kapitel)

Foto fehlt noch; Einträge `10-stelle-waehlen` und `10-stelle-waehlen-grosse-schrift` stehen seit 17.12. in `screenshots.txt` (Startargument `-showPicker YES`).

Gewählt: **„Zwei Spalten“** (v2-Variante B) + Eingabefeld „Joh 3,16“ + „Zuletzt gelesen“.

- **Nutzerziel:** jede Stelle in höchstens 3 Tipps oder durch Eintippen erreichen.
- **Warum:** Bücher links und Kapitel rechts gleichzeitig, ohne Auf- und Zuklappen (YouVersion klappt ein Buch in einer langen Liste auf); Blindtest v2 Platz 1 (4,50),
  Abstimmung 14.12. einig; Bedingung „Eingabefeld“ aus der Variante „Stelle eintippen“ gebaut (`RefParser` versteht Mt, Mk, Lk, Apg, Offb, 1Mo …, mit Test).
- **Annahmen:** Nutzer kennen die Buchreihenfolge grob. Der Parser versteht deutsche und englische Namen, den Namen in der gewählten App-Sprache (Anfang genügt)
  und deutsche/englische Kurzformen. **Erledigt 17.12.:** In FR/ES/IT/PT/NL/PL genügt der eindeutige Anfang des Buchnamens der gewählten Sprache
  („Jean 3,16“, „Juan 3:16“, „Giov 3“; ohne Akzente, Groß/Klein egal); mehrdeutige Anfänge („Je“ = Jérémie/Jean) gelten als nicht gefunden (Test).
  Übliche Kürzel, die kein Namensanfang sind (z. B. italienisch „Gv“), werden noch nicht erkannt (offen).
- **Alternativen** ![Stelle wählen: Varianten A–F](entwuerfe/v2/bibel-v2-3.jpg)
  - **C Astra Y „Die Stellenwahl“** (4,45) – *besser bei* sehr großer Schrift und den 150 Psalmen (eigenes Zahlenfeld für Kapitel).
  - **E Astra X „Das Doppelregister“** (4,05) – *besser, wenn* Altes und Neues Testament deutlich getrennt sein sollen (Register wie in einer gedruckten Bibel).
  - **D Stelle eintippen** (3,85) – *besser für* geübte Leser, die Stellen aus der Predigt eintippen (Teil davon ist gebaut).
- **Vorbereitet:** Eingabefeld und „Zuletzt gelesen“ gebaut (`Views/PickerViews.swift`). **Erledigt 17.12.:** Bei sehr großer Schrift (Bedienungshilfe-Größen)
  eine Spalte: erst die Bücher, nach dem Tipp auf ein Buch dessen Kapitel mit „Alle Bücher“ zurück (Bedingung der Abstimmung).

### 2.4 Menüleiste

Sichtbar auf den Fotos von Heute, Pläne und Ich (oben).

Gewählt: **„Lesebändchen“** mit fünf Plätzen **Heute · Bibel · Pläne · Entdecken · Ich** und Zeile **„Weiterlesen“** darüber (v2-Variante A).

- **Nutzerziel:** jederzeit mit einem Tipp dort weiterlesen, wo man war; die fünf Bereiche finden.
- **Warum:** Das Band über dem aktiven Platz ist ein echtes Bild (Lesebändchen einer Bibel) und eines der zwei Markenzeichen; „Weiterlesen“ erfüllt die
  Hauptaufgabe mit einem Tipp. Blindtest v2: höchste Punktzahl aller Bildschirme (4,70); Abstimmung 14.12. einig. Fünf Plätze = Pflicht 1 im SOLL und vertraut
  aus YouVersion (Home · Bible · Plans · Discover · More), aber mit eigenen Namen und eigenem Platz „Ich“.
- **Annahmen / Restrisiko:** Der Prüfer warnte: fünf Plätze mit fast denselben Namen wie YouVersion sind ein **struktureller** Kopie-Hinweis; er empfahl vier Plätze
  („Entdecken“ in Bibel-Suche und Pläne auflösen). Bewusst bei fünf geblieben, weil Entdecken Suche, Verse nach Thema und Gebetsliste bündelt und SOLL Pflicht 1
  fünf nennt.
- **Alternativen** ![Menüleiste: Varianten A–F](entwuerfe/v2/bibel-v2-4.jpg)
  - **Lesebändchen mit vier Plätzen** (Heute · Bibel · Pläne · Ich; nur als Empfehlung im Text, kein eigenes Bild) – *besser, wenn* Apple oder Niels die Nähe zu
    YouVersion stört.
  - **E Astra X „Das Themenregister“** (4,40) – *besser, wenn* Themen (Trost, Hoffnung …) zentraler Einstieg werden sollen.
  - **B Drei Plätze mit Lesen-Knopf** (3,95) – *besser für* Einsteiger, die fast nur lesen; Pläne und Entdecken wandern dann in die anderen Seiten.
  - Nicht empfohlen: D (bisherige fünf Plätze mit Strich = YouVersion-Optik), C (Seitenmenü), F (orange Pille).
- **Vorbereitet:** Plätze sind eine Liste in `Views/RootView.swift` (`TabItem`); ein Platz weniger ist eine Zeile, aber die Inhalte von „Entdecken“
  (`Views/DiscoverView.swift`: Suche, Themen, Gebetsliste) müssten dann in Bibel/Pläne/Ich umziehen. Eigene Leiste statt Kern-`TabShell`, weil diese immer einen Kamera-Knopf hat.

### 2.5 Pläne

![Pläne, gebaut](../../docs/screenshots/BibelGlaube-5-plaene.jpg)

Gewählt: **„Kalender je Plan“** (v2-Variante D) mit Karte „Heute lesen“ und ruhigem Rückstand („Plan verschieben“ / „Nachlesen“).

- **Nutzerziel:** sehen, was heute fällig ist, den Tag mit einem Tipp starten, ohne Schuldgefühl aufholen, neue Pläne nach Länge/Thema finden.
- **Warum:** Leitbild: Tage abhaken, „Catch Me Up“ (Aufholen) versteckt im Menü – bei Lucevia sichtbar und ruhig. Tagesraster zeigt Fortschritt ohne Prozent-Druck;
  ein Hauptknopf „Tag 41 lesen“. Blindtest v2: Platz 1 der bestehenden Varianten (4,40; C hatte mehr Punkte, fiel aber wegen Orange durch). 11 eigene Pläne
  (5 Tage Einstieg bis Bibel in einem Jahr), keine fremden Andachten.
- **Annahmen:** Lange Pläne zeigen einen 30-Tage-Ausschnitt; wer mehrere Pläne hat (Plus), wechselt oben über Knöpfe.
- **Alternativen** ![Pläne: Varianten A–F](entwuerfe/v2/bibel-v2-5.jpg)
  - **C Astra Y „Der aufgefaltete Plan“** (4,45, ohne Orange) – *besser, wenn* die Tagesliste mit Kapiteln wichtiger ist als der Kalender; Prüfer empfahl sie als
    Ansicht beim Antippen eines Plans.
  - **E Astra X „Die Leseordnung“** (4,25) – *besser für* Nutzer mit mehreren gleichzeitigen Plänen (alles in einer Liste).
  - **F Heute fällig** (4,20, Platz 1 am 14.12., bis 16.12. gebaut) – *besser, wenn* nur „was ist heute dran“ zählt und der Kalender als zu technisch empfunden wird.
- **Vorbereitet:** Logik für „Heute fällig“ (`PlanProgress.isDue`, `PlanLength`) und Kalender (`PlanCalendar`) liegt beide in `Sources/Plans.swift` mit Tests;
  die Karte „Heute lesen“ aus F ist im gebauten Bildschirm enthalten. Keine Umschaltung, Rückbau auf F wäre eine Ansicht.

### 2.6 Tag geschafft

Foto fehlt noch; Eintrag `11-tag-geschafft` steht seit 17.12. in `screenshots.txt` (Startargument `-showDayDone YES`).

Gewählt: **„Die fünfte Pfeife“** (Astra-Entwurf X, v2-Variante D): Schlagzeile, wachsende Buchrücken mit Haken, „n von m Tagen gelesen · noch k Tage“, Vers in
Literata, Serie klein mit „seit dem …“, „Für morgen“, Erinnerung, Notiz freiwillig hinter „Gedanken notieren“, Hauptknopf „Fertig“.

- **Nutzerziel:** kurz Freude über den geschafften Tag, Ausblick auf morgen, ohne Druck wieder raus.
- **Warum:** Blindtest v2 höchste Einzelwertung 4,80; Buchrücken = Markenzeichen wie auf Heute. Leitbild feiert mit großem Haken und Teilen mit Freunden –
  bewusst nicht übernommen (privat, kein Druck). Abstimmung 14.12.: kein Stempel, Serie klein, Notiz freiwillig.
- **Annahmen:** Eine Erinnerung für morgen wird gern angenommen, ist aber aus.
- **Alternativen** ![Tag geschafft: Varianten A–F](entwuerfe/v2/bibel-v2-6.jpg)
  - **A Pilgerweg** (4,70) – *besser, wenn* die ganze Strecke (z. B. 30 Stationen) als Weg wichtiger ist als der heutige Tag; passt wörtlich zu „Lucevia“ (Weg).
  - **F Stiller Abschluss** (4,35; Abstimmung 14.12. Platz 1, bis 16.12. gebaut) – *besser für* sehr stille Leser: Vers zum Mitnehmen und eigener Gedanke statt Zahlen.
  - **C Astra Y „Die Lesespur“** (4,40, fiel wegen voller Indigo-Fläche durch) – *besser*, wenn eine kräftigere Feier gewünscht ist.
- **Vorbereitet:** Der Notiz-Teil aus „Stiller Abschluss“ ist im gebauten Bildschirm (`DayDoneView` in `Views/PlansView.swift`, „Gedanken notieren“, Gratis-Grenze).
  Pilgerweg nur als Entwurf.

### 2.7 Ich (Profil)

![Ich, gebaut](../../docs/screenshots/BibelGlaube-7-ich.jpg)

Gewählt: **„Suchen und nach Buch“** (v2-Variante E): Suche über Notizen und Markierungen, Ordnung nach Buch/Datum/Farbe, feste Zugänge Lesezeichen, Gebete,
Abzeichen, Einstellungen, Über die Texte; Satz „Gespeichert nur auf diesem iPhone · ohne Konto“.

- **Nutzerziel:** alte Notizen und Markierungen in höchstens 2 Tipps wiederfinden; Einstellungen und Herkunft der Texte.
- **Warum:** behebt die belegte Schwäche des Leitbilds („alte Notizen schwer wiederzufinden“, App-Store-Bewertung) = Vorsprung V3. Blindtest v2 Platz 1 (4,50),
  Abstimmung 14.12. einig. Kein Profilbild, keine Freunde (privat, Apple 4.3).
- **Annahmen:** Ordnung nach Bibelbuch ist für Bibelleser natürlicher als nach Datum.
- Auf dem Foto sichtbare Kleinigkeiten: „1 Einträge“ und gewählter Knopf „Nach Buch“ schwarz statt Indigo. **Erledigt 17.12.:** eigene Einzahl-Texte für 1
  (Einträge, Tage in Folge, Verse, Treffer, Anliegen, offene Tage; alle 8 Sprachen), gewählte Auswahlknöpfe in Indigo.
- **Alternativen** ![Ich: Varianten A–F](entwuerfe/v2/bibel-v2-7.jpg)
  - **A Mein Weg** (4,35) – *besser, wenn* Nutzer ihr geistliches Tagebuch nach Zeit lesen wollen (eigenständigster Entwurf).
  - **D Astra X „Das private Archiv“** (4,35) – *besser für* sehr viele Notizen (Archiv mit Rubriken).
  - **B Zahlen und Sammlung** (4,40, bis 14.12. gebaut; im Test „Standard-Einstellungsliste“) – *besser, wenn* Zahlen (Tage, Notizen) motivieren sollen.
- **Vorbereitet:** Umschalter „Nach Buch · Nach Datum · Nach Farbe“ ist gebaut (`Grouping` in `Views/ProfileView.swift`); „Nach Datum“ ist die einfache Form von „Mein Weg“.

### 2.8 Einstellungen und Sprache

Foto fehlt noch; Eintrag `12-einstellungen-sprache` steht seit 17.12. in `screenshots.txt` (Startargument `-showSettings YES`).

Gewählt: eigene Seite **Ich → Einstellungen** mit Sprache („Wie das iPhone“ + Deutsch, English, Français, Español, Italiano, Português, Nederlands, Polski; sofort
wirksam), Übersetzung, Schriftgröße, Erinnerung mit Uhrzeit, Aussehen (System/Hell/Dunkel), Markierungen, Notizen, Notizen ausgeben (Plus); darunter die
Kern-Blöcke Abo, Datenschutz, Hilfe, Rechtliches (`CoreSettingsView`).

- **Nutzerziel:** Sprache und Bibel unabhängig wählen (z. B. App deutsch, Text Statenvertaling), Schrift und Erinnerung einstellen.
- **Warum:** Auftrag Inhaber 14.12. „Sprachauswahl in der App, sofort wirksam“; YouVersion hat Einstellungen unter „More“ – bei Lucevia unter „Ich“, damit das
  Profil selbst ruhig bleibt (Abstimmung 14.12.).
- **Annahmen:** Die Bibelübersetzung folgt beim ersten Start der Sprache, danach nur noch der eigenen Wahl.
- **Alternativen** (keine v2-Entwürfe für diese Seite):
  - **Sprache als erste Frage im Fragebogen** – *besser, wenn* viele Nutzer ein iPhone in anderer Sprache haben; Beispiel aus einer anderen App des Projekts:
    ![Sprachwahl im Fragebogen (Briefklar)](../../docs/screenshots/Briefklar-1-sprache.jpg)
  - **Nur die Sprache des iPhones** (Apples Einstellung je App) – *besser, wenn* die Seite kürzer sein soll; nicht gewählt, weil der Inhaber eine Auswahl in der App wollte.
  - **Einstellungen direkt auf „Ich“** (Profil-B1, älterer Stil) – *besser, wenn* Nutzer Einstellungen ohne Zwischenseite wollen: ![Profil-B1](entwuerfe/bilder/Profil-B1.jpg)
- **Vorbereitet:** Sprachlogik `Sources/L10n.swift` (`AppLang`), Texte für alle 8 Sprachen aus `werkzeuge/texte.py` + `werkzeuge/sprachen/*.json`.

### 2.9 Bezahlseite

Foto fehlt (`8-bezahlseite` in `screenshots.txt`, aber noch nicht erzeugt).

Gewählt: Kern-Variante **`calm`**: ruhig wie eine Apple-Seite, Titel „Lucevia Plus“, Satz „Die ganze Bibel bleibt immer gratis …“, fünf Zeilen mit Gratis-/Plus-Wert
(Bibel ✓/✓, Pläne 1/∞, Notizen 5/∞, Gebetsliste, Ausgabe), Tag der ersten Abbuchung und „was gratis bleibt“ über den Abos, Schließen gut sichtbar.

- **Nutzerziel:** in Ruhe verstehen, was Plus bringt und was gratis bleibt; nichts versehentlich kaufen.
- **Warum:** Projektregel „ehrliche Bezahlseite“; Sperrfehler im SOLL „Bibeltext hinter der Bezahlseite“; Apple-Regeln 3.1.2 (Abo-Bedingungen, Preis, Laufzeit klar)
  und 5.6 (keine Druckmittel). Erscheint erst, wenn eine Gratis-Grenze erreicht wird (Einstieg `planThenMain`), nicht beim ersten Start – passt zu einer
  Bibel-App, deren Leitbild ganz gratis ist.
- **Annahmen:** Weniger Abschlüsse als eine laute Bezahlseite, aber weniger Ärger und bessere Bewertungen.
- **Alternativen** (Kern-Varianten, Bilder aus anderen Apps des Projekts mit deren Farben):
  - **`timeline`** – Zeitleiste für den 7-Tage-Test (Tag 1, Tag 5 Erinnerung, Tag 7 Abbuchung) – *besser, wenn* viele den Test abbrechen aus Sorge vor der Abbuchung:
    ![timeline (Bauchgefühl)](../../docs/screenshots/Bauchgefuehl-8-bezahlseite.jpg)
  - **`comparison`** – Tabelle Gratis gegen Plus – *besser, wenn* Nutzer den Unterschied nicht verstehen:
    ![comparison (Entdeckerfuchs)](../../docs/screenshots/Entdeckerfuchs-8-bezahlseite.jpg)
  - **`spotlight`** – farbiger Kopf, Vorteile als Kacheln – *besser* für jüngere Zielgruppen; für Lucevia zu laut:
    ![spotlight (Farbsaison)](../../docs/screenshots/Farbsaison-7-bezahlseite.jpg)
- **Vorbereitet:** Wechsel ist **eine Zeile** in `Sources/Recipe.swift` (`paywall: .calm` → `.timeline`/`.comparison`/`.spotlight`); Inhalte in `AppRecipe.paywall`.

### 2.10 Fragebogen (erster Start)

Foto fehlt (`1-fragebogen`, `1-fragebogen-auswahl`, `2-erster-plan` in `screenshots.txt`, aber noch nicht erzeugt).

Gewählt: Kern-Fragebogen mit **Fortschritt als Segmente** und **Antworten als breite Zeilen**: Begrüßung („Jeden Tag ein Stück Bibel“, drei Sätze), „Wie gut kennst
du die Bibel?“, „Wie viel Zeit hast du am Tag?“, „Wann möchtest du lesen?“ (Erinnerung) → **erster Plan** als Vorschlag (z. B. Einsteiger → „Erste Schritte“,
20 Minuten → Neues Testament in 90 Tagen, regelmäßig → Evangelien in 40 Tagen, sonst Psalmen in 30 Tagen) → Hauptbereich.

- **Nutzerziel:** in unter einer Minute zu einem passenden ersten Plan und einer Erinnerung kommen.
- **Warum:** YouVersion startet ohne persönliche Einrichtung und mit Konto-Wunsch; Lucevia fragt nur drei Dinge, braucht kein Konto, und der Vorschlag macht den
  ersten Tag sofort machbar. Zeilen statt Kacheln wegen langer Antworten in 8 Sprachen und großer Schrift. Keine Bezahlseite im Fragebogen (ehrlich, Apple 5.6).
- **Annahmen:** Drei Fragen sind genug; die Erinnerungszeit (7:00 / 12:30 / 20:30) wird später angepasst.
- **Alternativen** (Kern-Varianten, Bilder aus anderen Apps):
  - **Balken + Kacheln** (`bar`, `tiles`) – *besser* bei kurzen Antworten mit Symbol, wirkt verspielter: ![Kacheln (Entdeckerfuchs)](../../docs/screenshots/Entdeckerfuchs-1-fragebogen-alter.jpg)
  - **Zähler + Zeilen** (`counter`, `rows`) – *besser*, wenn „Frage 2 von 4“ als Zahl beruhigender wirkt: ![Zähler (Fangbuch)](../../docs/screenshots/Fangbuch-1-fragebogen-region.jpg)
  - **Ohne Fragebogen**, gleich auf „Heute“ mit Psalmen-Plan – *besser*, wenn Messungen zeigen, dass viele im Fragebogen abbrechen. Nicht vorbereitet.
- **Vorbereitet:** Fortschritt und Antwortform sind je eine Zeile in `Sources/Recipe.swift` (`onboardingProgress`, `onboardingOptions`); Fragen und Plan-Vorschlag
  in `AppRecipe.questions` / `suggestedPlan`.

---

## Übersicht

| Bildschirm | Gewählt | Foto gebaut | Alternativen mit Bild | Im Code umschaltbar |
|---|---|---|---|---|
| Heute | Offenes Tagesblatt | ja | D, C, E (v2-1) | nein |
| Lesen | Leiste im Text | ja | F, A, E (v2-2) | teilweise (Liste bei großer Schrift) |
| Stelle wählen | Zwei Spalten + Eingabe | **fehlt** (Eintrag da) | C, E, D (v2-3) | eine Spalte bei sehr großer Schrift |
| Menüleiste | Lesebändchen, 5 Plätze | ja (in anderen Fotos) | E, B (v2-4); 4 Plätze nur Text | Liste `TabItem` |
| Pläne | Kalender je Plan | ja | C, E, F (v2-5) | Logik beider Fassungen da |
| Tag geschafft | Die fünfte Pfeife | **fehlt** (Eintrag da) | A, F, C (v2-6) | nein |
| Ich | Suchen und nach Buch | ja | A, D, B (v2-7) | Ordnung Buch/Datum/Farbe |
| Einstellungen/Sprache | eigene Seite unter Ich | **fehlt** (Eintrag da) | Briefklar-Sprachwahl, Profil-B1 | nein |
| Bezahlseite | calm | **fehlt** | timeline, comparison, spotlight (andere Apps) | **ja, eine Zeile** |
| Fragebogen | Segmente + Zeilen | **fehlt** | bar+tiles, counter (andere Apps) | **ja, eine Zeile** |

Fehlende Fotos: Stelle wählen, Tag geschafft, Einstellungen/Sprache, Bezahlseite, Fragebogen, Lesen dunkel. Nächster Foto-Lauf: `screenshots.yml` auf
`claude/bibel-lauf`; die Einträge für Stellenwahl (auch mit größter Schrift), Tag geschafft und Einstellungen stehen seit 17.12. in `screenshots.txt`
(Startargumente `-showPicker`, `-showDayDone`, `-showSettings`, nur zusammen mit `-seedDemo YES` wirksam, nur Deutsch).
