# Listinta (Ordner Zutatenklar): Begründung je Bildschirm, mit Alternativen

Stand 17.12.2026 · Konto 1 · Zweig `claude/zutatenklar-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Zutatenklar-*.jpg` (Zweig wie oben). Alternativen: `entwuerfe/` (Bilder in `entwuerfe/bilder2/`,
umschaltbare Vorschau `entwuerfe/auswahl.html` und `auswahl2.html`). Entscheidungsweg: `koordination/entscheidungen/zutatenklar.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | Zutatenliste fotografieren, Einstufung je Ernährungsweise (halal, koscher, vegetarisch, vegan), kein Barcode, keine Punktzahl | Hauptklage beim Marktführer Yuka: Produkte fehlen, v. a. Importware (`LEITBILD.md` 3); Diät-Warnungen dort nur gegen Geld (Videos V24, `LEITBILD.md` 4a) | Barcode-Datenbank (besser, wenn eine freie Halal-Datenbank existierte – gibt es nicht verlässlich) | – |
| Name | **Listinta** | Einigung Claude + Astra blind (26/30 und 25/30), in 8 Sprachen aussprechbar, beschreibt die Liste | „Zutatenklar“ (nur deutsch verständlich), weitere Vorschläge in `marke/` | Interner Name/Bundle-ID unverändert, Umstellen = nur Texte |
| Logo | „L mit Fußnoten-Stern“ (`marke/logo-astra-r2-5.svg`) | Blind Platz 1 (21,5 vor 20,5), greift die Fußnoten der Ergebnisseite auf | `marke/logo-claude-A.svg`, `logo-claude-B.svg`, `logo-astra-r1-*.svg` | alle SVGs liegen bereit |
| Grundstil | **„Leicht“**: kühles Hellgrau `#F6F7F9`, weiße Karten, Systemschrift, Mandarine `#F2610D` als einzige Akzentfarbe | Projektstandard Design des Inhabers (14.12., Cal-AI-Richtung); Blindtest v3: hell und sauber, aber noch gleichförmig | Stil „Zutatenverzeichnis“ (Schwarz/Linien, stärker eigen, aber schwerer), „Klar und kühl“ (Kobalt), weitere in `entwuerfe/auswahl.html` / `auswahl2.html` | Farben zentral in `Sources/Design/ZKStyle.swift` – ein Wechsel ist eine Datei |
| Bezahlmodell | 10 Prüfungen gratis, dann Abo (Jahr 19,99 € mit 7 Tagen gratis, Monat 2,99 €); Lexikon, Herstellerfragen, Verlauf immer frei | Kritik an Yuka: Warnungen nur gegen Geld; ehrliche Bezahlseite (Projektregel) | „Zahle, was du willst“ wie Yuka (besser für Reichweite, schlechter planbar) | Preise in App Store Connect änderbar ohne Code |
| Datenweg | Nur Foto (+ Sprache, Region, zufällige Kennung) über eigenen Vermittler an den KI-Dienst; Urteil rechnet das iPhone; Profil verlässt nie das Gerät | Ernährungsweise verrät die Religion → nie verschicken (`APP.md`) | Urteil auf dem Server (schneller änderbar, aber Profil müsste mit) | – |
| Sprachen | 8 Sprachen + Sprachwahl in der App | Inhaber 14.12. | – | `Resources/*.lproj`, `lexicon.<code>.json` |

## Start (Prüfen) – `docs/screenshots/Zutatenklar-3-pruefen.jpg`
- **Ziel:** in einem Tipp zur Kamera; sehen, wofür geprüft wird; offene Herstellerfragen und zuletzt Geprüftes.
- **Warum so:** Leitbild F1 (Yuka öffnet im Sucher), aber ohne Kamera-Erlaubnis beim ersten Öffnen; große Foto-Fläche als einziger Blickfang
  (Blindtest v3 Nr. 3: früher vier gleich laute Karten → jetzt Chip-Leiste „Geprüft für“ und Listen ohne Rahmen). Annahme: Nutzer prüfen meist im Laden, ein Tipp reicht.
- **Alternativen:** Sucher sofort im Start (`entwuerfe/bilder2/start-sucher.png`; besser für Vielprüfer, schlechter beim Erststart),
  Etikett-Rahmen (`start-etikett*.png`; stärker eigen, schwerer), Frage-Start (`start-frage.png`), Zeitungsstil (`start-zeitung.png`), Marktführer zum Vergleich (`start-yuka.png`).
- **Vorbereitet:** alte Oberfläche mit schwebendem Knopf per Startargument `-newSurface NO` (`Sources/NewSurface.swift`).

## Kamera – Kern-Bildschirm (`ScanFlowView`, nicht app-eigen)
- **Ziel:** bis zu 3 Fotos (Liste, Rest der Liste, Siegel), Zustimmung vor dem ersten Senden. **Warum:** Kern-Ablauf aller Apps, geprüft.
- **Alternative:** Ergebnis als halboffenes Blatt direkt über der Kamera wie Yuka (Videos V5, V20) – braucht eine Kern-Änderung, vorgemerkt.

## Ergebnis – `docs/screenshots/Zutatenklar-4-ergebnis-passt-nicht.jpg`, `-fraglich.jpg`, `-unvollstaendig.jpg`
- **Ziel:** sofort sehen: passt / fraglich / passt nicht – und warum, je Zutat.
- **Warum so:** Urteil als getönte Fläche ganz oben (Blindtest v3 Nr. 1); darunter die Zutatenliste *wie gelesen* mit Textmarker und Fußnoten
  (eigenes Markenzeichen, Vergleich mit der Packung möglich); je Zutat eine Hauptaktion „Ich weiß mehr“, „Im Lexikon“ und „Nachfragen“ als Textlinks (Blindtest v3 Nr. 2).
  Nie „ist halal“, kein religiöses Urteil (Apple 1.1/4.1, Projektregel). Annahme: die Fußnoten-Nummer genügt als Verbindung Text ↔ Begründung.
- **Alternativen:** Kacheln je Ernährungsweise (`erg-spalten.png`; besser bei 3–4 Ernährungsweisen), Ampelband oben (`erg-band.png`; am schnellsten im Laden),
  Stempel (`erg-stempel.png`), Marktführer zum Vergleich (`erg-yuka.png`).
- **Vorbereitet:** Stilvarianten der angestrichenen Liste `erg-markiert-s1…s4.png`.

## Verlauf – `docs/screenshots/Zutatenklar-6-regal.jpg`, dunkel `-9-regal-dunkel.jpg`
- **Ziel:** wiederfinden, offene Herstellerfragen beantworten, filtern.
- **Warum so:** „Warten auf Antwort“ zuerst (eigener Vorsprung: Herstellerfrage), Zählleiste je Urteil als Filter (Bewertung Mittel 4,53, `entwuerfe/bewertung.md`),
  Urteil als Pille. Zählleiste bricht nie mitten im Wort um (behoben 16.12.).
- **Alternativen:** Strichliste mit Datumsspalte (`verl-strich.png`, Mittel 4,35), Kalender (`verl-kalender.png`), Regal-Kacheln (`verl-regal.png`), Marktführer (`verl-yuka.png`).

## Lexikon – `docs/screenshots/Zutatenklar-5-lexikon.jpg`
- **Ziel:** E-Nummern und Zutaten nachschlagen, ohne Netz und ohne Abo, mit Stand und Quelle.
- **Warum so:** Yuka sperrt die Suche hinter Premium (Video V20) → bei uns frei (Vorsprung). Helle E-Nummer-Pille, Einstufung je Ernährungsweise (16.12.).
- **Alternative:** Kachel-Raster nach Gruppen (besser zum Stöbern, schlechter zum gezielten Suchen).

## Profil – `docs/screenshots/Zutatenklar-7-profil.jpg`
- **Ziel:** Ernährungsweisen, „Bei unklarer Herkunft“ (als fraglich anzeigen / vorsorglich ausschließen), einzelne Themen, Sprache, Abo.
- **Warum so:** Formular mit Ankreuzfeldern (Bewertung Platz 1 „Prüfauftrag als Formular“, Mittel 4,6); Abo-Bereich kommt aus dem Kern.
- **Alternativen:** Liste (`prof-liste.png`), Satz-Form (`prof-satz.png`), Zettel (`prof-zettel.png`), Marktführer (`prof-yuka.png`).

## Bezahlseite – `docs/screenshots/Zutatenklar-8-bezahlseite.jpg` (Kern, Aufbau „Zeitleiste“)
- **Warum so:** ehrlich (Preis und Probezeit sichtbar, Kündigung erklärt), kein Wochenabo (Messlatte Nr. 23). **Alternative:** Preisauswahl „Zahle, was du willst“.

## Eigenes Formelement (Blindtest v3 Nr. 4, 18.12.)
- Der Textmarker aus der gelesenen Zutatenliste kehrt als Leuchtstift-Strich unter den Abschnittstiteln wieder (Start, Ergebnis).
  **Warum:** trennt Listinta sichtbar von GainPlate, ohne neue Farben. **Alternative:** Fußnoten-Zahlen als Zeichen in Überschriften (ruhiger, weniger erkennbar).
- Verlauf mit mehr Zeilenabstand (Nr. 5); Profil liegt im Kern und bleibt unverändert.

## Mehrsprachige Etiketten (18.12.)
- Die Zutaten-Tabelle erkennt neben DE/EN auch die übersetzten Namen (FR, ES, IT, PT, NL, PL) und übliche Mehrzahlformen bei Aromen.
  **Warum:** Hauptnutzen ist Importware; ein italienisches „Aromi“ darf nicht als unbekannt gelten. Store-Bilder je Sprache mit übersetzten Beispielprodukten.

## Offen (in `UEBERGABE.md` geführt)
- Fachkundiges Gegenlesen der Zutaten-Tabelle halal/koscher (braucht Ja des Inhabers, ggf. Kosten) → `koordination/FUER_NIELS_AM_ENDE.md`.
