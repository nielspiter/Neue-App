# FotoSaldo – Begründung je Seite, mit Alternativen

Stand 18.12.2026 · App-Ordner `Apps/Lichtung` (interner Name) · Projekt „speicher“ · Regel: `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8–11 (Zweig `cznay1`).
Entscheidungsweg mit Datum: `koordination/entscheidungen/speicher.md` (Zweig `cznay1`).

**Worum es hier geht:** Jede offene Frage wurde selbst entschieden, wie es die Regel verlangt. Hier steht für die ganze App und für jeden
Bildschirm, **was** gewählt ist, **warum**, welche **Annahmen** darin stecken, welche **Alternativen** es gab und was davon schon
**vorbereitet** ist. Wenn Sie etwas anders haben möchten, genügt ein Satz („beim Start lieber die Variante mit dem Ring“). Dann wird umgebaut.

**So lesen Sie die Bilder:**
- `docs/screenshots/Lichtung-…jpg` sind **echte Bildschirmfotos** der gebauten App (mit Beispieldaten, ohne echte Fotos).
- `entwuerfe/v2/claude/<nr>c1/c2-…jpg` sind die zwei Claude-Entwürfe je Bildschirm im heutigen hellen Stil (15.12.).
- `entwuerfe/v2/astra/<nr>a/b-…jpg` sind die zwei Astra-Entwürfe je Bildschirm, im selben Stil nachgezeichnet, damit die Bewertung blind war.
- `entwuerfe/alt/bilder/` ist die erste Runde (14.12., alter Stil „Kontaktbogen“, nur noch Aufbau-Ideen) mit der Nachzeichnung des Marktführers Cleanup.
- Bewertung: blinder Claude-Prüfer auf Tafeln mit zufälligen Buchstaben (`entwuerfe/v2/tafeln/`, Schlüssel `entwuerfe/v2/schluessel.json`),
  Punkte von 10. Astra (zweite KI) konnte ab 15.12. nicht mehr antworten (Guthaben leer); laut Inhaber 17.12. spielt das keine Rolle,
  darum gilt das Claude-Ergebnis als Platz 1.

**Blindprüfung der echten Bildschirmfotos (DESIGN_STANDARD Nr. 4), Runde 1 am 18.12.2026:** Ein unabhängiger Claude-Prüfer ohne
Vorwissen gab **6 von 10**: (a) leicht und hochwertig: noch nein, (b) eher KI-Standard, weil die Akzentfarbe nahe am iOS-Systemblau liegt und
der runde Mittelknopf der Leiste ein Allerwelts-Muster ist, (c) ähnelt keiner unserer Apps. Konkrete Fehler, die er fand, sind behoben:
Löschknopf lag hinter der Menüleiste (Abgelaufen, Serie, Videos), „Weg-Stapel löschen“ brach um, Menü-Symbole „Lineal“/„Kreis“,
schwere schwarze Balken. Nicht übernommen: grüne Akzentfarbe (Grün als Grundton widerspricht dem Projektstandard; Azur ist im
Stilregister für FotoSaldo eingetragen) und Mittelknopf entfernen (gehört zur Kern-Leiste `.dock`, die neue Apps nicht ändern).
Die Bezahlseite (verdeckter Erinnerungstext, große Schrift) gehört zum gemeinsamen Kern; als Wunsch an den Kern in `APP.md` notiert.

**Runde 2 am 18.12.2026 (neue Fotos nach den Korrekturen, neuer Prüfer ohne Vorwissen): 7 von 10**, (a) leicht und hochwertig: **ja**
(„Startseite und Bilanz kommen nah an Cal AI heran“), (b) noch „eher KI-Standard“ bei Fragebogen, Profil und Menüleiste, (c) keine Fehler
mehr mit verdeckten Knöpfen; verbleibend Kleinigkeiten (abgeschnittene Kopfzeilen in den winzigen Beispiel-Screenshots, kaum lesbarer
gesperrter Löschknopf – behoben: gesperrt jetzt grau mit lesbarer Schrift). Nach der Regel (bis 3 Runden, dann Platz 1) gilt diese Fassung.
**Nächste sinnvolle Schritte, falls Sie mehr Eigenständigkeit wollen:** eigene Illustration statt System-Symbol im Fragebogen, eigene
Menü-Symbole (Waage-Motiv), Akzent Kobalt statt Azur (siehe A3).

---

## Teil A: Die ganze App

### A1. Name: **FotoSaldo**
**Gewählt:** FotoSaldo, Untertitel DE „Fotos ausmisten, Platz sparen“.
**Warum:** Blinde Wahl aus 15 Namen (Claude + Astra): FotoSaldo **32 Punkte** vor FotoRondo 30 und Kadruno 29 (`marke/abstimmung-name.md`).
Die Idee „Saldo“ trägt die ganze App: Jeder Fund ist eine Buchung mit Grund und Megabyte, oben steht der Saldo, nach dem Löschen kommt ein Auszug.
Der erste Arbeitsname „Lichtung“ fiel durch, weil er nur auf Deutsch verständlich ist (Regel: ein Name für alle 8 Sprachen).
**Annahmen:** Name im App Store und als Marke frei (hier nicht prüfbar, steht in `FUER_NIELS_AM_ENDE.md`). „Saldo“ klingt in IT/PT nach
Ausverkauf; der Untertitel klärt das.
**Alternativen:** FotoRondo (30, besser, falls „Saldo“ zu sehr nach Bank klingt), Kadruno (29, eigenständigste Marke, aber schwer zu
schreiben), Fewer (29, kurz, englisch, schwer schützbar).
**Vorbereitet:** Name steht nur im Anzeigenamen (`project.yml`), `Recipe.swift` und den Texten (8 Sprachen). Wechsel ca. 2 Stunden.

### A2. App-Symbol: **„Waage“**
![App-Symbol](Resources/Assets.xcassets/AppIcon.appiconset/icon.png)
**Gewählt:** Weißer Grund, Azur-Waagebalken, links ein großes Foto, rechts drei kleine Screenshot-Kacheln, schwarzer Drehpunkt.
**Warum:** Blinder Prüfer: Waage **27 von 40** vor „Minus-Karte“ 25, „Säulen“ 19, „Auszug“ 18 (`marke/symbole-fotosaldo/bewertung-runde1-claude.md`).
Nur die Waage zeigt die Saldo-Idee (Fotos gegen Speicher abwägen) und ist klein noch lesbar. Kein Besen, kein Blitz, keine Rakete wie bei den Cleanern.
**Alternativen:** `marke/symbole-fotosaldo/C3-minus.png` (klein am klarsten, wirkt aber wie eine Bank-App), `C1-auszug.png`, `C4-saeulen.png`.
**Vorbereitet:** Alle vier als SVG/PNG; Symbol wird mit `scripts/make_icon.py` aus `icon_motif.py` erzeugt (Wechsel 15 Minuten).

### A3. Grundstil: **„Saldo Karten“**, Akzent **Azur #1D7CF2**
**Gewählt:** Kühles Hellgrau #F6F7F9, weiße Karten mit feinem Schatten, Systemschrift SF Pro, große Zahlen leicht, eine Akzentfarbe Azur
(Tönung #EAF3FE), Knöpfe in Pillenform, Haupthandlung schwarz. Dunkelmodus echtes Dunkel #0B0B0F.
**Warum:** Projektstandard Design (Inhaber 14.12.: „leicht wie Cal AI“). Blinde Tafel Grundstile: G1 Saldo Karten **8/10**, G3 Tönung 7, G2 Weiß 6,5,
Astras „Prüfrand“ 3 („Retro/Stempel“). Azur ist im Stilregister frei und hebt sich von den roten/violetten Cleaner-Apps ab.
**Alternativen:** `entwuerfe/v2/claude/stil-G2.jpg` (reines Weiß ohne Karten – besser, wenn es noch ruhiger sein soll), `stil-G3.jpg`
(Flächen in Azur-Tönung – besser, wenn die Marke stärker auffallen soll). Erster Stil „Kontaktbogen“ (Rot auf Papiergrau) in `entwuerfe/alt/`.
**Untervarianten Akzentfarbe** (falls Azur zu sehr nach iOS-Systemblau wirkt, Hinweis der Blindprüfung): Kobalt #2F4BE0 (tiefer, eigenständiger),
Petrol #0E7C86 (ruhig, deutlich weg vom Systemblau), Schwarz/Monochrom mit Azur nur für Auswahl. Jeweils frei im Stilregister prüfen.
**Vorbereitet:** Alle Farben, Radien und Schriftrollen stehen nur in `Sources/Style/Style.swift` (`LStyle`, `LFont`) und eine Zeile in `Recipe.swift`;
ein Farbwechsel dauert 10 Minuten plus neue Bildschirmfotos.

### A4. Bezahlmodell
**Gewählt:** Durchsicht, Begründungen, Megabyte und Bilanz **immer gratis**; Löschen **150 Bilder im Monat gratis**. Danach FotoSaldo Voll:
19,99 €/Jahr (7 Tage gratis) oder 2,99 €/Monat. **Kein Wochenabo**, kein Bezahlblatt beim Start.
**Warum:** Bei Cleanup und Co. beklagen 30 % der Bewertungen die Probezeit-Falle und 28 % die Bezahlsperre (500 Bewertungen ausgewertet,
`LEITBILD-RECHERCHE.md`); Messlatte Nr. 23 (zwei Abos, kein Wochenabo). 150 reichen für einen ehrlichen ersten Durchgang.
**Alternativen:** Einmalkauf 34,99 € (besser für Leute, die kein Abo wollen; der Kern kann noch keinen Einmalkauf), Gratis-Grenze 50 oder 300.
**Vorbereitet:** Grenze ist eine Zahl in `Sources/Engine/FreeAllowance.swift`; Preise in `Recipe.swift`.

### A5. Datenweg
**Gewählt:** Alles läuft auf dem iPhone (Apple-Fotos-Zugriff + Bilderkennung von Apple auf dem Gerät). FotoSaldo lädt **keine** Fotos hoch,
kein Server, kein Konto. Gelöscht wird nur über die iOS-Rückfrage; Bilder liegen danach 30 Tage in „Zuletzt gelöscht“.
**Warum:** Regel „Daten verlassen das Handy nur, wenn es die Kernfunktion braucht“ (Inhaber 14.12.); Aufräumen braucht keinen Server.
Ehrlicher Satz „lädt nichts hoch“ statt „nichts verlässt das iPhone“, weil iCloud-Fotos selbst synchronisieren (Hinweis Astra).
**Alternative:** KI im Internet für „bestes Bild“ – verworfen (Datenschutz, Kosten, kein Mehrwert gegenüber der Erkennung auf dem Gerät).

### A6. Eigener Nutzen gegen Apple 4.3
Kein weiterer „Cleaner“: FotoSaldo **begründet jeden Vorschlag** (abgelaufene Bordkarte vom 3.11. – Datum im Bild erkannt; bestes Bild der
Serie: schärfstes, Augen offen) und **zeigt echte Megabyte** als Auszug statt Angst-Warnungen („Speicher voll!“, „Virus“). Die Erkennung
abgelaufener Screenshots (Bordkarten, Tickets, Paketcodes, Einmal-Codes) hat keine der Top-3-Apps.

---

## Teil B: Bildschirm für Bildschirm

### B1. Fragebogen (Einstieg)
![Fragebogen](../../docs/screenshots/Lichtung-01b-begruessung-ziel.jpg)
**Ziel:** In drei kurzen Fragen klären, was am meisten stört (Speicher voll / Chaos / Screenshots), ohne Konto.
**Warum so:** Kern-Fragebogen mit Zähler und Zeilen (`LayoutVariants`: `.counter`, `.rows`); Marktführer zeigt vor dem Start mehrere
Werbeseiten und das Bezahlblatt – das wird hier bewusst weggelassen (Bewertungen: Probezeit-Falle).
**Alternativen:** Kein Fragebogen, direkt Fotozugriff (besser, wenn die Absprungrate am Anfang zu hoch ist); Fragebogen als Karten (`.cards`).
**Vorbereitet:** Umschalten über `LayoutVariants` in `Recipe.swift` (eine Zeile).

### B2. Fotozugriff
![Fotozugriff](../../docs/screenshots/Lichtung-01c-fotozugriff.jpg)
**Ziel:** Erklären, warum FotoSaldo die Fotos lesen muss, und dass nichts hochgeladen wird; voller oder begrenzter Zugriff beides möglich.
**Warum so:** Apple verlangt einen ehrlichen Grund vor der Systemfrage; begrenzter Zugriff funktioniert (nur ausgewählte Fotos).
**Alternativen:** Systemfrage sofort (schneller, aber mehr Ablehnungen); Erklärung mit Beispielbild der Bilanz (überzeugender, länger).

### B3. Start („Saldo“)
![Start](../../docs/screenshots/Lichtung-02-start.jpg)
**Ziel:** Auf einen Blick: wie viel sicher weg kann, was kurz geprüft werden sollte, was groß ist – und der nächste Schritt.
**Gewählt:** Entwurf c2 „Kontoauszug“: große Zahl (Summe, jedes Bild nur einmal gezählt), Saldo-Balken, drei Gruppen „Sicher weg“ /
„Kurz prüfen“ / „Groß“ mit Buchungszeilen „−MB“, Vorschaubilder bei Abgelaufen, Satz „Dateigröße ist nicht gleich freier Speicher“, schwarzer Hauptknopf.
**Warum:** Blind **8,5/10** (Platz 1). Der Marktführer zeigt einen Speicherring mit Angst-Prozenten; Bewertungen loben „einfach“, beklagen
„zeigt mehr an als frei wird“. Der Auszug ist ehrlich und unsere Marke.
**Alternativen:** `entwuerfe/v2/claude/1c1-start.jpg` (große Zahl „Kann weg“ + eine Karte je Bereich mit Längenbalken – besser für Leute, die gezielt einen Bereich suchen),
`entwuerfe/v2/astra/1a-start.jpg` (Prüfliste – besser, wenn noch mehr Erklärung nötig ist), `1b-start.jpg`.

### B4. Abgelaufen
![Abgelaufen](../../docs/screenshots/Lichtung-06-abgelaufen.jpg)
**Ziel:** Abgelaufene Screenshots (Bordkarten, Tickets, Paketcodes, Codes) mit Grund zeigen und gesammelt löschen.
**Gewählt:** c1: Karten je Art, Grund-Chip „Flug vorbei · 3.11.“, „Datum im Bild erkannt · MB“, Auswahlkreis rechts, „Alle wählen“;
über dem großen Knopf „N löschen · MB“ der Hinweis: iOS fragt noch einmal, 30 Tage in „Zuletzt gelöscht“, iCloud löscht mit.
**Warum:** Blind **8/10**; das ist die Funktion, die keine Top-3-App hat. Unsichere Funde (Datum nur vermutet) stehen grau und sind nicht vorgewählt.
**Alternativen:** `v2/claude/2c2-abgelaufen.jpg` (2er-Kachelraster mit Reitern Reisen/Pakete/Tickets – besser, wenn man die Belege eher am Bild erkennt), `v2/astra/2a-abgelaufen.jpg`, `2b-abgelaufen.jpg`.

### B5. Serie („Welches bleibt?“)
![Serie](../../docs/screenshots/Lichtung-04-serie.jpg)
**Ziel:** Bei ähnlichen Fotos das beste behalten, den Rest löschen – mit sichtbarem Grund.
**Gewählt:** c2: 3er-Raster, bestes Bild markiert „Bleibt“ mit Grund (am schärfsten, Augen offen), Messwerte als Karte darunter, „Alle behalten“
(merkt sich die Serie dauerhaft).
**Warum:** Blind **8/10**. Bewertungen beim Marktführer: „schlägt das falsche Bild vor“ – der Grund macht den Vorschlag prüfbar.
**Alternativen:** `v2/claude/3c1-serie.jpg` (ein großes „Behalten“-Bild + Reihe der anderen – besser für Porträts und Gruppenfotos), `v2/astra/3a-serie.jpg`, `3b-serie.jpg`.

### B6. Durchgang (Wischen)
![Durchgang](../../docs/screenshots/Lichtung-09-durchgang.jpg)
**Ziel:** Einen Monat Foto für Foto durchgehen: ← Weg, Behalten →.
**Gewählt:** c1: Monat oben, „noch N von M · K gesehen“, großes Bild mit Chips, Pillen „← Weg“ / „Behalten →“, Weg-Stapel „vorgemerkt – noch nichts gelöscht“.
**Warum:** Blind **8/10**; Swipewipe (Nr. 2) lebt von diesem Ablauf. „Vormerken statt sofort löschen“ (Astra) nimmt die Angst vor Fehlwischern.
**Alternativen:** `v2/claude/4c2-durchgang.jpg` (Kartenstapel mit Monats-Reitern, „nach links: weg“ – verspielter, besser für jüngere Nutzer), `v2/astra/4a-durchgang.jpg`, `4b-durchgang.jpg`.

### B7. Bilanz (Auszug nach dem Löschen)
![Bilanz](../../docs/screenshots/Lichtung-klein-05-geloescht.jpg)
**Ziel:** Zeigen, was gelöscht wurde, ehrlich und nachvollziehbar.
**Gewählt:** c1: Kopf „Gelöscht“, Posten −MB je Bereich, „Kann noch weg“, Karte „Noch 30 Tage zurückholbar“ + Weg dorthin, 6-Monats-Säulen,
„tatsächlich frei: nicht gemessen“.
**Warum:** Blind **8/10**. Dateigröße ist nicht gleich freier Speicher (iOS rechnet selbst); darum nie „frei gemacht“, immer „gelöscht“.
**Alternativen:** `v2/claude/5c2-bilanz.jpg` (Monatsauszug: Dazugekommen +MB gegen Aufgeräumt −MB, Säulen neu/weg – besser, wenn die Monats-Erinnerung im Vordergrund steht), `v2/astra/5a-bilanz.jpg`, `5b-bilanz.jpg`.

### B8. Videos
![Videos](../../docs/screenshots/Lichtung-08-grosse-videos.jpg)
**Ziel:** Große Videos finden (ab 100 MB), größte zuerst.
**Gewählt:** c1, **nichts vorgewählt** (Astra), große Vorschau mit Länge und MB.
**Warum:** Blind **8/10**. Videos sind oft wertvoll; Vorauswahl wäre unehrlich.
**Alternativen:** `v2/claude/6c2-videos.jpg` (ein Video groß mit Behalten/Löschen, darunter „Weitere“ – besser zum Einzeln-Entscheiden), `v2/astra/6a-videos.jpg`, `6b-videos.jpg`. Verkleinern statt Löschen: für Fassung 2 vorgemerkt.

### B9. Ich (Profil) und Gratis-Grenze
![Ich](../../docs/screenshots/Lichtung-12-ich.jpg)
![Grenze](../../docs/screenshots/Lichtung-23-gratis-grenze.jpg)
**Ziel:** Gratis-Stand sehen („114 von 150 frei“), Sprache (8 + „Wie das iPhone“), Monats-Erinnerung, Abo verwalten, Datenschutz.
**Gewählt:** c1: Gratis-Karte, FotoSaldo Voll mit Jahr/Monat-Kacheln, Verlängerungstext, „Abo verwalten“; Grenze erreicht → ruhiges Blatt.
**Warum:** Blind **8/10**; ehrliche Bezahlseite (Messlatte), Verlängerungstext steht vor dem Kauf.
**Alternativen:** `v2/claude/7c2-ich.jpg` (Gratis-Ring „36 von 150 gelöscht“ + blauer Kaufknopf oben – verkauft stärker, wirkt aber drängender), `v2/astra/7a-ich.jpg`, `7b-ich.jpg`.

### B10. Bezahlseite
![Bezahlseite](../../docs/screenshots/Lichtung-13-bezahlseite.jpg)
**Gewählt:** Kern-Bezahlseite „ruhig“ (`.calm`) mit Vergleich gratis/Voll (Löschen 150 → ∞; Begründungen, Durchgang, Bilanz immer ✓).
**Warum:** Zeigt ehrlich, dass das Wichtigste gratis bleibt. **Alternative:** Kern-Bezahlseite mit großem Bild (`.hero`) – umschaltbar in `Recipe.swift`.

---

## Was bewusst fehlt (und warum)
- Kontakte und E-Mail aufräumen (Marktführer hat es): nicht unsere Nische, Datenrisiko laut Videos.
- „Speicher beschleunigen“, „Virus“, Akku-Tipps: unehrlich, verboten (Messlatte).
- Video verkleinern: sinnvoll, für Fassung 2 vorgemerkt.
