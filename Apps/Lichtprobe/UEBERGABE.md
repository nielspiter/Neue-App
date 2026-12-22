# Übergabe Lichtprobe (Foto-/Video-Bearbeitung, Projekt-id fotobearbeitung)

Stand 15.12.2026 ca. 03:35 Wien · Konto 2 · Chat „1 App-Programmierung › Foto-/Video-Bearbeitung (Teil 3)“ · Zweig `claude/fotobearbeitung-leitbild` (von hebc7k).

## Erledigt
- Leitbild CapCut (LEITBILD.md), Soll mit Nische und „Kein KI-Look“ (SOLL.md), APP.md.
- Entwürfe Runde 1: 5 Grundstile, 5 Bildschirme × 5 Varianten (entwuerfe/auswahl.html, frage.json, bilder/, Generator werkzeug/bauen.py).
- Zweitbewertung blind, Platz 1 je Bildschirm = Variante 2 (entwuerfe/bewertung.md), Verbesserungen eingearbeitet.
- cznay1: Projektseite-Datei, Entwurfs-Frage (erledigt, vorab freigegeben), Entscheidungen, Hürden, Stilregister, Video-Auftrag, Astra-Entwurfs-Auftrag in anfrage.txt.

- Bau begonnen: `Sources/Befund.swift` (Messung mit Vision/Core Image, feste Befund-Regeln, Korrektur-Vorschlag, Probestreifen 5 Stufen, Anwenden per CIFilter)
  und `Tests/BefundTests.swift` (8 Tests der Regeln). Noch nicht kompiliert (kein Mac; erst mit project.yml im Prüflauf). Schwelle Unschärfe (0,035) ist Annahme, mit Beispielfotos eichen.

- Teil 2 (14.12. abends): App gebaut – project.yml, Config, Recipe.swift (Kern-Varianten quiet/straightToScan/comparison), LichtprobeApp.swift (CoreRoot),
  Farbmischkopf.swift (alle Stilwerte zentral), Werkstatt.swift (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell Abzug, Beispielbild),
  Views: Licht (Befund-Zettel), Probestreifen, Serie (Filmstreifen bis 50, nur Voll), Archiv, Profil (Sprache). 128 Texte in 8 Sprachen, check_strings grün.
  Tests: BefundTests + WerkstattTests. `scripts/aktive_apps.txt` auf diesem Zweig um Lichtprobe ergänzt (sonst baut die CI die App nicht!).
- Prüflauf: GRÜN – CI-Lauf 49345355539 (Commit f9ff45e7, 2. Versuch), 13 Tests ohne Fehler. Vorher: Filtername straighten() berichtigt.
- TestFlight: Lauf 49398806171 scheiterte („Error Downloading App Information“): App-Eintrag bei Apple fehlt. Frage an den Inhaber koordination/projektseite/fragen/fotobearbeitung-appstore-eintrag.json + Hürde. apple-setup.yml auf diesem Zweig gestartet (legt die App-ID an). Sobald Antwort „Erledigt“: testflight.yml mit app=Lichtprobe erneut starten (gh api …/workflows/testflight.yml/dispatches, ref=claude/fotobearbeitung-leitbild).
- NAME GEWECHSELT: App heißt jetzt **Gradino** (marke/ENTSCHEIDUNG.md, Einigung Claude + Astra Runde 1), Symbol Stufen-G. Ordner/Bundle-ID bleiben „lichtprobe“. Früher: „Lichtprobe“ fiel nach SOLL.md 19:50 durch. Claude-Liste: marke/namen-claude.md (Platz 1 Aplomb). Astra-Auftrag frage-name-lichtprobe-1 in anfrage.txt (cznay1).
- Astra: OpenAI-Guthaben leer (HUERDEN.md „alle Apps (Astra)“) – Entwurfs- und Namensläufe brechen ab. Nach Aufladen: gegenlesen.yml per workflow_dispatch auf cznay1 starten.

- Teil 3 (15.12. nachts): DESIGN v2 nach Projektstandard (koordination/DESIGN_STANDARD.md, Auftrag 23:05/23:25): alte Entwürfe nach entwuerfe/alt/,
  neu werkzeug/bauen_v2.py → auswahl.html, bilder/ (A/B/C = Stufenlicht/Magentaprobe/Graukeil × 5 Bildschirme × 4), blinde Tafeln + schluessel-v2.json.
  Zweitprüfer blind: Graukeil 3,95, Stufenlicht 3,90 → Mischung „Stufenlicht v2“ eingebaut (Farbmischkopf.swift: Weiß, schwarzer Pillenknopf, Cyan nur Markierungen,
  Gelb nur gewählte Stufe, SF Pro, Radius 20; Recipe-Theme angepasst). Bezahlseite = Kern-Variante `.calm` (eigener Preiszettel bräuchte Kern-Haken).
  Astra-Auftrag frage-prio-design-gradino-v2-1 (Blindbewertung + 3 Astra-Grundstile) auf cznay1. Frage fotobearbeitung-entwuerfe-v2.json, Stilregister ergänzt.
  Astra-Entwurf-1 „Küstenabzug“ fällt nach Standard durch (Rosa-Papier). CI-Läufe nach Commits 3aea6dfa/3a561451 prüfen!

- 17.12. ~01:50 (Konto 1, jetzt Besitzer): „Alles richten“ lässt Farbstich unangetastet (Befund.istFarbe, vorschlag(mitFarbe:)),
  Probestreifen-Mitte bleibt der Farb-Vorschlag, Ergebnis-Zeile „gelassen“ (fertig.farbeGelassen, 8 Sprachen). Serie richtet Farbe weiter.
  CI-Lauf 49938562989 GRÜN (nach Neustart wegen fehlendem Mac-Rechner). Wecker für diese Sitzung NICHT angelegt (offen).

- 18.12. (Konto 1, Durcharbeiten bis TestFlight): Basis hebc7k übernommen; erster Start „Mit Beispielfoto ausprobieren“; Serie: „ansehen“ zuerst,
  gelbes Ausrufezeichen, Knopf „N ansehen“; Bildschirmfoto-Schalter (-openStreifen, -shotRichten, Beispiel-Serie) + `screenshots.txt`;
  `docs/store-texte.md` (8 Sprachen, Grenzen geprüft), `docs/lichtprobe/privacy.html` + `support.html` (Datenblatt: keine Daten erfasst),
  `BEGRUENDUNG.md` (je Bildschirm mit Alternativen), `VORSTELLUNG.md`. Commit c9ee978a: CI + Bildschirmfotos gestartet.

- 22.12. (Zugang 2, Auftrag koordination/pruefung-apps/Lichtprobe.md + design/Lichtprobe.md): Horizont und Wärme wirkten verkehrt herum
  (behoben, mit Gegenprobe in `Labor.horizont`), Belichtung rechnet linear, Schärfe neu in `Schaerfe.swift` (am Original, geeicht mit 29 gemeinfreien Fotos),
  Farbe nur auf grauen Flächen gemessen, Serie ändert Farbe nur mit Schalter „Farbe mitrichten“ und hat Trotzdem sichern/Weglassen/Probestreifen,
  Kopien behalten Datum, Ort, Farbraum und HEIC, Rechnen im Hintergrund, Ladefehler mit „Erneut versuchen“. EIN Baustein `Views/Streifen.swift`
  (lebender Probestreifen) auf Start und beim Bearbeiten; echte Beispielfotos (docs/beispielfotos-lizenzen.md). Neue Tests: `Tests/WirkungTests.swift`
  wenden Korrekturen wirklich an und messen nach. Offen: Bearbeitung direkt am Original (SOLL 1.6), Video (1.1).

- 22.12. Lauf 2 (Zugang 2, Auftrag koordination/pruefung-apps/nachpruefung/Lichtprobe.md): Messung neu. `Sources/Raster.swift` (Licht nach Verteilung statt
  Mittelwert, Farbe nur bei einigen Grauflächen), `Sources/Horizont.swift` (eigene Linien-Messung statt Vision), Gesicht nur bei Gegenlicht. Geeicht und
  getrennt geprüft: `docs/messung.md` (Zahlen, Grenzen), Prüfsatz in `Tests/Pruefsatz`. HDR-Zusatzbild bleibt erhalten (`Bildwerk.hdrBild`), Verluste (Live, Porträt,
  RAW, anderes HDR) stehen vor dem Sichern da. Teilen: Datei ohne Ort, entsteht erst beim Tippen, danach gelöscht. Sprachwechsel: Kern-Texte kommen über
  `AppRecipe.kernTexte`, Foto/Serie/Reiter liegen in `LichtprobeApp`. Beispielfotos haben ihren Befund wirklich (keine vorgegebenen Werte mehr).
  Bezahlseite: Beispiel „Für immer“ steht im Kern fest auf 19,99 €; Jahr/Monat im Rezept sind deshalb nur Platzhalter im selben Verhältnis. Kern bräuchte `sampleLifetimePrice`.

## Nächste Schritte (in dieser Reihenfolge)
0. ERLEDIGT 15.12. ~04:00: Astra-Runde 1 abgeholt, Einigung „Stufenlicht/Peillinie“ v2.1 (#006F91, Cyan-Knopf, Gelb nur Symbol) eingebaut – CI-Lauf prüfen!
   Motivproben ERLEDIGT (b424c024). Danach die „Offenen Bau-Punkte“ aus entwuerfe/bewertung.md (Farbstich nicht in Alles richten, Serie 5 prüfen, erster Start mit Beispiel). Alt: Astra-Ergebnis docs/qualitaet/gegenlesen/frage-prio-design-gradino-v2-1.md abholen, mit bewertung.md zusammenführen
   (Befund-Bildschirm: Zweitprüfer wollte „Nacheinander“ V3, gebaut ist Liste V2), Runde 2 falls uneinig, Platz 1 bauen, Verbesserungsliste aus bewertung.md einbauen.
1. TestFlight erneut, sobald der App-Eintrag da ist (koordination/projektseite/antworten/ prüfen). Höchstens 1 Upload je Tag.
2. (15.12.: Bezahlseite Kern `.calm`; Schriften jetzt SF Pro nach Standard, keine OFL-Schriften nötig.)
3. (erledigt 14.12.: Gradino) – offen nur: formale Marken-/App-Store-/Domain-Prüfung. Alt: sobald Astra wieder läuft, Ergebnis frage-name-lichtprobe-1 abholen, blind gemeinsam bewerten (bis 3 Runden), Marken-/App-Store-/Domain-Prüfung,
   dann Name zentral tauschen (AppRecipe.displayName, project.yml CFBundleDisplayName, InfoPlist.strings, Texte mit „Lichtprobe“), Symbol (icon_motif.py) neu.
   Bis dahin ersatzweise Blindbewertung durch einen Claude-Unter-Agenten möglich (als Annahme in entscheidungen/fotobearbeitung.md).
4. Astra-Entwürfe (frage-design-lichtprobe-entwurf-1) sobald Guthaben da; Abstimmung bis 3 Runden; Platz 1 ist vorab freigegeben.
5. Recherche: RECHERCHE.md (15.12.: 54 Bewertungen aus Suchauszügen, App Store DE/US, Hilfe, 8 Tests, Funktionsliste, 12 Lehren). Offen: Videos (Video-Chat), wörtliche Prüfung sobald apps.apple.com erreichbar. Lehren einarbeiten (Gratis-Grenze vorher zeigen, Streifen startet Mitte, Horizont erst nach Tipp).
6. Video bis 60 s (Version 1.1), Übersetzungen gegenlesen lassen, App-Store-Texte je Sprache, Bildschirmfotos (-seedDemo YES).

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Platz 1 (Runde 1) | 14.12.2026 (erledigt) |
| Astra-Abstimmung | 16.12.2026 |
| Erste Testversion (TestFlight) | 18.12.2026 |
| Alle 8 Sprachen + Rückmeldung eingearbeitet | 08.01.2027 |
| Einreichen bei Apple (nach Ja des Inhabers) | 20.01.2027 |
| Veröffentlichung im App Store | 27.01.2027 |
