# Zutatenklar: Übergabe

Stand 14.12.2026 (Nachfolger-Chat) · Konto 1, Chat „1 App-Programmierung › Zutatenklar“ · Zweig `claude/zutatenklar-leitbild` (von `claude/project-thread-hebc7k`,
Arbeit von Konto 2 aus `claude/zugang2-zutatenklar-nah` eingemischt: neue Oberfläche hinter Schalter, Einstellungs-Zeile, 168 Tests).
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-zutatenklar · Entscheidungen: `koordination/entscheidungen/zutatenklar.md` (cznay1).

## Wo es steht (14.12.2026, ca. 14:30 Wien)
- Bau Platz 1 im Code (SOLL.md Abschnitt 15): Start mit großer Kamera-Fläche, Leiste Prüfen · Verlauf · [Kamera] · Lexikon · Profil
  (neue Oberfläche ab Werk an), Ergebnis mit großem Urteil und zwei Gruppen, acht Sprachen (DE, EN, FR, ES, IT, PT, NL, PL),
  Sprachauswahl Profil → Sprache (`AppLanguageChoice` in `Sources/L10n.swift`), Test `LanguageChoiceTests`.
- Entwurfsseite Platz 1–4 veröffentlicht: https://claude.ai/artifact/Td6WuSyd21owJrV8UgoKR5 (Quelle `entwuerfe/`, Satz B von einem zweiten Modell).
- Leitbild fertig: `LEITBILD.md` (Yuka für Aufbau und Bedienung, TagHalal nur fachlich für Halal; Funktionsliste F1–F15).
- Videos beauftragt: `docs/leitbild/videos/auftraege.md` (cznay1), Block „Zutatenklar“ (4 Links). Auswertung kommt nach `docs/leitbild/videos/Zutatenklar/`.
- Offene Frage an Niels: `fragen/zutatenklar-leitbild` (Empfehlung gilt bis zur Antwort).

## Stand 14.12.2026 ca. 16:00 Wien
- Prüflauf grün (Lauf 49297224991: App gebaut, 175 Tests bestanden). `scripts/aktive_apps.txt` auf diesem Zweig = Zutatenklar (nicht in den Sammelzweig übernehmen).
- Entwurfs-Frage nach SOLL.md 15:40: `koordination/projektseite/fragen/zutatenklar-entwuerfe.json` (cznay1), erzeugt mit `entwuerfe/gen_frage.py`,
  Vorschau `entwuerfe/auswahl.html` (Stil umschaltbar). Empfehlung: Stil „Klar und kühl“, Varianten = bisheriger Platz 1.
- Stil „Klar und kühl“ als Theme umgesetzt (Recipe.swift `ink`/`signal`, serifenlos, AccentColor), noch ohne Prüflauf. App-Symbol noch alte Farben.

## Stand 14.12.2026 ca. 16:50 Wien (Konto 2 hat übernommen)
- Konto 2 übernimmt bis Mi 16.12. 9:00 Wien (Startauftrag `koordination/start-konto2/zutatenklar.md`, cznay1). Stündlicher Wecker
  „Wecker › Zutatenklar (stündlich)“ trig_01MSxVkqATyA4c3V3W5A7QZZ weckt „Zutatenklar (Teil 2)“ (session_017o49zBCvDi9w6N2AUzRd5T).
  Der alte Wecker trig_012dVNb8kEE7UeqKSU8DqSkn (weckt Teil 1, session_017o49zCF2zW1MK8LoGxYyBr) ließ sich nicht löschen; Teil 1 arbeitet bei
  diesem Wecken nicht mehr, sondern verweist auf Teil 2. Der Inhaber oder die Steuerung kann ihn löschen.
- Entwürfe Fassung 2 nach SOLL.md 16:30–18:15: `entwuerfe/gen_frage2.py` → `auswahl2.html`, Bilder `entwuerfe/bilder2/`, Frage
  `koordination/projektseite/fragen/zutatenklar-entwuerfe.json` (cznay1). 5 eigene Stile (Zutatenverzeichnis = Empfehlung, Kassenbon, Kreidetafel,
  Prüfstempel, Gewürzregal), im Stilregister eingetragen. Fassung 1 (`gen_frage.py`) bleibt erhalten.
- Platz 1 (Mittel Claude + blinder Unter-Agent, `entwuerfe/bewertung.md`): Start „Etikett-Rahmen“, Ergebnis „Angestrichene Zutatenliste“,
  Verlauf „Antworten zuerst mit Zählleiste“, Profil „Prüfauftrag als Formular“. Gegenproben: „klar andere App“, „Agentur“.
- Astra Runde 1 eingereicht (`frage-design-zutatenklar-1`, Antwort kommt nach `docs/qualitaet/gegenlesen/frage-design-zutatenklar-1.md` auf cznay1;
  Buchstaben-Zuordnung `entwuerfe/astra-zuordnung.json`; Verlauf-Bild dort ist noch die Fassung vor der Zählleiste). Protokoll `entwuerfe/abstimmung.md`.
- Code: `Sources/Design/ZKStyle.swift` (Farben, Linien 8/3/1, Schriften Archivo Narrow + Libre Franklin, Anmeldung zur Laufzeit, `ZKRule`, `ZKLabel`),
  Schriften in `Resources/Fonts/` (OFL), Theme in `Recipe.swift` auf Stil umgestellt (schwarz, 0 px, Linien statt Schatten, Block-Knöpfe, einfarbig),
  AccentColor schwarz/hell, Test `Tests/ZKStyleTests.swift`. NOCH NICHT KOMPILIERT (heute 3 Prüfläufe erreicht).

## Nächste Schritte
1. Prüflauf (erst ab 15.12. UTC, höchstens 3 am Tag): Push ohne [skip ci]; Fehler beheben.
2. Astra-Antwort lesen (sobald `frage-design-zutatenklar-1.md` auf cznay1 liegt): Buchstaben über `astra-zuordnung.json` zurückübersetzen,
   in `abstimmung.md` eintragen; bei Abweichung Stellungnahme oder Entwurf verbessern und Runde 2 (Zeile `frage-design-zutatenklar-2` mit
   Stellungnahme-Datei unter docs/qualitaet/gegenlesen/ → Erwiderung), höchstens 3 Runden; Ergebnis in Frage-JSON (`einigung`, `bewertung.astra`).
3. Bildschirme auf Platz 1 umbauen (Ablauf bleibt, nur Aussehen/Anordnung, Werte aus `ZKStyle`):
   - `Views/HomeView.swift`: Titel „Was steht drin?“ (ZKStyle.head), Etikett-Rahmen „Zutaten:“ mit schwerer Oberlinie als Kamera-Knopf,
     Prüfstreifen „Geprüft für: …“ (schwarzes Etikett links), „Zuletzt geprüft“ als Textzeilen mit Urteilswort rechts (keine Bilder, keine Karten).
   - `Views/ResultViews.swift`: großes Urteilswort in Stufenfarbe, je Ernährungsweise „nein/fraglich/ja“, gelesene Zutatenliste mit Textmarker
     (AttributedString, Hintergrund ZKStyle.marker) und Fußnoten 1–n, Fußnoten-Liste mit Grund, Wort „fraglich“ zusätzlich zur Farbe,
     unten zwei Knöpfe „Hersteller fragen“ (Rahmen) / „Nächstes Produkt“ (schwarz).
   - `Views/ShelfView.swift` (Verlauf): Kasten „Warten auf Antwort“ (Eintragen, Erinnern), Zählleiste je Urteil als Filter, Tabelle mit Datumsspalte.
   - `Views/ProfileScreen.swift`: Formular „Ich prüfe für“ mit Ankreuzfeldern (≥ 44 pt), Strenge als Zweiwahl mit Erklärsatz, Abo-, Sprach-Zeile, Datensatz.
   - Keine Emoji, keine Symbol-Kreise, keine runden Schatten-Karten (SOLL.md Abschnitt 16). Neue Texte DE+EN+6 Sprachen, `scripts/check_strings.py`.
4. Offene Punkte aus der Zweitprüfung: App-Symbol mit Textmarker-Motiv (`icon_motif.py`), Textmarker-Bewegung beim Auswerten, leere untere Hälften,
   dunkle Ansicht und große Schrift prüfen.
5. Danach Prüflauf grün → TestFlight (testflight.yml, App „Zutatenklar“). Video-Auswertung einarbeiten, sobald da.

## Meilensteine bis zur Veröffentlichung (Schätzungen „ca.“)
| Meilenstein | Datum | Status |
|---|---|---|
| Leitbild mit Funktionsliste | 14.12.2026 | erledigt |
| Video-Auswertung (Video-Chat) | ca. 16.12.2026 | wartet auf Video-Chat |
| Soll-Nachtrag + Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt |
| Entwürfe Fassung 2 + Abstimmung mit Astra | 14.–15.12.2026 | läuft (Runde 1 eingereicht) |
| Bau Platz 1 (Stil Zutatenverzeichnis) mit 8 Sprachen bis erste Testversion (TestFlight) | ca. 17.12.2026 | läuft (Theme steht, Bildschirme folgen) |
| Rückmeldung Inhaber am iPhone, zweite Runde | ca. 23.12.2026 | offen |
| Fachkundiges Gegenlesen Lexikon halal/koscher | ca. 08.01.2027 | offen (braucht Ja des Inhabers, ggf. Kosten) |
| Einreichung bei Apple (nur mit Ja des Inhabers) | ca. 15.01.2027 | offen |
| Veröffentlichung im App Store | ca. 22.01.2027 | offen |
