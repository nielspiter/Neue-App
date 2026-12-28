# Übergabe Rezeptheft (Chat „1 App-Programmierung › Rezepte & Wochenplan“, ab 14.12. 16:15 Wien Konto 2) · Stand 14.12.2026

Auftrag: Startauftrag `koordination/start/rezepte.md` (cznay1) von „0 Projektsteuerung“ im Auftrag des Inhabers (14.12.2026).
Rezepte & Wochenplan, Rang 18 der Rangliste ohne Kapital, Projekt-id `rezepte` auf der Projektseite
(https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-rezepte). Leitbild ReciMe.

Arbeitszweig `claude/rezepte-leitbild` (von `claude/project-thread-hebc7k`). Commits nur `[skip ci]`; nichts unter `scripts/`
ändern; Kern nicht ändern; kein Wochenabo. Regeln nur lesen: `git show origin/claude/project-thread-cznay1:<Pfad>`.
Entscheidungen: `koordination/entscheidungen/rezepte.md` (cznay1).

## Stand 28.12.2026 (Funktion F1–F4, Zweig `claude/funktion-rezeptheft`, noch nicht übersetzt)
- FM1 Teilen-Erweiterung `RezeptheftShare`: legt Link oder Text in die App-Gruppe (`Shared/SharedInbox.swift`), die App liest beim nächsten Öffnen
  auf dem Weg des eingefügten Links (`AddRecipeSheet.readShared`), gleiche Gratis-Grenze.
  Was sich nicht laden lässt, öffnet sich nur einmal von selbst und wartet danach in „Neues Rezept holen“ (`SharedInbox.waiting`) auf Tipp oder Löschen;
  das Laden lässt sich abbrechen; selbst Getipptes kehrt nach einem geteilten Eintrag zurück (`AddFlow.openShared`, `finishShared`).
- Vor dem nächsten TestFlight bei Apple nötig: Kennung `com.nielspiter.rezeptheft.share`, App-Gruppe `group.com.nielspiter.rezeptheft` an beiden Kennungen
  (`scripts/asc_faehigkeiten.json` nennt sie noch nicht).
- FM2 Einstieg: eine Frage (Maße), keine Zwischenseite (`ReadyView` entfällt).

## Stand 24.12.2026 (Durchsicht vor dem Einreichen, noch nicht gebaut)
- Funktionen und Gestaltung an `entwuerfe/v3` und `LEITBILD.md` geprüft und nachgebessert: Zutaten lesen, Einkauf mit Rest-Mengen, Tageswechsel und Zeitzonen
  (`DayKey`), mehrere Timer mit Mitteilung (`Logic/CookTimers.swift`), Zutaten je Schritt (`Logic/StepIngredients.swift`), vollständiges Löschen (`AppReset`),
  neutraler Teller, Rückfragen vor dem Verwerfen, größte Schrift, Einzahl (`TN`). Fotos: `screenshots.txt`.
- Fassung 2: Widget (Teilen-Erweiterung siehe 28.12.). Rezepte, die nur im Video gesprochen werden, liest die App nicht (Texte sagen das).

## Stand
- 14.12.: `LEITBILD.md` (ReciMe; Recherche nur über Websuche, Apple- und ReciMe-Seiten hier gesperrt). Video-Auftrag mit 7 Links
  (cznay1 `docs/leitbild/videos/auftraege.md`), Auswertung steht aus (`docs/leitbild/videos/Rezeptheft/`).

- 14.12. (Nachfolger-Chat): `SOLL.md` + `APP.md` (Variante dock/segments/tiles/mittig/planThenMain/calm/rings/rounded/stepper/
  outlined/rounded-gradient/grouped/serif-heavy, Abstand ≥ 8 von 15; Preis 35,99 €/Jahr, 5,49 €/Monat; Datenblatt: nichts verlässt
  das Gerät). Entwurfs-Auftrag `entwuerfe/AUFTRAG.md` (8 Bildschirme), Satz A und Satz B (zweites Modell) in Arbeit.

- 14.12.: Entwürfe A/B, Rangliste, Entwurfsseite https://claude.ai/artifact/EAQrZcLwN5q7XJEGTMgqjE (Platz 1 fast überall „Heft“ A1,
  `entwuerfe/README.md`). Gebaut: Logik (`Sources/Logic`: Zutaten zerlegen/umrechnen/zusammenzählen, Gänge, Rezept-Leser JSON-LD + Text,
  Importer mit Apple-Texterkennung), Modelle, alle Bildschirme (`Sources/Views`), Tests (`Tests/RezeptheftTests.swift`), DE/EN,
  Datenschutz/Hilfe `docs/rezeptheft/`. Noch NIE kompiliert (kein Mac hier) → erster Prüflauf zeigt Fehler.
- Annahmen (Alles auf Auto): Bau mit Platz 1; keine KI für Video-Links; Teilen-Erweiterung erst Fassung 2.
- Aufgabe beim Inhaber: App-Eintrag bei Apple (`koordination/projektseite/fragen/rezepte-appstore-eintrag.json`), sonst kein TestFlight.

## Stand Konto 2 (14.12.2026, zuletzt ca. 18:00 Wien)
- Übernahme gemeldet. Startauftrag `koordination/start-konto2/rezepte.md` (cznay1). Wecker „Wecker › Rezepte & Wochenplan (stündlich)“ (Minute 17) weckt diesen Chat.
- Design: `entwuerfe/v2/` (5 Grundstile, 8 Bildschirme × 5 Varianten, nachgebessert nach Zweitprüfer `bewerter2.md`). Grundstil **Bonschiene**
  (Bonrot #D2241A, Edelstahlgrau #E4E7EA, Golos Text + JetBrains Mono, 0 px, Zackenkante), Platz 1 überall Variante 2. Stilregister eingetragen (cznay1).
- App: Bonschiene eingebaut (Commit cfaad7be: `Sources/Views/Bonschiene.swift` mit `Typo`/`Bon`, `Palette` neu, Schriften in `Resources/Fonts`, `UIAppFonts`,
  40 neue Textschlüssel in 8 Sprachen). Prüflauf 49326355473 (Stand cfaad7be) **grün** (Bau und Tests).
  Offen im Aussehen: Kern-Fragebogen/Bezahlseite nur umgefärbt; einige Auswahl-Listen noch rund; Plus-Blatt zeigt nur „Link gefunden“ (Zwischenablage-Abfrage).
- Astra (cznay1 `docs/qualitaet/gegenlesen/anfrage.txt`, Ergebnis jeweils `docs/qualitaet/gegenlesen/<name>.md`):
  `frage-design-rezepte-1` (blind, erste Fassung v2; Reihenfolge-Schlüssel `entwuerfe/v2/astra-schluessel.json`), `frage-design-rezepte-entwurf-1`
  (Astra entwirft selbst; HTML rendern nach `entwuerfe/astra/`), `frage-name-rezepte-1` (Namen + 3 SVG-Symbole). Alle warten (Läufe stauen sich).
- Marke (SOLL.md 19:40/19:50, Abschnitt 13 im Soll): „Rezeptheft“ fällt durch. Claude-Namen `marke/namen-claude.md`: 1 Cookrail, 2 Cookpass, 3 Dishrail
  (App-Store/Domains ungeprüft: itunes.apple.com und rdap.org hier gesperrt; Marke nur Websuche → nach Entscheidung Eintrag in `koordination/HUERDEN.md`).
- Recherche (SOLL.md 19:30): `recherche/` – 27 Videos (20 neu, an `docs/leitbild/videos/auftraege.md` angehängt), ca. 80 Quellen, 64 Stimmen, Funktionsliste 64
  (16 fehlen noch; wichtigste Lücken: Teilen-Erweiterung, Einkaufsliste teilen/exportieren, Sicherung/Import aus Paprika, Tags/Filter/Favoriten, „gekocht“-Anzeige
  und Plan verschieben). Achtung: ReciMe fasst Zutaten evtl. inzwischen zusammen (WhistleOut) → Vorsprung V1 prüfen (Video Nr. 14).

## Stand 15.12. ca. 05:00 Wien (neuester)
- Name **CookTab** (Claude + Astra einig); Anzeigename in der App gesetzt, Bundle-ID/Ordner unverändert. Hürde Markenprüfung in `koordination/HUERDEN.md`.
- Design v3 Runde 2 (Speise-Zeichnungen `Views/DishView.swift` + `Logic/DishArt.swift`, Einkauf-Verzweigung, Rückfrage-Knöpfe, Kochmodus hell) eingebaut: c3da0382, Prüflauf 49455828748 grün; danach 47713d3a (Wochenplan nach §6, lange Titel `FittedTitle`, festes Motiv `dishMotif`), Prüflauf 49478907275.
  Bekannt: Motiv bleibt beim späteren Umbenennen gleich (bewusst). Vorläufiger Platz 1 (Claude-Prüfer bestanden; Astra nachholen). Offen: Wochenplan nach §6, lange Titel über Zeichnung, Zeichnung wechselt in der Prüfansicht.
- **Astra-Guthaben leer** (15.12. ca. 02:50 UTC): gemeldet (GUTHABEN, Frage `astra-guthaben-1512`). Nachholen: `frage-design-rezepte-5`, `frage-logo-rezepte-1`
  (Zeilen stehen in anfrage.txt; nach dem Aufladen ggf. Lauf per workflow dispatch starten, wenn kein Lauf läuft).
- Symbol: Claude-Entwürfe `marke/claude/` (Empfehlung Symbol 3 „C mit Reiter“); gemeinsame Wahl nach Astras Antwort.

## Stand 15.12. ca. 04:00 Wien (gilt vor allem Älteren)
- Projektstandard Design (`koordination/DESIGN_STANDARD.md`, 14.12. 23:25) hat Vorrang: Bonschiene verworfen. Neu: `entwuerfe/v3/` Grundstil **Safranfaden**
  (#F6F7F9, weiße Karten, Systemschrift, Akzent Safran #F59614, schwarzer Pillenknopf); Platz 1 je Bildschirm aus den Runden 1–3 abgeleitet.
  Blindtest §4: Claude-Prüfer bestanden (`v3/blindtest-claude.md`), Astra `frage-design-rezepte-4` ausstehend; Astra-Eigenentwurf `frage-design-rezepte-entwurf-2` ausstehend
  → danach Blindwahl gemeinsam (bis 3 Runden). Akzentfamilie Orange liegt nah an einer anderen App (Register prüfen).
- App: helles Design eingebaut (4a2ea73e, `Views/Style.swift`, eigene Schriften entfernt). Prüflauf 49441339618.
- Name Runde 3: Claude-Prüfer CookTab 23 > MenuPin 22 > Dishtab 21 > Cookrail 20 (`marke/namen-r3-claude-blind.md`; CookClip existiert schon).
  Astra `frage-name-rezepte-3` ausstehend → Ergebnis übernehmen, Symbol (Claude ≥ 3 SVG + Astra), Eintrag HUERDEN.md (amtliche Markenprüfung).

## Stand 14.12. ca. 22:10 Wien
- Astra Runde 1 (`docs/qualitaet/gegenlesen/frage-design-rezepte-1.md`): einig 6/8 + Grundstil; Runde 2 als `frage-design-rezepte-2` eingereiht (Tafeln `eingabe/design-rezepte/r2/`).
  Runde 2 bereits in der App (Commit 5419cd05: Bon-Reiter-Menüleiste, Kochmodus mit Stand-Merken, Einkauf „Im Laden“, Kleinpunkte). `entwuerfe/abstimmung.md` führt die Runden.
- Katalog-Abgleich `recherche/katalog-abgleich.md` (45 Videos): V1 vorläufig bestätigt; 8 Funktionen eingebaut (bcd4b2d6). Teilen-Erweiterung = Fassung 2 (Aufgabe 41).
- Prüflauf 49387592778 (Stand 5419cd05) läuft – bei Rot Logs lesen, beheben.
- Bekannte Kleinigkeit: „Rezept einlesen“ im Plus-Blatt liest die Zwischenablage direkt → iOS fragt „Einfügen erlauben?“ (bewusst; PasteButton nur auf „Anderen Link eintippen“).

## Stand 23.12. (Konto 1, Besitzer)
- Antworten des Inhabers vom 20.12. übernommen: App-Eintrag „Später“ → TestFlight ruht, **nicht erneut fragen**; Astra-Guthaben „aufgeladen“.
- Astra-Aufträge `frage-design-rezepte-5` und `frage-logo-rezepte-1` stehen offen in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1)
  und laufen im nächsten Gegenlese-Lauf mit. Ergebnis gegen die eingebaute Wahl (Safranfaden, „C mit Reiter“) halten; nur bei
  klarem Befund nachbessern. Meldet OpenAI wieder `insufficient_quota`: abbrechen, nicht erneut anstoßen.
- Erledigt 23.12.: Astra-Symbol (eigene Wahl ebenfalls „C mit Reiter“, auf Safran; eingebautes bleibt, `marke/symbol-wahl.md`) und
  Astra-Design Runde 5 (**Einigung**, 0 hohe Einwände, 7/8 Platz 1; `entwuerfe/abstimmung.md`). Nächste Feinrunde: Einkaufszeilen kompakter
  (Herkunft aufklappbar), neutrales Ersatzbild für Rezepte ohne Motiv, „Unbekannt“-Zeile beim Prüfen, Texte (siehe abstimmung.md).

## Stand 17.12. (Konto 1, Besitzer)
- Design v3 „Safranfaden“ endgültig (Inhaber 17.12.: Astra-Ausfall ignorieren); Entwurfs-Ansicht `fragen/rezepte-entwuerfe-v2.json`.
- App-Symbol gewählt: „C mit Reiter“ (Blindprüfung Claude, `marke/symbol-wahl.md`), eingebaut.
- Mehrzahl der Stück-Einheiten („2 Tassen“) in 8 Sprachen.
- Prüflauf mit allen drei Änderungen gestartet; TestFlight wartet nur auf den App-Eintrag (`fragen/rezepte-appstore-eintrag.json`, Prio 1).

## Nächster Schritt (Konto 2, älter)
1. Prüflauf auswerten; Astra Runde 2 auswerten (Einigung? sonst Runde 3), `abstimmung.md` und Entwurfs-Frage aktualisieren.
2. Name: sobald `frage-name-rezepte-1.md` da ist, Claude- und Astra-Namen blind gemeinsam bewerten (Runde 2 an Astra), übernehmen, Markenidee, Symbol (Claude ≥ 3 SVG + Astras), Stil prüfen.
3. Astra-Entwürfe (`frage-design-rezepte-entwurf-1.md`) rendern nach `entwuerfe/astra/` und in die Abstimmung einbeziehen (SOLL.md 18:35).
4. Videos bis 75 (Video-Chat), bei 75 erneut gegen Katalog prüfen (SOLL.md 23:40).
5. TestFlight, sobald App-Eintrag bei Apple besteht (Frage `rezepte-appstore-eintrag`).

## Nächster Schritt laut Konto 1 (älter, 15:35 UTC)
1. Prüflauf 49300067646 (Commit 672a5a0b8): Bau-Job nie gestartet, nach 45 Min Mac-Wartezeit abgebrochen (kein Code-Fehler).
   Sobald die Mac-Warteschlange kurz ist (≤ 3 wartende Läufe): `gh api -X POST repos/nielspiter/Neue-App/actions/runs/49300067646/rerun-failed-jobs`.
   Rote Stellen beheben (höchstens ein Reparaturlauf), dann TestFlight (`testflight.yml`, App `Rezeptheft`), sobald der App-Eintrag besteht.
2. Neu (Aufträge 18:15/18:35): Astra-Abstimmung der Entwürfe (≥ 2 Astra-Varianten je Bildschirm, Blindprüfung „KI-Standard oder Agentur?“),
   Platz 1 danach ohne Rückfrage einbauen. Bisher gebaut: Platz 1 „Heft“ A1.
3. Kleinigkeiten: Polnisch-Genitiv bei „Habe ich immer“, Einheiten in der Mehrzahl („2 Tasse“).
4. `scripts/aktive_apps.txt` auf diesem Zweig nennt nur `Rezeptheft` – vor dem Einmischen in den Sammelzweig zurücksetzen.

## Meilensteine (Schätzung)
| Meilenstein | Datum |
| --- | --- |
| Leitbild fertig | 14.12.2026 (erledigt bis auf Video-Auswertung) |
| Soll und Entwurfsseite | ca. 15.12.2026 |
| Erste Fassung gebaut (offline geprüft) | ca. 18.12.2026 |
| Erste Testversion auf TestFlight | ca. 22.12.2026 |
| Rückmeldung eingearbeitet | ca. 8.1.2027 |
| Freigabe nach Messlatte + Ja des Inhabers | ca. 22.1.2027 |
| Veröffentlichung im App Store | ca. 5.2.2027 |

## Offene Fragen an den Inhaber (bis zur Antwort gilt die Empfehlung)
- `rezepte-ki-import`: Dürfen Links zu Videos (Instagram, TikTok, YouTube) zur Auswertung an die KI gehen, damit auch Rezepte
  ohne Text gespeichert werden? Empfehlung: zunächst nein, alles auf dem Gerät.
