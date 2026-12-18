# NotaVolta (Ordner Notenpult): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/instrument-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: `docs/screenshots/Notenpult-*.jpg` (gleicher Zweig, aus dem Simulator der CI, Liste `screenshots.txt`).
Alternativen als Bilder: `entwuerfe/v2/bilder/<Stil>/<Bildschirm>-<Variante>.jpg` (Claude: Volta, Kammerton, Pianissimo; je Bildschirm Variante 1 = so macht es
der Marktführer, 2–4 = eigene), Astra-Entwürfe `entwuerfe/v2/html/<nr>-a/-b.html`, ältere schwere Runde `entwuerfe/alt/v1/`.
Abstimmung: `entwuerfe/abstimmung.md` (Claude + Astra, Einigung nach Runde 2). Entscheidungsweg: `koordination/entscheidungen/instrument.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | **Übe-Begleiter für die eigenen Noten, jedes Instrument**: Notenblatt fotografieren → Abschnitte, Starttempo, schwere Stellen → üben mit Tempo-Treppe, Metronom, Stimmgerät, Tagebuch, Fahrplan bis zum Vorspiel | Marktführer Simply Piano bringt nur eigene Kurse für Klavier; meistgewünscht in den Bewertungen: „eigene Stücke aus dem Unterricht üben“, „ehrlichere Rückmeldung zum Tempo“ (`LEITBILD.md` 3); Apple 4.3: klar andere Nische | Lern-App mit eigenen Kursen wie Simply Piano (Lizenz- und Inhaltskosten, kaum Abstand für Apple 4.3); reines Stimmgerät/Metronom (zu wenig eigener Nutzen) | – |
| Name | **NotaVolta** | Einigung Claude + Astra Runde 1; „Volta“ = Wiederholungsklammer in den Noten – jede saubere Wiederholung bringt weiter; in 8 Sprachen aussprechbar; Websuche ohne gleichnamige App | Takto (frei, aber nüchtern), Ripeto (Verwechslung mit „Repeto“), Notenpult (nur deutsch) – `marke/namen-claude.md` | Name nur in `CFBundleDisplayName`, `app.name`-Texten und `Recipe.config.displayName`; Ordner/Bundle-ID bleiben `Notenpult` |
| Logo | **Wiederholungszeichen + Tempo-Treppe**, Fassung Kammerton (`marke/logo-kammerton.svg`): Hellgrau, feine Notenlinien, blaue Treppe | Motiv = Einigung Claude + Astra (`marke/logo-gemeinsam-1.svg`); neu gezeichnet nach DESIGN_STANDARD (leicht, Akzentfarbe des Grundstils) | Schwarz/Zinnober schwer (`logo-gemeinsam-1.png`; zu wuchtig), Astra-Logos 1–3 (`marke/logo-astra-*.png`), Claude-Logos 1–3 | alle als SVG/PNG in `marke/`; App-Symbol = `Resources/Assets.xcassets/AppIcon.appiconset/icon.png` |
| Grundstil | **Kammerton**: kühles Hellgrau #F3F5F8, weiße Flächen, Blau #2A62EB führt, Dunkelgrau = sauber, Bernstein = wackelig, Schrift Readex Pro (große leichte Ziffern), Ecken 16, keine Schatten | Einigung Claude + Astra nach Runde 2 (`entwuerfe/abstimmung.md`): klarere Zustandsfarben als Volta, kein Orange wie der Marktführer; erfüllt DESIGN_STANDARD (hell, leicht, ein Akzent, keine Serifen, keine Versal-Etiketten) | **Volta** (Weiß, Tomatenrot, Mona Sans – wärmer, näher an Cal AI), **Pianissimo** (Violett/Rosa – weicher, aber im Blindtest „KI-Look“), Astra: Aqua Clara, Rubin, Nordlicht | Volta fertig im Code (`NotenpultStyle.volta`), Umschalten mit Startargument `-stil volta` (Bild `Notenpult-14-alt-volta-pult.jpg`); ein endgültiger Wechsel = eine Zeile in `NotenpultStyle.current` |
| Bezahlmodell | **Gratis**: 1 eigenes Stück (+ Beispielstück), Metronom, Stimmgerät, Tagebuch, Tempo-Treppe. **Plus** 4,99 €/Monat oder 29,99 €/Jahr, 7 Tage Probezeit: unbegrenzt Stücke, Fahrplan, Aufnahmen-Vergleich. Kein Wochenabo | Simply Piano ca. 170 $/Jahr ist die Hauptklage; Werkzeuge gratis = ehrlicher Nutzen ab Tag 1; Messlatte Nr. 23 (kein Wochenabo) | Nur Jahresabo (mehr Umsatz, weniger fair), Einmalkauf ca. 19,99 € (planbar, aber kein laufendes Geld für die KI-Auswertung) | Preise in App Store Connect änderbar; Grenze `AppRecipe.freePieces`; **Preis ist Annahme** (`koordination/FUER_NIELS_AM_ENDE.md`) |
| Datenweg | Nur die Notenfotos (bis 4 Seiten) + Instrument/Niveau gehen zur Auswertung über den eigenen Vermittler (`proxy/src/recipes/sheetmusic.ts`), dort nichts gespeichert. Tagebuch, Aufnahmen, Stimmgerät, Metronom, Fotos der Stücke nur auf dem iPhone | Projektregel (nur Kernfunktion verlässt das Handy), Datenblatt in `Recipe.swift`, `PrivacyInfo.xcprivacy`; kein Konto nötig | Alles auf dem Gerät mit Apple-Texterkennung (kann keine Noten lesen); Konto mit Abgleich (später über iCloud, SOLL 8) | – |
| Sprachen | 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) + Sprach-Blatt im Profil | Inhaber 14.12. | – | `Resources/*.lproj`, `L10n.swift` |

## 1 Begrüßung und Fragebogen – `Notenpult-1-begruessung.jpg`, `Notenpult-1-fragebogen-instrument.jpg`
- **Ziel:** in wenigen Tipps sagen, welches Instrument, wie lange schon, wie viele Minuten am Tag – und verstehen, dass die App mit den *eigenen* Noten arbeitet.
- **Warum so:** Kern-Fragebogen (`OnboardingFlow`, Aufbau `rows` + Zähler), wie beim Marktführer vertraut (F6: Fragebogen vor der Bezahlseite wird gelobt). Fragen nur, was der Plan wirklich braucht (Instrument → Tempo-Vorschläge und Stimmgerät, Minuten → Übeplan). Annahme: Erwachsene und Jugendliche mit Unterricht.
- **Alternativen:** Sofort zur Kamera ohne Fragen (schneller, aber Starttempo und Instrument wären geraten); Video-Einstieg wie Simply Piano (passt nicht: wir haben keine Kurse).
- **Vorbereitet:** Fragen in `AppRecipe.questions` – Reihenfolge und Texte ohne Bildschirm-Code änderbar.

## 2 „Dein Übe-Plan“ (nach dem Fragebogen) – `Notenpult-2-plan.jpg`
- **Ziel:** in drei Schritten zeigen, wie NotaVolta arbeitet (fotografieren → Treppe hinauf → Tagebuch), und dass Werkzeuge gratis sind.
- **Warum so:** Kern-Einstieg `planThenMain`; eine echte Tempo-Treppe als Bild statt Werbegrafik (Markenzeichen 2), ehrlicher Satz „gratis: ein Stück, Metronom, Stimmgerät, Tagebuch“.
- **Alternativen:** Bezahlseite direkt danach wie Simply Piano (mehr Umsatz, aber gegen „ehrliche Bezahlseite“); gar keine Plan-Seite (schneller, weniger Verständnis).
- **Vorbereitet:** `PlanView` in `ProfileScreen.swift`; Einstieg im Kern umschaltbar (`LayoutVariants.entry`).

## 3 Pult (Start) – `Notenpult-3-pult.jpg`, dunkel `-13-pult-dunkel.jpg`, Französisch `-11-pult-franzoesisch.jpg`, größte Schrift `-12-pult-groesste-schrift.jpg`
- **Ziel:** sofort sehen, was heute dran ist (welcher Abschnitt, welches Tempo), und mit einem Tipp losüben.
- **Warum so (Platz 1 v2 1-2 „Streifen-Kopf“, einig Claude + Astra Runde 1):** oben das Stück mit Tonart · Takt · Takte, darunter der **Abschnitts-Streifen** (Markenzeichen 1: runde Balken nach Taktzahl, Dunkelgrau = sauber, Bernstein = wackelig, hell = offen, gewählter mit blauem Ring, Legende darunter – Zustand nie nur über Farbe). Dann „Heute dran: Takte 9–16, Ziel ♩ 120“ mit dem **heutigen Tempo groß und leicht** rechts und der **Tempo-Treppe** (Markenzeichen 2). Metronom und Stimmgerät als Pillen, ein blauer Hauptknopf „Takte 9–16 üben“. Abstand zum Marktführer in 5 von 6 Aufbau-Punkten (kein Kurs-Pfad, keine Lektions-Karten, keine Sterne). Annahme: Wer übt, will zuerst das Tempo wissen.
- **Alternativen:** 1-3 „Tempo-Treppe als Held“ (`entwuerfe/v2/bilder/Kammerton/1-3.jpg`; besser für Nutzer, die vor allem schneller werden wollen), 1-4 „Abschnitts-Leiter“ (`1-4.jpg`; besser bei sehr langen Stücken mit vielen Abschnitten), 1-1 Nachzeichnung Simply Piano (Lernpfad, verworfen). Untervarianten: Streifen als Notensystem mit Kästchen (Volta, `Notenpult-14-alt-volta-pult.jpg`).
- **Vorbereitet:** frühere Anordnung (Treppe unter Überschrift) liegt im Code als Zweig `!Stil.stripPills` in `PultView.swift` und erscheint mit `-stil volta`.

## 4 Notenblatt-Auswertung – `Notenpult-4-ergebnis.jpg`, Zustimmung `-4b-zustimmung.jpg`
- **Ziel:** auf dem eigenen Notenfoto sehen, wie NotaVolta das Stück einteilt (Rahmen je Abschnitt, gestrichelt = vermutlich schwer), Angaben prüfen und den Übeplan übernehmen.
- **Warum so (Platz 1 v2 2-2 „Foto mit Rahmen“, Einigung Runde 2):** Astras Argument „meine Noten, meine Abschnitte, mein Übeplan“ – das echte Notenblatt ist das stärkste Zeichen gegen Apple 4.3 und gegen KI-Look. Kästchen Tonart/Takt/Tempo/Takte, Satz „Wir schlagen N Abschnitte vor“, „Angaben korrigieren“. Ehrlichkeit (Astra-Auflage): Tempo aus „Allegro“ wird als *geschätzt* gekennzeichnet, schwere Stellen als *vermutlich*. Vor der ersten Auswertung die Zustimmung zur KI-Auswertung (Kern, Apple 5.1.2).
- **Alternativen:** 2-4 „Foto mit Blatt“ (Ergebnis als Blatt über dem Foto; Claude-Favorit Runde 1, besser auf kleinen iPhones), 2-3 „Tempo zuerst“ (besser für Fortgeschrittene, die nur das Tempo brauchen). Bilder `entwuerfe/v2/bilder/Kammerton/2-*.jpg`.
- **Vorbereitet:** ohne veröffentlichtes Proxy-Rezept (Rahmen-Koordinaten) zeigt die App statt der Rahmen den Abschnitts-Streifen – das ist zugleich die einfache Alternative.

## 5 Üben – `Notenpult-5-ueben.jpg`
- **Ziel:** einen Abschnitt im richtigen Tempo üben und nach jedem Durchgang ehrlich sagen „sauber“ oder „nochmal“.
- **Warum so (Platz 1 v2 3-3 „Noten groß“, einig Runde 1):** oben der Ausschnitt des eigenen Notenfotos, darunter die große Tempo-Ziffer mit Metronom, Protokoll der Durchgänge (Haken = sauber, Pfeil = nochmal, mit Text), zwei große Knöpfe unten in Daumenreichweite. Titel des Abschnitts in voller Breite, Stückname und Übe-Zeit klein darunter (Blindprüfung 18.12.: neben dem Stücknamen brach der Titel um). Regel der Treppe: sauber → +4, zweimal nochmal → −4, „sauber“ erst im Zieltempo. Der Marktführer hört über das Mikrofon zu; Bewertungen klagen über ungenaue Erkennung bei Akkorden – wir lassen den Menschen urteilen (jedes Instrument, auch Gesang).
- **Alternativen:** 3-2 „Tempo in der Mitte“ (besser ohne Notenfoto), 3-4 „Treppe groß“ (besser zum Motivieren, weniger Platz für Noten). Bilder `entwuerfe/v2/bilder/Kammerton/3-*.jpg`.
- **Vorbereitet:** Aufnahme eines Durchgangs zum Selbstvergleich (Plus) liegt im selben Bildschirm (`TakesBlock`).

## 6 Metronom und Stimmgerät – `Notenpult-6-metronom.jpg`, `-6b-stimmgeraet.jpg`
- **Ziel:** ohne zweite App Tempo halten und stimmen (Kammerton 430–450 Hz einstellbar).
- **Warum so:** als halbe Seite vom Pult aus (ein Tipp, SOLL 3), Tap-Tempo, Taktart aus dem Stück; Stimmgerät hört nur auf dem iPhone zu (nichts wird übertragen). Nebenleitbild GuitarTuna: großer Zeiger, Ton groß – übernommen, aber leicht gezeichnet.
- **Alternativen:** eigene Menüpunkte (mehr Gewicht, aber 6 Tabs); Vollbild (besser auf dem Notenpult, verdeckt aber den Plan).
- **Vorbereitet:** Blatt kann auf `.large` gezogen werden (Detents in `RootView`).

## 7 Stücke – `Notenpult-7-stuecke.jpg`
- **Ziel:** alle fotografierten Stücke mit Stand (sauber/wackelig/offen) und nächstem Auftritt.
- **Warum so (Platz 1 v2 4-2 „Ruhige Liste“, einig Runde 1):** Liste mit kleinem Streifen je Stück statt Kurs-Kacheln (kein 2×2, kein KI-Muster); Gratis-Grenze ehrlich im Text. „Neues Stück fotografieren“ ist der einzige kräftige Knopf (Blindprüfung 18.12.: vorher zu schwach, die Seite hatte keinen klaren nächsten Schritt).
- **Alternativen:** 4-3 „Fokus-Stück“ (besser bei nur 1–2 Stücken), 4-4 „Nach Auftritt sortiert“ (besser für Musikschüler mit Vorspiel-Terminen). Bilder `entwuerfe/v2/bilder/Kammerton/4-*.jpg`.
- **Vorbereitet:** Sortierung ist eine Zeile in `PiecesView`.

## 8 Tagebuch – `Notenpult-8-tagebuch.jpg`
- **Ziel:** Minuten der Woche, Einheiten je Tag mit erreichtem Tempo, Notiz aus dem Unterricht.
- **Warum so (Platz 1 v2 5-2 „Woche und Einheiten“, einig Runde 1):** große leichte Minutenzahl, feine Wochenbalken, darunter Tage mit Einheiten; Serie nur als Satz („3 Tage in Folge“), kein Flammen-Symbol. Lehrer-Notiz als eigener Eintrag.
- **Alternativen:** 5-3 „Tempo-Verlauf“ (Linie je Abschnitt; besser für Fortgeschrittene), 5-4 „Tag für Tag“ (Kalender; besser für Eltern, die nachsehen). Bilder `entwuerfe/v2/bilder/Kammerton/5-*.jpg`.
- **Vorbereitet:** Umschalter „Tagebuch / Fortschritt“ oben im Tagebuch.

## 9 Fortschritt und Fahrplan bis zum Auftritt – `Notenpult-8b-fortschritt.jpg`
- **Ziel:** bis zum Vorspiel wissen, was diese Woche zu schaffen ist – ehrlich, ohne falsche Vorhersage.
- **Warum so (Platz 1 v2 6-3 „Fahrplan-Zeitachse“, Einigung Runde 2):** „noch 41 Tage“, oben „Erledigt“ (nur Abschnitte, die **im Zieltempo** sauber sind – Astra-Auflage), dann je Woche die Ziel-Tempi („Takte 9–16 auf ♩ 92 · 17–24 auf ♩ 80“), die laufende Woche als weiße Fläche, die letzte Woche als **Puffer** („ganz durchspielen, einmal vor Publikum“), unten groß das Datum des Auftritts. Die Ziele steigen gleichmäßig vom heutigen Stand bis zum Zieltempo in der vorletzten Woche (auf Stufen der Treppe; Rechnung `WeekPlan`, Tests `testWeekPlan*`). Ab 14 Tagen in Wochen, darunter Tag für Tag (bei 10 Tagen sind Wochen zu grob – Annahme Claude). Plus-Funktion.
- **Alternativen:** 6-2 „Countdown und Tempo-Leisten“ mit Prognose (Claude-Favorit Runde 1; verworfen, weil die Prognose Genauigkeit vortäuscht), 6-4 „Fünf Tempo-Treppen“ (besser bei wenigen Abschnitten), Tag-für-Tag-Liste (`Notenpult-15-alt-fahrplan-tage.jpg`; besser kurz vor dem Auftritt). Bilder `entwuerfe/v2/bilder/Kammerton/6-*.jpg`.
- **Vorbereitet:** Tag-für-Tag-Fassung im Code (`PlanSteps`, Startargument `-plan days`); Grenze `WeekPlan.minimumDays`.

## 10 Profil und Sprache – `Notenpult-9-profil.jpg`, `-9b-sprache.jpg`
- **Ziel:** Instrument, Minuten, Erinnerung, Kammerton, Sprache, Abo, Datenschutz – vorhersehbar an einem Ort.
- **Warum so (Platz 1 v2 7-4 „Sprach-Blatt“, Einigung Runde 2):** vertraute Einstellungsliste (Astra: „Profil braucht Vorhersehbarkeit“); die Sprache als Zeile mit aktuellem Wert, Auswahl als Blatt mit „Wie das iPhone · jetzt Deutsch“ und den 8 Sprachen in eigener Schreibweise. Kern-Teile (Abo, Daten löschen, Hilfe) aus `CoreSettingsView`.
- **Alternativen:** 7-2 „Gruppierte Einstellungen“ (dichter), 7-3 „Instrument und Uhrzeit groß“ (Claude-Favorit Runde 1; persönlicher, aber unruhiger). Bilder `entwuerfe/v2/bilder/Kammerton/7-*.jpg`.
- **Vorbereitet:** die frühere Auswahl-Liste (`Picker`) ist eine Zeile Rückbau in `ProfileScreen.swift`.

## 11 Bezahlseite – `Notenpult-10-bezahlseite.jpg`
- **Ziel:** ehrlich zeigen, was gratis bleibt und was Plus bringt; Monat oder Jahr, 7 Tage Probezeit, jederzeit kündbar.
- **Warum so:** Kern-Bezahlseite `calm` (keine Countdown-Uhr, kein vorausgewähltes teureres Angebot, kein Wochenabo – Messlatte); Text sagt klar „Metronom, Stimmgerät, Tagebuch bleiben gratis“. Simply Piano verlangt ca. 170 $/Jahr – unser Jahrespreis ist ein Bruchteil.
- **Alternativen:** Kern-Varianten `comparison` (Tabelle gratis/Plus; besser bei vielen Plus-Funktionen), `timeline` (Zeitleiste der Probezeit) und `spotlight` (farbiger Kopf, Kacheln; mehr Werbung). Preise: nur Jahr (29,99 €) oder Einmalkauf.
- **Vorbereitet:** Variante ist eine Zeile in `AppRecipe.theme.layout.paywall`.

## Offene Punkte (bei Niels, `koordination/FUER_NIELS_AM_ENDE.md`)
App-Eintrag in App Store Connect (Bundle `com.nielspiter.notenpult`, Name NotaVolta), Abo-Produkte `notenpult.premium.monthly/yearly` und Preis, Markenprüfung NotaVolta, Einreichen bei Apple.
