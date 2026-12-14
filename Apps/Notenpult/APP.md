# NotaVolta (Arbeitsname Notenpult; Ordner `Notenpult`, Projekt „instrument“)

**Zweck:** Der Übe-Begleiter für die eigenen Noten. Notenblatt fotografieren, Notenpult teilt das Stück in Abschnitte
und schlägt ein langsames Starttempo vor; dann Abschnitt für Abschnitt üben mit Metronom und Tempo-Leiter
(sauber gespielt: +4, zweimal daneben: −4), Stimmgerät, Aufnahme zum Vergleich, Übe-Tagebuch mit Lehrer-Notizen und
Fahrplan bis zum Auftritt.

**Zielgruppe:** Wer schon ein Instrument spielt oder singt und Unterricht, Orchester, Chor oder ein Vorspiel hat,
dazu Wiedereinsteiger. Jedes Instrument. Kein Kurs, keine Liedbibliothek (Abgrenzung zum Leitbild Simply Piano).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Notenpult` / „Notenpult“ (Arbeitsname, Marke noch nicht geprüft) |
| Bundle-ID | `com.nielspiter.notenpult` |
| Proxy-ID | `sheetmusic` (`proxy/src/recipes/sheetmusic.ts`) |
| Abos | `notenpult.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `notenpult.premium.monthly` (4,99 €); **kein Wochenabo**. Preise sind Annahme (SOLL.md Abschnitt 4, Hürde „Preis festlegen“) |
| Gratis | 1 eigenes Stück (das Beispielstück zählt nicht), 1 Foto-Auswertung, Metronom, Stimmgerät, Tagebuch, Aufnahme (jeweils die letzte hörbar) |
| Plus | beliebig viele Stücke, Fahrplan bis zum Auftritt, Vergleich aller früheren Aufnahmen |
| Leitbild | Simply Piano (`LEITBILD.md`), Soll Fassung 1 (`SOLL.md`) |
| Menü | Pult · Stücke · [Noten fotografieren] · Tagebuch · Profil (Kern `TabShell`, Ausführung `quiet`) |
| Aufbau (Vorschlag, VARIANTEN.md trägt die Zeile ein) | Menü quiet · Fortschritt counter · Antworten rows · Titel links · Fragen → Plan → App · Bezahlseite calm · Analyse checklist · Rahmen portrait · Fahrplan timeline · Karten outlined · Knöpfe block, solid · Hintergrund plain · Schrift serif, heavy. Zustimmung rows, Datenschutz-Satz unter dem Titel, Profil list |
| Aussehen | Nur über `Sources/NotenpultStyle.swift` (`NotenpultStyle.current`). Vorläufig: Papier Weiß, Text #161616, Akzent Zinnoberrot #E0401F, Knopf-Fläche #C8361A (weiße Schrift 5,3:1; #E0401F hätte nur 4,3:1), Linien 0,5–1,5 pt, Ecken 2 pt, Überschriften und Ziffern mit Serifen. Nach der Wahl des Grundstils nur dort austauschen |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache („Wie das iPhone“ + 8), sofort wirksam |

## Eigener Nutzen (Apple 4.3)
- Arbeitet mit dem Notenblatt, das auf dem Pult liegt (bis 4 Seiten), für jedes Instrument und jede Stimme.
- Takt-Streifen: das Stück als Notenlinien mit Taktstrichen, jeder Abschnitt ein Kästchen (gefüllt sauber, schraffiert
  wackelig, leer offen). Tempo-Leiter als Treppe vom Start- zum Zieltempo.
- Feste Übe-Regel auf dem Gerät (`TempoLadder`), keine KI-Bewertung des Spiels.
- Fahrplan bis zum Auftritt: offene Abschnitte auf die Tage verteilt, wackelige und schwere zuerst, letzter Tag Durchspielen.
- Stimmgerät mit deutschen Notennamen (H/B), Do-Re-Mi in FR/ES/IT/PT, Bes/B in NL, Kammerton 430–450 Hz.

## Datenblatt
- Zur Auswertung (nach Zustimmung, an den KI-Dienst über den Proxy, nichts gespeichert): **nur die Fotos der Noten**,
  dazu Instrument und Niveau aus dem Fragebogen/Profil und der freiwillige Satz an der Kamera.
- Nur auf dem iPhone: Stücke, Übe-Stand, Tagebuch, Lehrer-Notizen (JSON in „Application Support/Notenpult“),
  Aufnahmen (Dateien in „Application Support/Notenpult/Takes“), Notenfotos des Stücks (verkleinerte JPEG in
  „Application Support/Notenpult/Pages“, für die Rahmen auf dem Foto und den Ausschnitt beim Üben; werden mit dem Stück gelöscht), Einstellungen. Stimmgerät und Metronom rechnen nur auf
  dem Gerät. Kein Konto, kein Server-Speicher.
- `PrivacyInfo.xcprivacy`: Fotos (App-Funktion, nicht verknüpft), UserDefaults CA92.1. Zwecktexte Kamera und Mikrofon in 8 Sprachen.
- Datenschutz- und Hilfeseite: `docs/notenpult/privacy.html`, `support.html` (Name, Anschrift, E-Mail noch eintragen).

## Startargumente für Bildschirmfotos
`-seedDemo YES` (Clementi Sonatine op. 36 Nr. 1 mit Übe-Stand, Auftritt in 12 Tagen, eine Woche Tagebuch),
`-startTab pieces|diary|profile`, `-shotOpen practice|metronome|tuner`, `-shotDiary progress`, `-app.language fr`.
Liste: `screenshots.txt`.

## Wünsche an den Kern
- Sprache der App an den Kern geben (z. B. `AppLanguage.override`): Kern-Texte und die Sprache der KI-Auswertung folgen
  heute der Sprachliste des iPhones. Notenpult setzt bei der Wahl im Profil `AppleLanguages` der App; das wirkt erst nach
  einem Neustart (Hinweis steht im Profil).
- Bezahlseite aus einem Vollbild-Blatt heraus öffnen: `core.isPaywallPresented` erscheint hinter einem offenen
  `fullScreenCover`. Notenpult zeigt dort `PaywallView` selbst (Üben, Ergebnis, Fahrplan).

## Offene Punkte
- Nur in der CI übersetzbar: Swift wurde hier nicht kompiliert (kein Mac). Erster CI-Lauf prüft Bau und Tests.
- Grundstil (5 Entwürfe + Astra) steht aus; bis dahin der vorläufige Stil oben.
- Metronom-Klick, Stimmgerät und Aufnahme nur am echten iPhone prüfbar (Simulator ohne echtes Mikrofon-Signal).
- Beispiel-Antwort `Resources/DemoSheetMusic.json` (Demo-Modus ohne Proxy, Ergebnis-Bildschirmfoto) ist deutsch;
  das Beispielstück auf dem Pult ist in allen 8 Sprachen.
- Name/Marke, Preise, VARIANTEN-Zeile, Abos in App Store Connect (Inhaber, `docs/EINRICHTUNG.md`).
- App-Symbol vorläufig (`icon_motif.py`: Notenlinien mit Takt-Streifen und Pult-Kante).
