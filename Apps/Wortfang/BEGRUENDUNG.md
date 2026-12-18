# Pictolex (Ordner Wortfang): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/sprachen-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: `docs/screenshots/Wortfang-*.jpg` (Bildschirmfotos aus der echten App, gleicher Zweig).
Alternativen: `entwuerfe/v2/<bildschirm>-<variante>-<stil>.jpg` (Farbproben der Entwürfe im neuen leichten Stil), ältere Aufbau-Varianten
`entwuerfe/bilder/<bildschirm>-1…5.jpg` (1 = Nachzeichnung Duolingo, nie gebaut) und `entwuerfe/astra/<bildschirm>-a|b.jpg`.
Punkte der Aufbau-Varianten: `entwuerfe/bewertung.md`, Abstimmung mit Astra: `entwuerfe/abstimmung.md`.
Entscheidungsweg: `koordination/entscheidungen/sprachen.md`.

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | Fotos aus dem eigenen Alltag werden Lern-Szenen; tägliche Runde nach festem Plan (1–3–7–14–30 Tage), ohne Strafe | Duolingo-Klagen: Energie sperrt auch bei richtigen Antworten, Lehrbuch-Wortschatz (`LEITBILD.md` 4); Foto-Vokabel-Apps haben keinen Lernweg (`SOLL.md` 5); eigener Nutzen gegen Apple 4.3 (`SOLL.md` 3) | Kurs mit festen Lektionen wie Duolingo (besser für völlige Anfänger ohne Anlass) | Startpaket mit 12 Alltagsszenen je Sprache trägt die App auch ohne Kamera |
| Name | **Pictolex** | Einigung Claude + Astra Runde 2 (14.12.), in 8 Sprachen aussprechbar, „Bild“ + „Wort“ | Etivoca, Etinomi, Etiqo (`marke/namen.md`) | Name nur Anzeige-Text, Bundle-ID unverändert |
| Logo | Sucher-Ecken + mohnrote Wort-Marke auf Weiß (`marke/logo/v2/pictolex-mohn.png`) | Projektstandard Design: hell, kein dunkles Band/Etikett; zeigt die Kernhandlung (Ding im Sucher bekommt ein Wort); Blindprüfung 18.12.: alte Fassung 3/10, neue 6,5–7/10, nach der Prüfung Ecken dicker, Marke größer, Punkt entfernt | Schwarz (`v2/pictolex-tinte.png`, ruhiger, aber ohne Farbe 5/10), Blau (`v2/pictolex-blau.png`, im Blindtest knapp vorn 7/10, aber Blau ist bei anderen Apps belegt), altes Prägeband (`marke/logo/pictolex-icon.png`), Astra „Beschriftete Tasse“ (`marke/logo/astra-A.png`) | alle Fassungen liegen als Bild bereit, Zeichen-Skript `marke/logo/v2/zeichnen.py` |
| Grundstil | **„Mohn leicht“**: kühles Hellgrau `#F6F7F9`, weiße Karten (Radius 20, feine Linie), SF Pro, schwarze Pillen-Taste, eine Akzentfarbe Mohnrot `#D52B23` | Projektstandard Design des Inhabers (14.12., Cal-AI-Richtung); Mohnrot kommt aus dem ersten Logo; im Stilregister ist gesättigtes Mohnrot frei (Blau: Kilovia/Restitu/Lucevia, Schwarz: Homevia/Margino) | **Blau leicht** (Blindprüfung 7,5/10 vor Mohn 6/10, weil Rot beim Lernen nach „falsch“ aussehen kann – die Ursache ist behoben: Rot bedeutet in Pictolex nie „falsch“, siehe Tagesrunde), **Tinte leicht** (4,5/10, zu hart), altes „Prägeband“ (fällt nach dem Standard durch) | Schalter im Code: Startargument `-stil blau` bzw. `-stil tinte` (`Sources/Stil.swift`), Bilder `docs/screenshots/Wortfang-a-heute-blau.jpg`, `-a-heute-tinte.jpg`, `-a-tagesrunde-blau.jpg` |
| Bezahlmodell | Gratis: Startpaket, Tagesrunde, 3 Fotos zum Ausprobieren; Pictolex Plus 49,99 €/Jahr oder 8,99 €/Monat, 7 Tage gratis, kein Wochenabo | Duolingo Super US 83,99 $/Jahr, Babbel teurer (`SOLL.md` 14); ehrliche Bezahlseite (Messlatte Nr. 23) | 3 Fotos je Tag gratis statt 3 insgesamt (besser für Bindung; braucht Kern-Änderung, in `APP.md` als Wunsch vermerkt), niedrigerer Preis 39,99 € | Preise in App Store Connect änderbar ohne Code |
| Datenweg | Nur das Foto (verkleinert) + Lern-/Muttersprache über den eigenen Vermittler an den KI-Dienst; Vermittler speichert nichts; Wörter, Fotos, Fortschritt nur auf dem iPhone; Aussprache und Spracherkennung auf dem Gerät | Inhaber 14.12. 19:00 (nur Kernfunktion verlässt das Handy); Zustimmung vor dem ersten Foto | Abgleich über iCloud (CloudKit privat) für mehrere Geräte (`SOLL.md` 11, zweiter Schritt) | – |
| Sprachen | 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL) als Oberfläche und als Lernsprache, Sprachwahl im Profil | Inhaber 14.12. 04:30/04:40 | – | `Resources/*.lproj`, `Resources/Startpaket.json`, Store-Texte `docs/store-texte.md` |

## Einstieg (Fragebogen) – `docs/screenshots/Wortfang-1-begruessung.jpg`, `-1-fragebogen-sprache.jpg`, `-2-plan.jpg`
- **Ziel:** in unter einer Minute Lernsprache, Anlass, Niveau und Minuten je Tag festlegen; danach einen ehrlichen Plan sehen.
- **Warum so:** Duolingo fragt dasselbe (Leitbild P5), Kern-Fragebogen mit Zähler und Kacheln (Aufbau-Variante counter · tiles); Plan zeigt nur, was die App wirklich tut
  (keine Versprechen wie „fließend in 3 Monaten“). Annahme: Anlass „Reise“ ist häufig, deshalb führt er zum Reise-Datum im Profil.
- **Alternativen:** Einstieg direkt mit der Kamera (besser für Neugierige, schlechter, weil ohne Lernsprache kein Wort entstehen kann); Einstieg mit Probe-Runde wie Duolingo.
- **Vorbereitet:** Aufbau-Varianten des Kern-Fragebogens (`LayoutVariants.onboardingProgress/onboardingOptions` in `Sources/Recipe.swift`).

## Heute (Start) – `docs/screenshots/Wortfang-3-heute.jpg`, dunkel `-3-heute-dunkel.jpg`
- **Ziel:** in einem Tipp die Tagesrunde starten; sehen, wie viel heute dran ist und dass nichts bestraft wird; eigene Szenen und Reise im Blick.
- **Warum so:** Bewertung Platz 1 V2 (Mittel 87, `entwuerfe/bewertung.md`), Blindprüfung 18.12. erneut Platz 1 vor Astra-Layouts a/b („Merktreppe zeigt sofort, was die App
  besonders macht, klare Pillen-Taste“). Runde und „danach noch fällig“ ehrlich getrennt (Astra P0 Nr. 2). Zwei Markenzeichen: Merktreppe und Wort-Marken im eigenen Foto.
  Abstand zu Duolingo 6/6 sichtbar, 6/6 im Aufbau (kein Lernpfad).
- **Alternativen:** Abfahrtstafel (`entwuerfe/bilder/heute-3.jpg`, Mittel 85; besser bei vielen Szenen), Foto zuerst (`heute-4.jpg`; stärker emotional, Runde rutscht nach unten),
  Wochenzettel (`heute-5.jpg`), Astra 1-a/1-b (`entwuerfe/astra/heute-a.jpg`, `-b.jpg`; große Zahl „31 fällig“), Farbproben `entwuerfe/v2/heute-p1-mohn|tinte|blau.jpg`,
  Marktführer zum Vergleich (`heute-1.jpg`, nie gebaut).
- **Vorbereitet:** Farbwechsel per Schalter (siehe Grundstil); Untervarianten Merktreppe-Zahlen (zart getönt vs. voll gefärbt) als eine Zeile in `Sources/Views/Bausteine.swift`.

## Tagesrunde – `docs/screenshots/Wortfang-4-tagesrunde.jpg`, dunkel `-4-tagesrunde-dunkel.jpg`
- **Ziel:** 10–15 Aufgaben in 3–5 Minuten: Bild/Bedeutung → Wort, Hören, Satz legen, Paare, Tippen, Nachsprechen; Fehler kosten nichts.
- **Warum so:** Bewertung Platz 1 V2 „Karte aus der eigenen Küche“ (92): das eigene Foto mit Markierung macht die Aufgabe persönlich. Nach der Blindprüfung 18.12.
  zeigt die Wahl nur noch Mohnrot-Rahmen + zarte Tönung; nach „Prüfen“ grün = richtig, Graphit = noch nicht (nie Strafrot). Fehler kommen am Ende freiwillig noch einmal (Extra-Block).
- **Alternativen:** Karte umdrehen (`entwuerfe/bilder/runde-4.jpg`, 88; besser für reines Vokabel-Pauken), Satz aus Marken legen (`runde-3.jpg`), Hören und Lücke (`runde-5.jpg`),
  Astra 2-a (Hören zuerst), Farbprobe `entwuerfe/v2/runde-p1-*.jpg`.
- **Vorbereitet:** Aufgabenarten und Reihenfolge zentral in `RundenPlan.art` (`Sources/Lernlogik.swift`), eine Zeile je Wechsel.

## Fangen (Kamera und Ergebnis) – `docs/screenshots/Wortfang-9-fangen-ergebnis.jpg`, Zustimmung `-9-zustimmung.jpg`
- **Ziel:** Foto → fertige Szene in höchstens 3 Tipps; jedes Wort prüfen, ändern oder löschen; unsichere Wörter sichtbar.
- **Warum so:** Bewertung Platz 1 V2 „Nummern am Foto + Wortliste“ (91): Nummer im Bild ↔ Zeile in der Liste; Vertrauens-Bausteine des Kerns (Sicherheitsstufe,
  „bitte prüfen“ als zarte Pille). Zusätzlich feste Artikel-Prüfung auf dem iPhone (`Artikelpruefung` in `Sources/Lernlogik.swift`): eindeutig falsche
  Artikel (z. B. „il orario“, „la addition“, „der tisch“) werden automatisch „bitte prüfen“. Zustimmung vor dem ersten Senden (Kern). Kamera ist der Kern-Ablauf aller Apps (`ScanFlowView`).
- **Alternativen:** Marken direkt am Bild ohne Liste (`entwuerfe/bilder/fangen-3.jpg`; schöner, bei vielen Wörtern unübersichtlich), Text-Foto Zeile für Zeile (`fangen-4.jpg`),
  Wörterbuch-Einträge (`fangen-5.jpg`, 81), Astra 3-a/3-b.
- **Vorbereitet:** Kern-Varianten `captureFrame`, `consent`, `privacyLine` in `Sources/Recipe.swift`.

## Szenen – `docs/screenshots/Wortfang-5-szenen.jpg`, einzelne Szene `-6-szene.jpg`
- **Ziel:** eigene Szenen und Startpaket wiederfinden, nach Anlass gegliedert, „Für die Reise“ markieren.
- **Warum so:** Astra 4-b „Anlassindex“ gewann Runde 2 (88 vor eigener V2 85, `entwuerfe/abstimmung.md`); Filter als schwarze Pillen (Cal-AI-Art), Liste mit Vorschaubild.
- **Alternativen:** eigene V2 Registerkarten (`entwuerfe/bilder/szenen-2.jpg`), nach Orten gruppiert (`szenen-4.jpg`, 82; besser mit Ortsangaben, die wir bewusst nicht speichern),
  Kontaktbogen (`szenen-3.jpg`; besser für sehr viele eigene Fotos), Farbprobe `entwuerfe/v2/szenen-p1-*.jpg`.

## Wörter – `docs/screenshots/Wortfang-7-woerter.jpg`
- **Ziel:** Sammlung durchsuchen, Stand je Wort sehen, einzelnes Wort üben oder korrigieren.
- **Warum so:** Astra 5-b (Lexikon) + Merktreppe und Plan „heute / morgen / Woche“ (eigene V2, 91). Spickzettel je Wort (Artikel, Geschlecht, Mehrzahl, Regel).
- **Alternativen:** Fälligkeits-Streifen 30 Tage (`entwuerfe/bilder/woerter-3.jpg`), Wörterbuch A–Z (`woerter-4.jpg`), Etiketten-Wand (`woerter-5.jpg`).

## Ich (Profil) – `docs/screenshots/Wortfang-8-ich.jpg`
- **Ziel:** Lernausweis (Serie, Wörter, Sprachen), Reise-Datum, Sprache der App, Lernsprache, Abo, Datenschutz.
- **Warum so:** Astra 6-a gewann Runde 2 (92); Sprachwahl „Wie das iPhone“ + 8 Sprachen (Inhaber 14.12. 04:40). Reise-Datum steuert seit 18.12. den Reise-Modus:
  bis 60 Tage vor der Abreise kommen Wörter aus Reise-Szenen zuerst in die Runde.
- **Alternativen:** Einstellungs-Liste mit Kopfzahl (`entwuerfe/bilder/ich-3.jpg`, 85,5; nüchterner), Jahres-Kalenderblatt (`ich-5.jpg`), eigene V2 Lernausweis.

## Bezahlseite – `docs/screenshots/Wortfang-9-bezahlseite.jpg` (Kern, Aufbau „calm“)
- **Ziel:** ehrlich zeigen, was gratis bleibt, was Plus kostet, wann abgebucht wird, wie man kündigt.
- **Warum so:** Astra 7-a „Vertrag“ (`Sources/Views/VertragView.swift`) mit Abbuchungstag; kein Wochenabo (Messlatte Nr. 23); keine künstliche Verknappung.
- **Alternativen:** Zwei Spalten gratis/Plus (`entwuerfe/bilder/bezahl-3.jpg`, 84,5; schneller erfassbar), Zeitleiste zuerst (`bezahl-4.jpg`, 85,5), Preisschild (`bezahl-5.jpg`).
- **Vorbereitet:** Kern-Varianten `paywall: .calm | …` in `Sources/Recipe.swift`.

## App-Store-Auftritt
- Texte in 8 Sprachen: `docs/store-texte.md` (+ `store-texte.json`), Zeichen geprüft, Datenweg wie im Datenblatt, KI-Hinweis, keine fremden Marken.
- Bilder je Sprache: `docs/screenshots/Wortfang-s-<sprache>-heute.jpg` (+ `s-en-fangen`); Demo-Szene und Beispiel-Ergebnis stehen in der jeweiligen Sprache.

## Offen (bleibt nach TestFlight)
- Muttersprachler-Prüfung PT/NL/PL (Startpaket, Store-Texte) und Prüfliste 200 Alltagswörter je Lernsprache (Hürde KI-Wortqualität).
- Gratis-Fotos je Tag statt insgesamt (Kern-Wunsch, `APP.md`).
- Abgleich über iCloud (zweiter Schritt).
