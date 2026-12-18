# NotaVolta – Vorstellung (Ordner Notenpult, Projekt „instrument“)

Stand 18.12.2026 · Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` · Entscheidungsweg: `koordination/entscheidungen/instrument.md`
(Zweig `claude/project-thread-cznay1`) · Bildschirmfotos: `docs/screenshots/Notenpult-*.jpg` · App-Store-Texte: `STORE.md` · Testversion: siehe unten.

## Was die App kann
- **Die eigenen Noten üben, jedes Instrument:** Notenblatt fotografieren (bis zu 4 Seiten). NotaVolta erkennt Tonart, Takt, Tempo-Angabe und Zahl der Takte,
  markiert vermutlich schwere Stellen und teilt das Stück in Abschnitte (Takte 1–8, 9–16 …) – als Rahmen direkt auf dem eigenen Notenfoto.
- **Tempo-Treppe:** Jeder Abschnitt beginnt langsam. Sauber gespielt → 4 Schläge schneller, zweimal daneben → eine Stufe zurück. „Sauber“ gilt erst im Zieltempo.
- **Pult als Start:** heute dran, z. B. „Takte 9–16, Ziel ♩ 120“, das heutige Tempo groß, der Abschnitts-Streifen (sauber/wackelig/offen) und ein Knopf zum Üben.
- **Üben mit dem eigenen Notenausschnitt**, Metronom eingebaut, nach jedem Durchgang ehrlich „sauber“ oder „nochmal“; Aufnahme eines Durchgangs zum Vergleich.
- **Fahrplan bis zum Vorspiel (Plus):** Woche für Woche das Ziel-Tempo je Abschnitt, eine Puffer-Woche zum Durchspielen, unter zwei Wochen Tag für Tag.
- **Gratis für alle:** Metronom mit Tap-Tempo, Stimmgerät (Kammerton einstellbar), Tagebuch mit Minuten, Tempo und der Notiz aus dem Unterricht, ein eigenes Stück.
- **Ehrlich bezahlen:** Plus 4,99 €/Monat oder 29,99 €/Jahr mit 7 Tagen gratis (Annahme, Ihr Ja fehlt noch), kein Wochenabo – der Marktführer kostet ca. 170 $/Jahr.
- **Daten:** Nur die Notenfotos gehen zur Auswertung (nichts gespeichert); Tagebuch, Aufnahmen, Stimmgerät und Metronom bleiben auf dem iPhone. Kein Konto.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprach-Blatt im Profil, hell und dunkel, große Schrift.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | Simply Piano (Marktführer) nur als Gegenbild: keine Kurse, sondern die eigenen Noten | Hauptwunsch in den Bewertungen: „eigene Stücke aus dem Unterricht üben“ – und Apple will einen eigenen Nutzen |
| Name | NotaVolta | „Volta“ = Wiederholungsklammer: jede saubere Wiederholung bringt weiter; Claude und Astra einig |
| Logo | Wiederholungszeichen + blaue Tempo-Treppe, leicht gezeichnet | Motiv war die gemeinsame Wahl, jetzt in den Farben des Grundstils |
| Aussehen | Stil „Kammerton“: kühles Hellgrau, weiße Flächen, klares Blau, Schrift Readex Pro | Einigung Claude + Astra nach Runde 2; passt zu Ihrem Design-Standard (leicht, ein Akzent) |
| Bildschirme | je Bildschirm Platz 1 der Abstimmung (1-2, 2-2, 3-3, 4-2, 5-2, 6-3, 7-4) | bei 2, 6, 7 und beim Stil hat Claude in Runde 2 Astras Begründung übernommen |
| Fahrplan | in Wochen mit Puffer statt Prognose | eine Prognose würde Genauigkeit vortäuschen |
| Preis | Monat/Jahr, Werkzeuge gratis | ehrlicher Nutzen ab Tag 1 |

## Was vorbereitet ist, falls Sie etwas anders wollen
- **Stil „Volta“** (Weiß, Tomatenrot) ist fertig gebaut – ein Wechsel ist eine Zeile (Bild `Notenpult-14-alt-volta-pult.jpg`).
- **Fahrplan Tag für Tag** statt in Wochen – fertig gebaut (Bild `Notenpult-15-alt-fahrplan-tage.jpg`).
- Je Bildschirm drei weitere Entwürfe als Bilder in `entwuerfe/v2/bilder/` (Kammerton, Volta, Pianissimo).

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt instrument)
1. ~~App-Eintrag in App Store Connect anlegen~~ – erledigt (18.12.), danke.
2. Preis bestätigen, Markenprüfung „NotaVolta“, Anbieter-Angaben in der Datenschutzseite, später Ihr Ja zum Einreichen.

## Testversion
Die App ist in TestFlight: auf dem iPhone die App „TestFlight“ öffnen, dort erscheint „NotaVolta“ (Apple prüft neue Testversionen
meist innerhalb weniger Minuten bis Stunden, bevor sie dort auftauchen).

## Stand TestFlight
- 18.12.2026: Erste Testversion hochgeladen (Lauf 50271923599, erfolgreich): Stil Kammerton, Wochen-Fahrplan, Sprach-Blatt.
- 18.12.2026: Zweite Testversion hochgeladen (Lauf 50295418743, erfolgreich) mit den Feinheiten aus der Blindprüfung: Beispiel-Notenfoto, Titel auf „Üben“, Hauptknopf in der Stückliste, Zustand „offen“ kräftiger.
