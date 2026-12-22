# Finmetra (Ordner Fangbuch): Begründung je Bildschirm

> **Stand 22.12.2026:** Kein Tabellenwert ist am amtlichen Volltext bestätigt. Bis dahin zeigt die App kein Grün, kein Prüfdatum und keine
> Schonzeit-Erinnerung; Warnungen bleiben. Wo unten „geprüfte Tabelle“, Grün oder Erinnerungen stehen, ist der Zustand nach dem Vergleich gemeint.

Stand 17.12.2026 · Regel: `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8–11 (Zweig `claude/project-thread-cznay1`).
Entscheidungsweg: [koordination/entscheidungen/fangbuch.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/entscheidungen/fangbuch.md).
Alles unten ist „von Claude entschieden (Empfehlung)“, solange Niels nichts anderes wählt. Jede Wahl kann geändert werden;
die Alternativen liegen als Bild bereit, manche auch als Schalter im Code.

Quellen: `APP.md`, `SOLL.md`, `LEITBILD.md`, `STORE.md`, `FREIGABE.md`, `UEBERGABE.md`, `marke/NAME.md`, `entwuerfe/v4/README.md`,
`entwuerfe/v4/abstimmung.md` (blinde Bewertung), `entwuerfe/alt/` (frühere Entwürfe), Code unter `Sources/`.
Bildschirmfotos: `docs/screenshots/` (Fotolauf 16.12.2026, Testversion 6).

Wichtig zur Ehrlichkeit: Die blinde Bewertung (Claude-Unteragent und Astra) bewertete **ganze Entwurfssätze**, nicht jeden
Bildschirm einzeln. Wo unten „Blindwertung“ steht, ist der ganze Satz gemeint.

Lesehilfe Entwurfsbilder:
- `entwuerfe/v4/bilder/<stil>-<nr>.jpg`: a = Messbrett, b = Seenebel, c = Tusche (alle Claude); 1 Heute, 2 Fang, 3 Fangbuch, 4 Statistik, 5 Ich.
- `entwuerfe/v4/astra/bilder/<nr>-a|b.jpg`: Astra „Peilmaß“; 1 Heute, 2 Fang, 3 Gewässer, 4 Fangbuch, 5 Statistik, 6 Beißzeit, 7 Ich.
- `entwuerfe/alt/`: frühere Stile (v2 Seeblau/Signalorange, v3 Chartreuse und Tusche). Diese Stile sind seit dem
  Design-Standard vom 14.12.2026 23:25 nicht mehr erlaubt (v3) bzw. fielen bei „Kein KI-Look“ durch (v2). Sie zeigen
  aber andere **Anordnungen**, die man in den neuen Stil übertragen könnte.

---

## Teil 1 · Die ganze App

### Name: Finmetra
- **Wahl:** Finmetra (Fisch + Messen). „Fangbuch“ bleibt im Deutschen das Wort für das Tagebuch.
- **Warum:** Der Arbeitsname „Fangbuch“ fiel durch (deutsch, im Ausland unverständlich, „Fang“ schwer auszusprechen;
  SOLL.md Nachtrag 19:50). Blinde Runde 2 mit 17 Namen: Astra Finmetra 27 (Platz 1), Claude 24 (Platz 2);
  **Summe 51** vor Pescanota 50 und Pescala 49 (`marke/NAME.md`). 8 Zeichen, in allen 8 Sprachen sprechbar.
- **Annahmen:** Name ist frei. Markenprüfung (DPMA/EUIPO/USPTO) und App-Store-Suche waren aus der Sitzung nicht möglich;
  eine kurze Websuche fand keinen Treffer, aber ähnlich klingende Finanz-Namen (FinaMetrica, FinMentra). „Fin“ liest sich im
  Englischen auch als „Finanzen“.
- **Alternativen:**
  - Pescanota (50): „Angelnotiz“ auf IT/ES/PT, wärmer. *Wann besser:* wenn das private Tagebuch wichtiger ist als das Messen oder Finmetra markenrechtlich nicht frei ist.
  - Pescala (49): Angeln + Maßstab. *Wann besser:* wenn ein kürzerer, südländischer Klang gewünscht ist; als kurzes Kunstwort höheres Konfliktrisiko.
- **Vorbereitet:** Name steht in `project.yml`, `Recipe.swift` (`displayName`), InfoPlist 8 Sprachen und `STORE.md`.
  Kauf-Kennungen heißen weiter `fangbuch.premium.*` (für Kunden unsichtbar). Offen: Datenschutz- und Hilfeseite heißen noch „Fangbuch“ (FREIGABE.md).

### Logo: Fisch im Messbrett (Petrol)
![Logo-Vorschau](marke/logo/vorschau.png)
- **Wahl:** [finmetra-symbol.svg](marke/logo/finmetra-symbol.svg): weißer Fisch in einem weißen Messbrett mit Anschlag auf Petrol-Türkis.
- **Warum:** Blindwertung der 7 Symbole: S4 (Anschlag) Claude 18 + Astra 18 = **36**, vor S2 (Fisch mit Messstrichen) 32.
  Auf 60 px klar lesbar (`marke/NAME.md`). Zeigt den Kern der App: Fisch messen.
- **Annahme:** Ein Messbrett-Symbol unterscheidet sich genug von üblichen Fisch-Symbolen.
- **Alternativen:**
  - [a1-pescala-fisch.svg](marke/logo/a1-pescala-fisch.svg) (S2, 32 Punkte): Fischsilhouette mit Messstrichen. *Wann besser:* wenn das Symbol auf den ersten Blick „Angeln“ sagen soll.
  - [c2-stempel.svg](marke/logo/c2-stempel.svg) (S6, bei Claude Platz 2 mit 16): Stempelrahmen. *Wann besser:* nur mit einem C-Namen (Catchmark); Stempel passt nicht mehr zum leichten Stil.
  - Weitere: [c1-messbrett.svg](marke/logo/c1-messbrett.svg), [c3-haken.svg](marke/logo/c3-haken.svg), [a2-finota-liste.svg](marke/logo/a2-finota-liste.svg), [a3-rivanota-buch.svg](marke/logo/a3-rivanota-buch.svg); blinde Vorlage `marke/runde2/vorschau.png`.
- **Vorbereitet:** Alle Symbole als SVG in `marke/logo/`; App-Symbol wird aus dem SVG erzeugt (`Resources/Assets.xcassets/AppIcon.appiconset/icon.png`).
  Verbesserungsidee des Prüfers (breitere Teilstriche, Mindestmaß-Strich) ist noch nicht umgesetzt (`marke/runde2/claude-bewertung.md`).

### Grundstil: „Messbrett mit Tusche-Ruhe“
![Messbrett, Heute](entwuerfe/v4/bilder/a-1.jpg)
- **Wahl:** Weißer Grund, feine 1-pt-Linien statt Schatten, große leichte Zahlen, Systemschrift SF Pro, eine Akzentfarbe;
  Markenzeichen: Längenskala mit gestricheltem Mindestmaß und 24-Stunden-Tageslinie. Dazu aus „Tusche“: Ruhe, Fangliste ohne Karten.
- **Warum:** Blindwertung (`entwuerfe/v4/abstimmung.md`): Claude-Unteragent S3 Tusche 40, S4 Messbrett 38; Astra S4 Messbrett 41, Tusche 40.
  Summe Tusche 80, Messbrett 79, Peilmaß (Astra) 69, Seenebel 66. Beide Prüfer nannten **dieselbe Mischung**: Messbrett als Grundlage,
  Tusche-Reduktion, Peilmaß-Nachmessen. Messbrett passt zum Versprechen der App (ehrliche Länge und Mindestmaß) und hebt sich in
  6 von 6 sichtbaren Punkten von Fishbrain ab (`entwuerfe/v4/README.md`). Erfüllt den Projektstandard „leicht/hell“ und „Kein KI-Look“ (SOLL.md).
- **Annahmen:** Weiß mit feinen Linien bleibt am Wasser in der Sonne lesbar (am iPhone noch nicht geprüft). Nebentext #6B7280 hat 4,8:1.
- **Alternativen:**
  - Tusche (Platz 1 bei Claude): ![Tusche](entwuerfe/v4/bilder/c-1.jpg) Schwarz auf Weiß, Sätze statt Kästen. *Wann besser:* wenn die App noch ruhiger, „wie ein Notizbuch“ wirken soll; für Einsteiger weniger bildhaft.
  - Peilmaß (Astra): ![Peilmaß](entwuerfe/v4/astra/bilder/1-a.jpg) Hellgrau, Petrol #007C89, Messskala, Schonzeitachse. *Wann besser:* wenn fachliche Glaubwürdigkeit (Messintervall, Entnahmefenster) wichtiger ist als Leichtigkeit.
  - Seenebel: ![Seenebel](entwuerfe/v4/bilder/b-1.jpg) weiße Karten mit Hauchschatten, Beißzeit-Ring. *Wann besser:* wenn es weicher und freundlicher sein soll; bewertet als eher „KI-Look“, Farbe näher an Fishbrain-Blau.
  - Frühere Stile (nicht mehr erlaubt): Seeblau/Signalorange [v2](entwuerfe/alt/bilder/v2/grunddesign.jpg), Chartreuse und Tusche [v3](entwuerfe/alt/bilder/v3/grunddesign.jpg).
- **Vorbereitet:** Alle Stilwerte stehen an einer Stelle in `Sources/Style/FangStyle.swift` (Farben, Linien, Ecken 10/16/20, Schriften),
  damit der Grundstil austauschbar bleibt; die alten Namen `paper/ink/chartreuse` sind nur noch Platzhalter. Entwürfe neu erzeugen:
  `entwuerfe/v4/werkzeug/gen.py` + `shot.js`; alle 15 Bilder nebeneinander in `entwuerfe/v4/index.html`.

### Akzentfarbe: Petrol-Türkis
- **Wahl:** Marke #0E9AA7; Knopf-Fläche hell #0A7F8A (damit weiße Schrift 4,7:1 erreicht), dunkel #2CC2CF; helle Fläche #E7F5F6.
  Ampelfarben (Grün, Gelb-Braun, Rot) nur klein und immer mit Wort.
- **Warum:** Im Stilregister für diese App reserviert (UEBERGABE Teil 4); Inhaber wollte „nicht wieder erdig/grün“ (Entscheidungsweg 14.12. 15:50);
  hebt sich von Fishbrain-Blau ab (README v4, Punkt 3).
- **Alternativen:**
  - Seeblau #1C4FD6 mit Signalorange #D9480F (Annahme vom 14.12. 15:50, `entwuerfe/alt/bilder/v2/`). *Wann besser:* wenn kräftige Signalwirkung wichtiger ist; fiel aber durch, weil Blau „fast wie Fishbrain“ wirkt (`entwuerfe/alt/bewertung.md`).
  - Schwarz mit Petrol-Spur #0E7C86 (Tusche, `c-*.jpg`). *Wann besser:* wenn die Farbe fast verschwinden soll.
  - Petrol mit Blaustich #0891B2 (Seenebel) oder #007C89 (Peilmaß). *Wann besser:* nur als Feinabstimmung, falls #0E9AA7 am iPhone zu hell wirkt.
- **Vorbereitet:** Farbe nur in `FangStyle.swift` und im `Theme` (`Recipe.swift`: `accent`, `accentSecondary`) ändern.

### Bezahlmodell: zwei Abos, Fangbuch frei, faire Obergrenze
- **Wahl:** Jahresabo (Vorschlag 24,99 €, 7 Tage gratis) und Monatsabo (Vorschlag 4,99 €), **kein Wochenabo**, keine Zusatzkäufe.
  Ohne Abo: 3 Fänge per Foto bestimmen; Fangbuch, Eintrag ohne Foto, Ampel, Rekorde, Statistik und Fangliste bleiben frei.
  Faire Obergrenze (`Sources/FairCap.swift`): Abo 25 Bestimmungen am Tag und 150 im Monat, Testwoche 10 am Tag und 30 insgesamt;
  Hinweis erst ab 20 (Abo) bzw. 8 (Test) am Tag. Eintrag ohne Foto und Ampel ohne Grenze. Grenze erreicht → ruhiges Blatt mit „Ohne Foto eintragen“, kein Kaufhinweis.
- **Warum:** Häufigste Klage beim Marktführer: Kernfunktionen hinter der Bezahlschranke (52 % von 394 schlechten Bewertungen, LEITBILD.md).
  Wochenabo gilt als Zeichen der Billig-Klone (Marktbericht 06, Kommentar in `Recipe.swift`). Bezahlseite erst nach den Gratis-Fängen (Messlatte A1).
  Obergrenze statt „unbegrenzt“, weil jede Auswertung Geld kostet und die Bezahlseite ehrlich sein muss (Entscheidungsweg 16.12. 12:40).
  Fishbrain verlangt 79,99 $ im Jahr (LEITBILD.md); unser Vorschlag liegt deutlich darunter.
- **Annahmen:** Die Werte der Obergrenze sind von Wiederwert übernommen, nicht für Angler gemessen. Preis ist nicht entschieden
  (die Bildschirmfotos zeigen Beispielpreis 29,99 €).
- **Alternativen:**
  - Einmalkauf. *Wann besser:* wenn die Zielgruppe Abos ablehnt; die Konkurrenz kostet einmalig 3,99 € (HookBook) bis 29,99 € (Angel App) (SOLL.md Bedarfsblatt).
  - Täglich eine Gratis-Bestimmung statt 3 insgesamt (Messlatte B6.4, Pflichtpunkt P7). *Wann besser:* für Gelegenheitsangler; braucht eine Erweiterung im Kern.
  - Höhere oder niedrigere Obergrenze. *Wann besser:* wenn echte Nutzungszahlen zeigen, dass Angler an guten Tagen mehr als 25 Fänge fotografieren.
- **Vorbereitet:** Alle Grenzwerte nur in `FairCap.swift`; Bezahlseite und Texte lesen die Zahlen von dort. Preise kommen aus App Store Connect
  (kein fester Betrag in der App). Probezeit in `Recipe.swift` (`trialDays: 7`), Gratis-Fänge `freeScans: 3`.

### Datenweg: privat auf dem iPhone, nur das Foto geht zur Auswertung
- **Wahl:** Alles wird nur auf dem iPhone gespeichert, ohne Konto. Nach der Zustimmung gehen 1 bis 4 verkleinerte Fotos, Sprache, Land,
  gewähltes Bundesland, Zielfische und eine getippte Notiz über den Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (derzeit OpenAI).
  Die KI liefert nur Art, Verwechslungsarten und Länge; **die Regel-Ampel rechnet das iPhone aus der geprüften Tabelle**.
  Wetter: einmal beim Speichern ein auf etwa 1 km gerundeter Ort an Apples Wetterdienst, nur mit Erlaubnis „beim Benutzen“.
- **Warum:** Abgrenzung zu Fishbrain (Gemeinschaft, Karten mit Spots) und Fishbuddy (sammelt laut Store Geräte-IDs) (SOLL.md, LEITBILD.md).
  Viele Angler wollen ihre Stellen nicht teilen. Eine Regelzahl aus der KI wäre ein Sperrfehler (SOLL.md Freigabetest).
- **Annahmen:** Der Kern entfernt Ortsangaben aus dem Foto („noch zu prüfen“, APP.md).
- **Alternativen:**
  - KI-Dienst Anthropic statt OpenAI. *Wann besser:* wenn der Freigabetest dort besser abschneidet oder Kosten/Datenschutz es nahelegen; Zustimmung und Datenblatt müssten den Dienst dann nennen.
  - Ohne Wetter (kein Standort). *Wann besser:* wenn Niels ganz ohne Standortfrage starten will; Wetter wird dann von Hand eingetragen.
- **Vorbereitet:** Anbieter-Schalter `PROVIDER` im Vermittler (`proxy/wrangler.toml`, „openai | anthropic“); Wetter-Schalter `FANGBUCH_WEATHERKIT` in `project.yml`.
- **Offen (FREIGABE.md):** Zustimmungsseite sagt nur „Gesendet wird dein Foto“; Bundesland, Zielfische und Notiz fehlen dort. Muss vor dem Einreichen stimmen.

---

## Teil 2 · Je Bildschirm

### 1 · Heute (Start)
![Heute](../../docs/screenshots/Fangbuch-3-am-wasser.jpg)
- **Was er zeigt:** Wochentag und großes Datum; Gewässer und Köder für heute („Ändern“); Tageslinie über 24 Stunden (beste Beißzeit aus den
  eigenen Fängen als Petrol-Strich, heutige Fänge als Punkte); Schonzeit-Band der Zielfische mit Stand der Tabelle; die heutige Seite des
  Fangbuchs als linierte Tabelle (Zeit · Art mit Längenbalken · cm · Köder · zurückgesetzt/entnommen); unten breit „Fang eintragen“.
- **Nutzerziel:** Am Wasser in einem Blick: Wo bin ich, was ist heute geschont, was habe ich schon gefangen, und mit einem Tipp den nächsten Fang eintragen.
- **Warum so:** Fishbrain zeigt einen Strom fremder Fänge; wir zeigen nur den eigenen Tag (privat, LEITBILD.md Soll). Gewässer und Köder einmal einstellen,
  jeder Fang übernimmt sie (Soll: Fang eintragen in 4 bis 6 Tipps statt 9 bis 12). Tageslinie statt großer Rekordkarte auf Wunsch beider Blindprüfer
  (S3 Tusche, `abstimmung.md`). Knopfabstand zur Menüleiste nach Fotoprüfung korrigiert (UEBERGABE Teil 5).
- **Annahmen:** Die meisten Fänge werden am selben Gewässer mit demselben Köder gemacht.
- **Alternativen:**
  - Messbrett pur mit Längenskala 30–90 cm: ![a-1](entwuerfe/v4/bilder/a-1.jpg) *Wann besser:* wenn das Mindestmaß schon auf dem Start groß stehen soll.
  - Tusche, Satz statt Zahlen („Zwei Fänge am Ammersee.“): ![c-1](entwuerfe/v4/bilder/c-1.jpg) *Wann besser:* wenn der Start noch ruhiger und erzählender sein soll.
  - Astra Peilmaß mit Schonzeit-Kalenderachse: ![1-a](entwuerfe/v4/astra/bilder/1-a.jpg) oder mit Längenleiste der heutigen Fänge ![1-b](entwuerfe/v4/astra/bilder/1-b.jpg). *Wann besser:* wenn Schonzeiten wichtiger sind als die Tagesliste.
  - Frühere Anordnung mit Knopf ganz oben wie beim Leitbild: [Start-A1](entwuerfe/alt/bilder/Start-A1.jpg). *Wann besser:* wenn der Weg zum Fang-Knopf noch kürzer sein soll (alter Stil).
- **Vorbereitet:** Tageslinie (`DayLine`) und Schonzeit-Band sind eigene Bausteine in `WaterView.swift`/`BiteView.swift` und lassen sich einzeln entfernen
  oder tauschen. Die Alternativen liegen nur als Bild vor, nicht als Schalter.

### 2 · Fang eintragen (Ergebnis „Fangkarte“)
![Fangkarte](../../docs/screenshots/Fangbuch-4-fangkarte.jpg)
- **Was er zeigt:** Foto mit kleinem Ampel-Schild („Nachmessen“); Art groß mit Sicherheit („Gut erkennbar“), lateinischem Namen und Merkmalen;
  Länge als Spanne („61–67 cm geschätzt“) auf dem digitalen Messbrett mit roter Schonmaß-Linie; Hauptknopf „Messwert eintragen“, darunter
  „Ins Fangbuch“ und die Zeile „Ammersee · Zurückgesetzt“. Weiter unten: Verwechslungsarten mit Unterscheidungsmerkmal, „Andere Art wählen“,
  Regel aus der Tabelle mit Quelle und Stand, Hinweis „Vereins- und Gewässerregeln können strenger sein“, Fangkarte teilen (ohne Ort).
- **Nutzerziel:** „Welche Art, wie lang, darf ich den mitnehmen?“ ehrlich beantwortet bekommen und den Fang in wenigen Tipps speichern.
- **Warum so:** Das ist die Lücke am Markt (SOLL.md Abschnitt 2 und 8). Grün nur mit bestätigter Art **und** selbst gemessener Länge
  (Sperrfehler 1–3, Tests `testBavariaPike`, `testUncertainSpeciesNeverGreen`). Bei knapper Schätzung wird „Messwert eintragen“ der Hauptknopf
  (Messintervall-Idee aus Astra S2, `abstimmung.md`). Spanne statt Einzelzahl, Gewicht wird nicht gezeigt (Messlatte Nr. 38).
  Ein Hauptknopf je Bildschirm (Messlatte A14). Zurückgesetzt/Entnommen vor dem Speichern sichtbar (Vorschlag Blindprüfer, S1).
- **Annahmen:** Länge ist nur mit Bezugsgegenstand (Maßband, Messbrett, Hand) ehrlich schätzbar; ohne Bezug bittet die App um Nachmessen. KI-Genauigkeit ist **nicht gemessen** (FREIGABE.md Sperre 1).
- **Alternativen:**
  - Astra Peilmaß: Urteil „Bitte nachmessen“ ganz oben, Messintervall mit Entnahmefenster: ![2-a](entwuerfe/v4/astra/bilder/2-a.jpg) *Wann besser:* in Hessen mit Entnahmefenstern oder wenn das Urteil vor dem Foto stehen soll.
  - Tusche, Urteil als Satz mit Petrol-Strich: ![c-2](entwuerfe/v4/bilder/c-2.jpg) *Wann besser:* wenn weniger Grafik und mehr Text gewünscht ist.
  - Seenebel, weiße Urteilskarte: ![b-2](entwuerfe/v4/bilder/b-2.jpg) *Wann besser:* wenn das Urteil als eigene Karte hervorgehoben werden soll.
  - Früherer Platz 1 (Urteil ganz oben, alles auf einer Seite): [Fang-B2](entwuerfe/alt/bilder/Fang-B2.jpg).
- **Vorbereitet:** Messbrett (`MeasureBoard.swift`) und Urteilszeile (`VerdictBanner`) sind eigene Bausteine; Reihenfolge der Abschnitte steht in
  `CatchResultView.swift` (Kopf, Art, Länge, Nachmessen, Verwechslung, Regeln, Eintrag) und lässt sich umstellen. Analyse-Moment: Kern-Variante
  `discovery: .rings` (umschaltbar auf `.beam`, `.checklist`, `.calm`), Kamera-Rahmen `.corners` (umschaltbar).

### 3 · Menüleiste
![Menüleiste unten auf Heute](../../docs/screenshots/Fangbuch-3-am-wasser.jpg)
- **Was sie zeigt:** Heute · Gewässer · [runder Petrol-Knopf „Fang“ mit Kamera] · Beißzeit · Ich. Fangbuch und Rekorde liegen unter „Ich“.
- **Nutzerziel:** Von überall mit einem Tipp einen Fang fotografieren; die fünf Bereiche sofort finden.
- **Warum so:** Gleiche Plätze wie beim Marktführer Fishbrain (Start · Karte · [+] · Vorhersage · eigener Bereich, LEITBILD.md), Inhalte privat.
  Mittelknopf als Pille/Kreis mit Kamera statt großem Plus (Abgrenzung, README v4 Punkt 4). Entscheidung 14.12. 00:05 im Entscheidungsweg.
- **Annahmen:** Angler kennen das Fishbrain-Muster und finden sich darum schneller zurecht. Reihenfolge und Namen bei Fishbrain sind teils nur vermutet (LEITBILD.md).
- **Alternativen:**
  - Fangbuch statt Gewässer in die Leiste (Einwand Astra, `abstimmung.md`). *Wann besser:* wenn Nutzer das Fangbuch öfter öffnen als die Gewässer; heute 2 Tipps über „Ich“.
  - Frühere Leisten-Entwürfe: [Leiste-A1](entwuerfe/alt/bilder/Leiste-A1.jpg) (eckiges Plus), [Leiste-B1](entwuerfe/alt/bilder/Leiste-B1.jpg) (Plus mit Beschriftung „Fang“), Rangfolge in [platz-3](entwuerfe/alt/bilder/platz-3.jpg). *Wann besser:* als Vorlage für eine Leiste ohne Überstand.
  - Im neuen Stil gibt es **keine eigenen Leisten-Entwürfe** (v4 und Astra zeigen die Leiste nur am Rand).
- **Vorbereitet:** Kern-Schalter `shell` in `Recipe.swift`: heute `.dock`; umschaltbar auf `.quiet` (ruhige Leiste, Kamera ohne Überstand),
  `.floating` (schwebende Pille, Kamera rechts) oder `.classic` (Kamera als Knopf oben rechts). Reiter-Reihenfolge in `RootView.swift`.
  **Fangbuch statt Gewässer ist als Schalter fertig gebaut** (`MenuVariant` in `RootView.swift`, Startargument `-variant.menu fangbuch`;
  Umstellen auf Dauer = eine Zeile.) So sieht sie aus: ![Menüleiste mit Fangbuch](../../docs/screenshots/Fangbuch-12-variante-menue-fangbuch.jpg)

### 4 · Gewässer
![Gewässer](../../docs/screenshots/Fangbuch-3-gewaesser.jpg)
- **Was er zeigt:** Die eigenen Gewässer als Liste ohne Karte: Name groß, Arten und meist benutzter Köder, rechts die Zahl der Fänge.
  Antippen zeigt die Fänge dort, den besten Köder je Art und (nur auf Tippen) eine Route in Apple Karten aus dem gerundeten Mittel der eigenen Fangorte.
- **Nutzerziel:** „Was hat an diesem See bisher funktioniert?“ ohne Fangstellen preiszugeben.
- **Warum so:** Statt Fishbrains Karte mit fremden Spots (LEITBILD.md Soll). Abgleich mit dem Bildschirm-Katalog: „bester Köder“ und „Route“
  fehlten und wurden ergänzt (UEBERGABE Teil 5, Test `testWaterGuide`). Gewässer frei eintippbar (Pflichtpunkt P6).
- **Annahmen:** Angler haben wenige Stammgewässer. P6 ist nur teilweise erfüllt: beim Eintrag gibt es keine Auswahl aus den eigenen Gewässern (SOLL.md).
- **Alternativen:**
  - Astra, Liste mit Kennzahlen je Gewässer: ![3-a](entwuerfe/v4/astra/bilder/3-a.jpg) *Wann besser:* wenn man viele Gewässer vergleichen will.
  - Astra, ein Hauptgewässer groß mit Arten und bestem Köder, darunter weitere: ![3-b](entwuerfe/v4/astra/bilder/3-b.jpg) *Wann besser:* für Angler mit einem Stammgewässer.
  - Claude v4 hat keinen eigenen Gewässer-Entwurf.
- **Vorbereitet:** Auswertung je Gewässer und Köder je Art sind reine Logik (`WaterStat`, `WaterGuide` in `WatersView.swift`), die Darstellung lässt sich tauschen.

### 5 · Fangbuch (Liste)
![Fangbuch](../../docs/screenshots/Fangbuch-5-fangbuch.jpg)
- **Was er zeigt:** Großer Titel, Suche, Arten als Textreiter („Alle · Barsch …“), darunter die Fänge als linierte Tabelle nach Monat und
  Angeltag, je Zeile mit Längenbalken und Mindestmaß-Strich; Wischen löscht. Ende der Liste: [Fangbuch-5-fangbuch-ende](../../docs/screenshots/Fangbuch-5-fangbuch-ende.jpg).
- **Nutzerziel:** Fänge wiederfinden, nach Art filtern, einen Fang öffnen und nachträglich ändern.
- **Warum so:** Kartenlose Liste mit Haarlinien hatten beide Blindprüfer empfohlen (S3 Tusche, Astra); Längenbalken je Zeile aus Astra S2 (`abstimmung.md`).
  Früher Platz 1 „nach Angeltagen, Filter, Suche“ (entwuerfe/alt/README.md). Fangbuch ist ohne Abo frei (Fehlerliste „Daten einsperren“: kein Befund).
- **Annahmen:** Eine Liste ist am Wasser nützlicher als eine Bilderwand wie bei Fishbrain.
- **Alternativen:**
  - Astra, Liste mit Längenachse oben: ![4-b](entwuerfe/v4/astra/bilder/4-b.jpg) *Wann besser:* wenn Längen auf einen Blick verglichen werden sollen.
  - Astra, Liste mit Art-Reitern und Suchzeile: ![4-a](entwuerfe/v4/astra/bilder/4-a.jpg) *Wann besser:* bei sehr vielen Fängen, wenn die Suche im Vordergrund stehen soll.
  - Tusche, reine Tabelle: ![c-3](entwuerfe/v4/bilder/c-3.jpg) · Messbrett: ![a-3](entwuerfe/v4/bilder/a-3.jpg)
  - Bilderwand wie beim Leitbild: [Fangbuch-A2](entwuerfe/alt/bilder/Fangbuch-A2.jpg). *Wann besser:* wenn Fotos wichtiger sind als Längen.
- **Vorbereitet:** Zeile (`LengthBar` in `FangComponents.swift`) und Gruppierung nach Angeltagen (getestete Logik in `LogView.swift`) sind getrennt; die Liste kann ohne Logikänderung anders dargestellt werden.

### 6 · Statistik und Rekorde
![Rekorde](../../docs/screenshots/Fangbuch-6-rekorde.jpg)
- **Was er zeigt:** Ein Satz mit großen Zahlen (Fänge, Arten, Angeltage); Rekorde je Art als Balken (nur gemessene zählen, geschätzte schraffiert
  „ca.“); Köder als Strichliste; Beißzeit als 24-Stunden-Bild; Abzeichen.
- **Nutzerziel:** Sehen, wie das Angeljahr lief, was der persönliche Rekord ist und welcher Köder fängt.
- **Warum so:** Pflichtpunkt P5 (erfüllt). Unbestätigte Schätzungen zählen nicht als Rekord (Messlatte Nr. 37, Astra-Hinweis S2; `countsAsRecord`).
  Rekordbalken und Stunden-Diagramm aus Messbrett S4 empfahl der Claude-Blindprüfer. Statistik ohne Abo frei (bei Fishbrain teils Abo).
- **Annahmen:** Gemessene Längen sind dem Angler wichtiger als viele Kennzahlen.
- **Alternativen:**
  - Astra, Rekorde je Art auf gemeinsamer cm-Achse: ![5-a](entwuerfe/v4/astra/bilder/5-a.jpg) *Wann besser:* wenn Arten direkt verglichen werden sollen.
  - Astra, „Dein Angeljahr“ mit Ködern zuerst: ![5-b](entwuerfe/v4/astra/bilder/5-b.jpg) *Wann besser:* für Angler, die vor allem Köder auswerten.
  - Messbrett ![a-4](entwuerfe/v4/bilder/a-4.jpg) · Tusche ![c-4](entwuerfe/v4/bilder/c-4.jpg)
- **Vorbereitet:** Auswertung `CatchInsights` (Rekorde, Tageszeit, Monat, Mond, Luftdruck) ist von der Darstellung getrennt (APP.md Familien-Baustein).

### 7 · Beißzeit
![Beißzeit](../../docs/screenshots/Fangbuch-3-beisszeit.jpg)
- **Was er zeigt:** Keine erfundene Vorhersage, sondern die Beißzeiten aus den **eigenen** Fängen als 24-Stunden-Bild (je Kästchen ein Fang,
  Nacht grau), die zwei besten Zeitfenster groß, darunter Monate, Mond, Luftdruck und das Schonzeit-Band des Bundeslands mit Heute-Linie und Schonmaß.
  Schonzeiten-Kalender: [Fangbuch-10-schonzeiten](../../docs/screenshots/Fangbuch-10-schonzeiten.jpg).
- **Nutzerziel:** „Wann lohnt es sich bei mir?“ und „Was ist gerade geschont?“
- **Warum so:** Fishbrain hat einen Vorhersage-Reiter (LEITBILD.md); wir füllen den Platz nur mit eigenen Daten, damit nichts geraten wird
  (Soll „keine erfundene Vorhersage“). Schonzeit-Band aus Stil B übernommen (README v4, Punkt 4). Kein Ring („Uhrband statt Ring“, SOLL.md Kein KI-Look).
- **Annahmen:** Erst nach einigen Fängen aussagekräftig; vorher zeigt der Reiter vor allem die Schonzeiten.
- **Alternativen:**
  - Astra, Säulen „Fänge je Stunde“ mit häufigsten Zeitfenstern: ![6-a](entwuerfe/v4/astra/bilder/6-a.jpg) *Wann besser:* wenn ein klassisches Diagramm verständlicher ist.
  - Astra, Tag als zwei Halbbänder (Mitternacht–Mittag, Mittag–Mitternacht): ![6-b](entwuerfe/v4/astra/bilder/6-b.jpg) *Wann besser:* wenn die Uhrzeit genauer ablesbar sein soll.
  - Früher gebaute Vorlage (alter Stil): [beiss-2](entwuerfe/alt/bilder/v3/beiss-2.jpg); Beißzeit-Ring in Seenebel ![b-1](entwuerfe/v4/bilder/b-1.jpg).
  - Claude v4 hat keinen eigenen Beißzeit-Entwurf.
- **Vorbereitet:** Bausteine `BiteClock`, `BiteSection`, `SeasonBandTable` in `BiteView.swift`; Rechenlogik getestet und getrennt.

### 8 · Ich (Profil)
![Ich](../../docs/screenshots/Fangbuch-7-profil.jpg)
- **Was er zeigt:** Oben Fangbuch und Rekorde; darunter Bundesland, Zielfische, Schonzeit-Erinnerungen, Vereinsregeln, Lieblingsköder, Regeln und
  Quellen mit Stand, Sprache (8 Sprachen + „Wie das iPhone“) und der Abo-Block des Kerns („Abo verwalten oder kündigen“, Wiederherstellen).
  Vereinsregel: [Fangbuch-10-vereinsregel](../../docs/screenshots/Fangbuch-10-vereinsregel.jpg).
- **Nutzerziel:** Eigene Daten, Region und Regeln im Griff haben; Abo jederzeit kündigen können.
- **Warum so:** Eigener Bereich rechts unten wie beim Leitbild (LEITBILD.md). Früher Platz 1 „Regeln, Fangbuch, Konto“ (entwuerfe/alt/README.md).
  Messlatte A6 (Abo verwalten im Profil) und A13 (Quelle und Stand sichtbar). Eigene Vereinsregel: die strengere zählt (Test `testClubRuleStricterWins`).
- **Annahmen:** Fangbuch unter „Ich“ ist schnell genug erreichbar (siehe Einwand zur Menüleiste).
- **Alternativen:**
  - Astra mit Block „Deine Daten“ (was das iPhone verlässt): ![7-b](entwuerfe/v4/astra/bilder/7-b.jpg) *Wann besser:* wenn Datenschutz sichtbarer sein soll; vom Claude-Blindprüfer empfohlen, noch nicht übernommen.
  - Astra mit Jahreszahlen oben und Regeln gruppiert: ![7-a](entwuerfe/v4/astra/bilder/7-a.jpg) *Wann besser:* wenn die Regeln im Vordergrund stehen sollen.
  - Messbrett ![a-5](entwuerfe/v4/bilder/a-5.jpg) · Tusche ![c-5](entwuerfe/v4/bilder/c-5.jpg)
- **Vorbereitet:** Kern-Schalter `profile` (heute aus dem Hintergrund abgeleitet: Liste) umschaltbar auf `.card` oder `.banner`.
  Offen: Foto mit dem Abo-Block fehlt noch (FREIGABE.md Belegfoto 5).

### 9 · Bezahlseite
![Bezahlseite](../../docs/screenshots/Fangbuch-8-bezahlseite.jpg)
- **Was sie zeigt:** „Jeder Fang bestimmt und gemessen“; ein Satz, was gratis bleibt und wo die Grenze liegt („bis zu 25 Fänge am Tag und 150 im Monat“,
  „Eintragen ohne Foto und die Ampel gehen ohne Grenze“); Vergleich Gratis/Abo; Jahresabo vorgewählt mit „7 Tage gratis testen“; Preis, erste Abbuchung
  als Datum, „Käufe wiederherstellen“, Nutzungsbedingungen, Datenschutz, X oben links. (Preis im Foto ist ein Beispielpreis.)
- **Nutzerziel:** Ohne Druck verstehen, was das Abo bringt, was es kostet und wann abgebucht wird.
- **Warum so:** Kern-Variante „Vergleich“ (Tabelle Gratis gegen Abo) zeigt am ehrlichsten, dass Fangbuch und Ampel frei bleiben – genau die Klage über
  Fishbrain (LEITBILD.md). Kein zweites Angebot beim Schließen (anders als Fishbrain). Erst nach den Gratis-Fängen (A1). Messlatte A3/A5 aus dem Kern.
- **Annahmen:** Preis ist offen; Kauf, Abbruch, Wiederherstellen am iPhone nie durchgespielt (FREIGABE.md A3/A4). Bei größter Schrift verdeckt der Knopf einen Untertitel ([Foto](../../docs/screenshots/Fangbuch-bezahlseite-groesste-schrift.jpg)).
- **Alternativen:** Es gibt **keine Entwurfsbilder** für die Bezahlseite.
  - Kern-Variante „ruhig“ (`.calm`): kurze Liste, Abbuchungstag und Gratis-Satz über den Abos. *Wann besser:* wenn die Seite noch zurückhaltender wirken soll.
  - Kern-Variante „Zeitleiste“ (`.timeline`): Vorteile als Liste, Zeitleiste der Testwoche. *Wann besser:* wenn die Testwoche im Vordergrund stehen soll.
- **Vorbereitet:** Schalter `paywall` in `Recipe.swift` (`.comparison`, umschaltbar auf `.calm`, `.timeline`, `.spotlight`); Texte und Vorteile in `AppRecipe.paywall`.

### 10 · Fragebogen und Plan (erster Start)
![Fragebogen Region](../../docs/screenshots/Fangbuch-1-fragebogen-region.jpg)
- **Was er zeigt:** Drei Seiten mit Zähler, Antworten als Zeilen, Titel mittig: Begrüßung mit echtem Beispiel (gemeinfreies Hechtfoto, Ergebnis für Bayern),
  Bundesland (alle 16, Österreich, Schweiz; „geprüft“ / „nicht geprüft“ je Region), Zielfische
  ([Foto](../../docs/screenshots/Fangbuch-1-fragebogen-zielfische.jpg)). Danach der Plan „Dein Fangbuch ist bereit“ mit Stand der Zielfische und
  Schonzeit-Erinnerungen ([Foto](../../docs/screenshots/Fangbuch-2-plan.jpg)), dann direkt die App.
- **Nutzerziel:** In unter einer Minute einrichten, was die Ampel braucht (Region) und wofür Erinnerungen kommen (Zielfische).
- **Warum so:** Fishbrain fragt 9 Schritte mit Globus und zeigt danach die Bezahlseite (LEITBILD.md); wir fragen nur, was die Regel braucht (Messlatte A18 erfüllt),
  und zeigen die Bezahlseite erst nach den Gratis-Fängen (Einstieg `planThenMain`, A1).
- **Annahmen:** Wer „nicht geprüft“ sieht, versteht, dass dort keine Ampel kommt. Das Foto `1-begruessung` zeigte beim letzten Fotolauf versehentlich den
  Startbildschirm (UEBERGABE 16.12.); beim nächsten Fotolauf prüfen. Begrüßung muss noch „nicht gespeichert, nicht zum Training“ und die Notiz nennen (FREIGABE.md A17).
- **Alternativen:** Es gibt **keine Entwurfsbilder** für den Fragebogen.
  - Einstieg `.straightToScan` (kurze Begrüßung, Kamera sofort). *Wann besser:* wenn das erste Ergebnis noch schneller kommen soll; Region müsste dann später gefragt werden.
  - Antworten als Kacheln (`.tiles`) oder Fortschritt als Balken (`.bar`/`.segments`). *Wann besser:* bei wenigen, bildhaften Antworten (Zielfische).
- **Vorbereitet:** Schalter `entry`, `onboardingProgress`, `onboardingOptions`, `onboardingCentered`, `roadmap` (Plan als `.timeline`, umschaltbar auf `.cards`/`.stepper`) in `Recipe.swift`; Fragen in `AppRecipe.questions`.

### 11 · Zustimmung zur KI-Auswertung
![Zustimmung](../../docs/screenshots/Fangbuch-3-zustimmung.jpg)
- **Was er zeigt:** Vor dem ersten Foto „Kurz vorab: So wird dein Foto ausgewertet“ mit drei Karten: was gesendet wird (verschlüsselt, ohne Standort- und
  Kameradaten), Empfänger OpenAI („Wir speichern dein Foto nicht“), was auf dem iPhone bleibt (ohne Konto, Zustimmung im Profil widerrufbar);
  Knöpfe „Einverstanden, weiter zur Kamera“ und „Nicht jetzt“; „Ohne deine Zustimmung wird kein Foto übertragen.“
- **Nutzerziel:** Bewusst entscheiden, ob das Foto zur Auswertung das iPhone verlässt.
- **Warum so:** Apple verlangt die Zustimmung vor dem Senden an einen fremden KI-Dienst mit dessen Namen (Messlatte A21, Kern-Baustein).
  Ohne Zustimmung bleibt alles nutzbar, was ohne KI geht (Eintrag ohne Foto, Ampel).
- **Annahmen:** Der Kern-Text reicht inhaltlich – **tut er heute nicht ganz**: Er sagt „Gesendet wird dein Foto“, Bundesland, Zielfische und Notiz fehlen (FREIGABE.md Sperre 4).
- **Alternativen:** Es gibt **keine Entwurfsbilder** für die Zustimmung.
  - Kern-Variante `.rows` (schlichte Liste) oder `.panel` (eine Karte mit Trennlinien). *Wann besser:* passt ruhiger zum kartenarmen Messbrett-Stil; die heutigen Karten mit Symbol im Farbfeld sind eher ein KI-Standardmuster (SOLL.md „Kein KI-Look“).
  - Datenschutz-Satz an der Kamera oben statt unter dem Auslöser (`privacyLine: .belowTitle`). *Wann besser:* wenn er auffälliger sein soll.
- **Vorbereitet:** Schalter `consent` in `LayoutVariants` (heute nicht gesetzt, folgt der Bezahlseite: `.comparison` → Karten) und `privacyLine`.
  Ob der Kern einen eigenen Zustimmungstext je App erlaubt, ist zu prüfen (FREIGABE.md).

---

## Zusammenfassung „vorbereitet“
| Was | Wo | Umschaltbar auf |
|---|---|---|
| Grundstil (Farben, Linien, Ecken, Schrift) | `Sources/Style/FangStyle.swift` | jeder Stil aus `entwuerfe/v4/` durch Werte an einer Stelle |
| Menüleiste | `Recipe.swift` `shell: .dock` | `.quiet`, `.floating`, `.classic` |
| Bezahlseite | `paywall: .comparison` | `.calm`, `.timeline`, `.spotlight` |
| Zustimmung | `consent` (nicht gesetzt → Karten) | `.rows`, `.panel` |
| Fragebogen / Einstieg | `onboardingProgress: .counter`, `onboardingOptions: .rows`, `entry: .planThenMain` | `.bar`/`.segments`, `.tiles`, `.straightToScan`/`.planThenPaywall` |
| Analyse-Moment, Kamera-Rahmen, Plan | `discovery: .rings`, `captureFrame: .corners`, `roadmap: .timeline` | `.beam`/`.checklist`/`.calm`, `.rounded`/`.portrait`/`.none`, `.cards`/`.stepper` |
| Profil-Abo-Block | `profile` (nicht gesetzt → Liste) | `.card`, `.banner` |
| Obergrenze | `Sources/FairCap.swift` | alle sechs Werte an einer Stelle |
| KI-Dienst | `proxy` `PROVIDER = "openai"` | `anthropic` |
| Wetter | `project.yml` `FANGBUCH_WEATHERKIT` | aus |

Die Bildschirm-Alternativen (Anordnung) liegen nur als Entwurfsbild vor, nicht als Schalter im Code. Bei Bildschirmen mit großer
Unsicherheit (Menüleiste: Fangbuch in die Leiste; Ich: Block „Deine Daten“) wäre der nächste Schritt eine umschaltbare Variante (Regel Nr. 10).
