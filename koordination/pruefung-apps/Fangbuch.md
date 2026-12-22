# Funktionsbericht Fangbuch („Finmetra“)
Zweig claude/fangbuch-leitbild · geprüfter Stand 03c456869 (App-Code 85660b013, vor dem Bauen) · 22.12.2026 · Belege: Quelltext, 60+ vorhandene Tests (CI 50097701297), Fotos vom 17.12.
**Urteil:** Erkennung, Ampel und Fangbuch sind echt. Nicht tragbar: Grün für Arten, die gar nicht in der Tabelle stehen; Eintrag ohne Foto erfindet „30 cm, selbst gemessen“; keine Sicherung; Gewässername wird mitgeteilt; Erinnerungsschalter bleibt an, obwohl nichts geplant ist.

**„2 abgeschaltete Teile“ = Fehlalarm.** Beide Treffer sind das Feld „Fisch zurückgesetzt“ (`released … = false`): Models.swift:196, CatchResultView.swift:28. Nichts ist abgeschaltet.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Fisch per Foto bestimmen, Verwechslungsarten | Fishbrain, SOLL | geht (KI-Güte ungeprüft) | Foto 4-fangkarte; testDemoDecodes |
| Länge aus Foto nur mit Bezug, nachmessen | SOLL | geht | testNoReferenceMeansNoLength |
| Ampel Schonmaß/Schonzeit aus Tabelle | SOLL, FishVerify | halb | 5 von 16 Ländern, Rules.swift:88; Fehler siehe P1 |
| Unbekannte Region | Auftrag | geht | „Regeln nicht geprüft“, testOtherRegionsAreNotVerified |
| Art nicht in Tabelle | Auftrag | **Schein** | Rules.swift:78 `unlistedIsFree` → „Darf mit“ (BW, HE, NI, NW) |
| Quelle, Fassung, Prüf- und Ablaufdatum | SOLL | geht | testExpiredTableGivesNoAnswer |
| Schonzeit-Kalender, Jahresband | SOLL | halb | „offen“ auch ohne Aussage zum Gewässer (SeasonPlanView:131) |
| Schonzeit-Erinnerungen | SOLL | **halb/Schein** | Schalter bleibt an bei Ablehnung (SeasonPlanView:97), kein Nachplanen nach dem letzten Termin |
| Vereinsregel | SOLL | geht | testClubRuleStricterWins; bleibt nach „Alle Daten löschen“ stehen (P8) |
| Beißzeit aus eigenen Fängen | Fishbrain BiteTime | geht, Vorhersage fehlt (ehrlich beschriftet) | testBiteWindows; „deine beste Zeit“ schon ab 1 Fang (P6) |
| Wetter beim Speichern | Fishbrain | geht im Code, am Gerät ungeprüft | CatchWeather.swift:96 echter Apple-Dienst, keine Festwerte; sonst Handeingabe |
| Wassertemperatur, Pegel | Fishbrain Pro | fehlt | nirgends versprochen |
| Karte eigener Fangplätze | Fishbrain Kern | fehlt | Ort ging ohne Wetterantwort verloren (CatchWeather.swift:108) (P2, P7) |
| Fremde Fänge, Tiefenkarten, Gemeinschaft | Fishbrain | fehlt bewusst | LEITBILD: privat, kein Konto |
| Gewässerliste, Köder je Gewässer, Route | Fishbrain BiteGuide | geht | testWaterGuide |
| Fang ohne Foto, ohne Netz | HookBook, Auftrag | halb | Vorgabe Hecht/30 cm gilt als gemessen, kein Bundesland, kein Bild (ManualEntryView:18) |
| Fangbuch, Suche, Filter, Ändern, Löschen | alle | halb | Wischen löscht ohne Rückfrage; Datum/Notiz nicht änderbar; Suche nennt Notiz |
| Rekorde, Köder-Statistik, Abzeichen | Fishbrain PB | geht | testRecordsBaitsAndExport |
| Fangliste teilen | Angel App | halb | nur laufendes Jahr; Fußzeile nennt ein „Lineal-Symbol“, das es nicht gibt |
| Sichern/Wiederherstellen, Tabelle ausgeben | HookBook | **fehlt** | keine Datei-Ausgabe im Code |
| Teilen ohne Ort | Auftrag | **falsches Versprechen** | Kommentar „ohne Ort“, aber `shareText` enthält Gewässer (Models.swift:232) |
| Alle Daten löschen | A17 | halb | Vereinsregeln, Zähler-Reste bleiben (ProfileScreen:191) |
| Bezahlseite | Messlatte | halb | „Jeder Fang bestimmt und gemessen“ stimmt nicht (25/Tag, Länge nur mit Maßband); Beispielpreis 29,99 statt 24,99 € |
| 8 Sprachen umschaltbar | Entscheidung | halb | Kern-Seiten bleiben in iPhone-Sprache |

**Regel-Werte:** amtliche Seiten (gesetze-bayern.de, recht.nrw.de, landesrecht-bw.de, hessenrecht, voris) sind aus dieser Umgebung gesperrt; nur Suchtreffer. Bestätigt: Bayern Hecht, Zander, Nase, Aland, Rapfen, Schleie, Regenbogen-, Bachforelle, Renke, Rutte, Karausche; Hessen Aal, Zander, Hecht, Nase, Rotfeder, Schleie. **Abweichung:** Hessen Karpfen gilt laut Text nur für die *Wildform*. NRW Mindestmaße stimmen, Schonzeiten nicht bestätigbar. BW und Niedersachsen: nur ältere Fassungen gefunden, nicht bestätigbar.

## Aufgaben
- **P1 Ampel nie zu günstig.** Nicht gelistete Art = „nicht geprüft“ statt Grün; Hessen Karpfen als Wildform-Regel; Fisch unter dem kleinsten Landesmaß (BW Zander/Forelle, NI Aal) = zurück statt „prüfen“; „Darf mit“ → „Laut Tabelle maßig“; „offen“ nur ohne Gebietsregel. Abnahme: Tests je Fall. Inhaber: nein.
- **P2 Fang ohne Foto ehrlich.** Länge erst nach Eingabe, Bundesland wählbar, Bild aus Mediathek ohne KI, Notiz; Ort bleibt auch ohne Wetter; „gespeichert“ nur nach Erfolg. Abnahme: Speichern und neu lesen. nein
- **P3 Sichern, Wiederherstellen, Ausgeben.** Sicherungsdatei mit Bildern, Einlesen ohne Doppelte, Tabelle (CSV) aller Fänge, Jahr wählbar, Fußzeile richtig. Abnahme: Datei schreiben, leeres Fangbuch, einlesen, gleich. nein
- **P4 Teilen ohne Ort.** Gewässer nur auf ausdrücklichen Wunsch, Bild ohne Kameradaten. Abnahme: Test Text und EXIF. nein
- **P5 Erinnerungen ehrlich.** Schalter geht bei Ablehnung zurück, zeigt Zahl/nächsten Termin, plant beim Start nach. Abnahme: geplante Termine gezählt. nein
- **P6 Beißzeit ab 5 Fängen,** vorher „noch zu wenige“; pauschale Beiß-Tipps raus. Abnahme: Test. nein
- **P7 Karte der eigenen Fangplätze.** Kartenbilder von Apple = neuer Datenweg. **braucht Inhaber: ja** (nicht gebaut).
- **P8 Versprechen und Löschen.** Bezahlseite, Beispielpreis, Datenschutzsätze (ungefährer Ort geht fürs Wetter an Apple), Löschen vollständig, Kern-Sprache folgt der Wahl. Abnahme: Tests, Fotos. nein
- **D1–D5** aus design/Fangbuch.md, D2 (Maßband) zuerst.

## Umsetzung Lauf 1 (22.12., laut Bauer, noch nicht nachgeprüft)
Code 8d8c236cc, CI 51001827821 grün (83 Tests). P1–P6 und P8 umgesetzt, P7 offen (braucht Inhaber), D1–D5 im Code, neue Bilder stehen aus (Foto-Lauf 51039243030 wartet auf einen Mac).
**Vor dem Einreichen Pflicht:** Regel-Tabelle am amtlichen Original prüfen; die Seiten (gesetze-bayern.de, recht.nrw.de, landesrecht-bw.de, rv.hessenrecht.hessen.de, voris.wolterskluwer-online.de) sind von hier gesperrt (braucht Inhaber: Netzfreigabe). Unbestätigt: Seeforelle/Seesaibling (BY), Quappe/Karausche (HE), Schonzeiten NW, BW und NI großteils.
