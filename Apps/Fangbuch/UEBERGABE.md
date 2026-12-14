# Übergabe Fangbuch (Bau-Chat) · Stand 14.12.2026

Zuständig seit 14.12.2026 ca. 16:20 Wien: **Konto 2** (koordination/start-konto2/fangbuch.md, bis Mi 16.12. 9:00 Wien), davor ab ca. 14:00 Konto 1; davor Konto 2 (Chat „1 App-Programmierung › Fangbuch (Konto 2)“), übernommen von Konto 1
(Anweisung des Inhabers 14.12. 01:50, `koordination/SOLL.md` auf cznay1). Konto 1 hatte kein „ÜBERGEBEN“ gemeldet.

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`). Arbeitszweig `claude/fangbuch-leitbild`,
abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`. Commits nur mit `[skip ci]`; ein Prüflauf erst für die fertige Testversion.

## Erledigt
- Schritt 1–2: `LEITBILD.md` (Fishbrain, Abgleich ALLE ANGELN; App Store und Hilfe-Seiten waren in der Sitzung gesperrt → Teile „vermutet“).
- Schritt 3–4: Entwürfe `entwuerfe/` (Satz A eigener Chat, Satz B zweites Modell, Platz 1–4 je Bildschirm). Die Steuerung hat die
  Seite als Artefakt veröffentlicht: https://claude.ai/artifact/CoWm8N6rVBrknyTmrjRSYR. Wahl des Inhabers steht aus.
- Steuerung 14.12.: bis zur Wahl mit Platz 1 weiterbauen. Gebaut (offline geprüft: kernimport 0, check_strings OK; quellwaechter meldet
  2 Treffer, die auch auf dem Sammelzweig kommen: das Werkzeug erwartet „.reanalyze“ aus Wiederwert, Fangbuch hat diesen Wächter nicht):
  - Menü Heute · Gewässer · [Fang] · Beißzeit · Ich über die Kern-Leiste `.dock` (`Recipe.swift`, `RootView.swift`).
  - Neu `Views/WatersView.swift` (Gewässer-Liste, `CatchInsights.waterStats`, getestet) und `Views/BiteView.swift` (Beißzeit + Kalender;
    `BiteSection` aus den Rekorden herausgelöst, dort weiter benutzt).
  - `LogView`/`RecordsView` mit `embedded`, geöffnet aus „Ich“ (`ProfileScreen`, Navigationspfad). Bildschirmfoto-Kennungen
    `log|records|profile` → „Ich“ (`ScreenshotSupport.tabID`, `startLink`); neue Bilder `3-gewaesser`, `3-beisszeit`.

- 14.12. (Konto 2) Aussehen nach Platz 1 gebaut, offline geprüft (kernimport 0, check_strings OK, quellwaechter wie bisher 2 bekannte
  Treffer), **nicht kompiliert, kein Prüflauf**:
  - Start-A1 (`WaterView`): Datum, Knopf „Fang eintragen“ ganz oben (+ „ohne Foto“ und Gratis-Zähler), Am-Wasser-Zeile mit „Ändern“
    (Gewässer + Köder), Karte „Schonzeit heute · <Land>“ aus der geprüften Tabelle (`SeasonToday`, getestet; führt zum Kalender),
    letzte Fänge mit Ampel-Wort (`CatchRow(showsDecision:)`), darunter heutige Bilanz, Saisonziele, Tipp.
  - Fang-B2 (`CatchResultView`): Urteil oben, dann „1 · Art“, „2 · Länge“ (Messbrett + Selbst messen), „3 · Eintrag“; Foto flacher.
  - Fangbuch-A1 (`LogView`): Suche (`CatchInsights.search`, getestet), Filterreihe „Alle 41 · Hecht 9 …“ statt Menü,
    Tageszeile „Sonntag, 13. Dezember · Ammersee“. Tage ohne Fang fehlen (die App speichert keine Angeltage ohne Fang).
  - Statistik-B1 (`RecordsView`, Titel „Statistik“): drei Zahlen oben, Rekorde je Art mit Längenbalken (Schätzungen blass),
    Köder, Beißzeit mit Monaten.
  - Profil-A1 (`ProfileScreen`): Kopf „Dein Fangbuch · 41 Fänge · 9 Arten · seit Mai 2026“ (getestet), Gruppen Regeln (Region,
    Kalender, Erinnerung, Vereinsregeln), Fangbuch (Fangbuch, Statistik, Fangliste teilen, Abzeichen x von y), dann Zielfische,
    Köder und der Konto-Block des Kerns (`appSectionFirst: true`).
  - Leiste-A1 nicht umgesetzt: die Leiste kommt aus dem Kern (`.dock`); Goldrand am Plus hieße Kern ändern (für App-Zweige verboten).
- Projektseite (`koordination/PROJEKTSEITEN.md`): Konto 2 kann die Datenablage von Konto 1 nicht lesen („no such artifact or no
  access“). Antworten des Inhabers zum Fangbuch daher nur über die Meldungsdatei bzw. die Steuerung von Konto 1.

- 14.12. (Konto 1, Chat „1 App-Programmierung › Fangbuch“, Startauftrag koordination/start/fangbuch.md):
  - Sprachauswahl im Profil („Wie das iPhone“ + DE, EN, FR, ES, IT, PT, NL, PL), sofort wirksam (`Sources/L10n.swift`, Typ
    `FangLanguage` – der Kern hat selbst ein `AppLanguage`, gleicher Name gibt Kompilierfehler). Texte in allen 8 Sprachen.
  - `scripts/aktive_apps.txt` auf diesem Zweig um Fangbuch ergänzt, sonst baut die CI die App nicht.
  - Prüflauf grün (4. Lauf): https://github.com/nielspiter/Neue-App/actions/runs/49302502616 (Fehler davor: Namensgleichheit,
    ein Test erwartete Zander in Bayern am 1.3. offen – Tabelle sagt 15.2.–30.4. geschont, Test korrigiert).
  - TestFlight-Upload gestartet: https://github.com/nielspiter/Neue-App/actions/runs/49306274429
  - Testversion 1 auf TestFlight (Platz-1-Aussehen, Oliv): https://github.com/nielspiter/Neue-App/actions/runs/49306274429
  - Neue Entwurfsseite `entwuerfe/auswahl.html` (Auftrag 15:00): 5 Grunddesigns, 7 Bildschirme × 5 Varianten (Variante 1 =
    Nachzeichnung Fishbrain). Empfehlung je Bildschirm = bereits gebaute Variante; Grunddesign-Empfehlung „Seeblau und Signalorange“.
  - Grunddesign gebaut (`Recipe.swift` Theme, `AccentColor`, App-Symbol über `icon_motif.py` + `scripts/make_icon.py`
    „#2A63F0“ „#1238A8“). Prüflauf grün: https://github.com/nielspiter/Neue-App/actions/runs/49308088129
  - Testversion 2 (neues Grunddesign) zu TestFlight: https://github.com/nielspiter/Neue-App/actions/runs/49309863113
  - Frage an den Inhaber: koordination/projektseite/fragen/fangbuch-grunddesign.json (bis dahin Empfehlung).
  - Abweichung der Seite vom Bau: Fangbuch-Liste zeigt „Tage ohne Fang“ – die App speichert keine Angeltage ohne Fang (offen).

- 14.12. ca. 16:15 Wien: Store-Texte 8 Sprachen (`STORE.md`), Datenschutz-/Hilfeseite 8 Sprachen (Wetter/Standort über WeatherKit jetzt
  ehrlich genannt – vorher fehlte es), Bildschirmfotos je Sprache in `screenshots.txt`, Fotolauf gestartet
  (https://github.com/nielspiter/Neue-App/actions/runs/49311404075), Testversion 2 lädt noch (…/49309863113).
  Lastverteilung 18:05: Konto 1 sparsam, ein Schritt je Wecker; Konto 2 darf jederzeit übernehmen (dann hier „ÜBERNOMMEN“ eintragen).

## Offen (nächste Schritte, in dieser Reihenfolge)
1. Testversion 2 ist auf TestFlight (Lauf 49309863113 erfolgreich, 15:12 UTC). Fotolauf 49311404075 wartet seit 14:52 UTC in der
   Warteschlange (vermutlich kein freier Mac-Läufer/Budget) – Ergebnis prüfen, wenn er läuft (Fotos in docs/screenshots/, Sprachen sichtbar?).
2. Design-Abstimmung mit Astra (SOLL.md 17:45) inkl. „Kein KI-Look“ (18:15 B, Punkt steht in SOLL.md); Platz 1 danach sofort bauen
   (Vorab-Zusage des Inhabers 18:15 A, keine Frage mehr). Vorbereitet (Konto 2, 14.12. ~16:40 Wien):
   - Bilder der aktuellen Entwurfsseite gerendert: `entwuerfe/bilder/v2/<bildschirm>-<1..5>.jpg` (heute, fang, leiste, liste,
     statistik, beiss, ich; Variante 1 = Nachzeichnung Fishbrain, wird nie gebaut) und `grunddesign.jpg`.
     Neu rendern: `node Apps/Fangbuch/entwuerfe/shot.js <abs. Pfad auswahl.html> <abs. Ausgabeordner>` (Skript: Playwright, `.dev`-Elemente je `#s-<id>`).
   - Vor Astra laut 17:45 Schritt 1 erst selbst nachprüfen: Mindestabstand ≥ 4/6 (17:15), Aufbau ≥ 3/6 (17:30), Verbotsliste KI-Look
     (18:15 B: z. B. Symbol im farbigen Kreis vor jeder Zeile, 2×2-Kacheln, gleich runde Karten mit Schatten, zentrierte Leer-Zustände),
     Stilregister `koordination/STILREGISTER.md` (cznay1) um „Hauptelement Startbildschirm“ und „Diagrammart“ für Fangbuch ergänzen.
     Durchfallende Varianten in `auswahl.html` neu entwerfen, Bewertung A–F in `entwuerfe/bewertung.md`.
   - Astra-Lauf: Auftrag `docs/qualitaet/gegenlesen/eingabe/design-fangbuch-auftrag.md` + Bilder (≤ 16 je Lauf, also in Teilen) auf
     cznay1 ablegen und eine Zeile `design-fangbuch-1: <Auftrag> <Bilder…>` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1, fetch+rebase)
     – der Push startet „Konzept-Gegenlesen“ (.github/workflows/gegenlesen.yml). Kosten je Zeile in docs/qualitaet/kosten.md, Rahmen 40 $
     für alle Apps. Bis zu 3 Runden, Ergebnis in `entwuerfe/abstimmung.md`.
3. Offene Punkte aus STORE.md: Bezahlseite verspricht „∞“, der Vermittler hat keine faire Obergrenze – klären; Name/Marke, Preis (Inhaber).
4. Freigabe nach Messlatte, Einreichen nur mit Ja des Inhabers.
