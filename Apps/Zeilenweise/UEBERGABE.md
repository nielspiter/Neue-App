# Übergabe Zeilenweise (Übersetzer, Projekt-id uebersetzer)

Stand 15.12.2026 ca. 03:40 Wien (Uhr des Weckers) · Konto 2 · Chat „1 App-Programmierung › Übersetzer (Teil 3)“ (session_017o49zAUy5SggxyhGKYnvfj) · Zweig `claude/uebersetzer-leitbild` (von hebc7k)

## Erledigt
- Leitbild iTranslate + Nischen-Abgleich Transkribus – `LEITBILD.md` (Aufgaben 1–4, 7, 8; App-Store-Seite nur über Suchauszüge).
- Nische „alte Handschrift lesen und übersetzen“ gewählt (Annahme A1, gegen Apple 4.3; Briefklar = Behördenbriefe und Menüwahl = Speisekarten sind schon belegt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9). Name „Zeilenweise“ ist Arbeitsname (A2).
- Aufbau-Variante in `APP.md` (Aufgabe 10; Eintrag in docs/VARIANTEN.md bei der Steuerung beantragt).
- Proxy-Rezept `proxy/src/recipes/zeilenweise.ts` + `proxy/test/zeilenweise.test.ts` (npm test 94/94 grün).
- Eigene Entwürfe: `entwuerfe/auswahl.html`, `bewertung.md`, `bilder/1-1.jpg … 7-5.jpg` (x-1 = Marktführer, x-2 = Empfehlung), 5 Grundstile,
  Empfehlung „Lichttisch“ (Zinnober #D9401B auf #E3E7E9, Alegreya Sans / Alegreya Sans SC, Sometype Mono für Zahlen).
  Entwurfs-Frage `koordination/projektseite/fragen/uebersetzer-entwuerfe.json` (cznay1), Stilregister ergänzt.
  Erzeuger-Skripte nur im Scratchpad (nicht dauerhaft): bei Änderungen HTML direkt in der JSON/auswahl.html bearbeiten.
- Astra-Entwurfsauftrag: `docs/qualitaet/gegenlesen/eingabe/design-zeilenweise-entwurf-auftrag.md`, Zeile `frage-design-zeilenweise-entwurf-1`
  in anfrage.txt (cznay1). Ergebnis erscheint als `docs/qualitaet/gegenlesen/frage-design-zeilenweise-entwurf-1*.md`.
- Blinde Zweitbewertung durch Claude-Unter-Agent: siehe `entwuerfe/abstimmung.md` (sobald da).

- **Fassung 1 gebaut (Teil 2)**, Commit b8a37720: alle 7 Bildschirme nach Platz 1, Stil zentral (`Sources/Style.swift`), 8 Sprachen mit
  Sprachauswahl (`Sources/L10n.swift`, sofort wirksam über `.id`), Wörterbuch 40 Begriffe, Demo „Feldpost 1916“ (`beispielseite.py`),
  Tests (`Tests/ZeilenweiseTests.swift`), Bildschirmfoto-Liste, Symbol (Platzhalter), `docs/zeilenweise/privacy.html|support.html`.
  Proxy-Rezept: `target_language` (Tests 95/95). `scripts/aktive_apps.txt` auf diesem Zweig = nur Zeilenweise.
  Übersetzungen FR/ES/IT/PT/NL/PL von Unter-Agenten (Skripte im Scratchpad, nicht dauerhaft); zweites Gegenlesen steht noch aus.

## Stand Teil 3 (15.12. ~03:40 Wien) – für Teil 4 zuerst lesen
- **Name gewählt: ManuLinea** (`marke/abstimmung-name.md`; Claude + Astra + blinder Zweitbewerter). Noch NICHT in der App umgesetzt:
  `CFBundleDisplayName` in project.yml, Texte mit „Zeilenweise“ als App-Name in den 8 `Localizable.strings`/`InfoPlist.strings`
  (Funktionsname „zeilenweise“ darf bleiben), privacy/support-Seiten, Store-Untertitel aus abstimmung-name.md. Ordner/Bundle-ID/Proxy bleiben.
- **Grundstil neu „UV-Licht“** nach koordination/DESIGN_STANDARD.md (23:25/23:35): Weiß/#F6F7F9, Akzent UV-Orchidee #A3229E, SF Pro, Karten r18,
  Pillen-Knöpfe – `Sources/Style.swift`, Views angepasst, `entwuerfe/abstimmung.md` Runde 2 (Astra-Urteil + Antwort). Commit mit `[fotos]` = Bau-Lauf 1 am 15.12.
  Offen: Akzent im STILREGISTER eintragen; dunkler Akzent #C04DBB nur 4,2:1 mit Weiß → etwas dunkler wählen; ungenutzte Alegreya/Sometype-Schriften
  + UIAppFonts entfernen; Astras inhaltliche Punkte aus abstimmung.md (Wörterbuch Fundstellen statt A–Z, Ich ruhiger, Lineal ohne Prozent,
  „Aufgelöst“ bei Latein, Namen nicht automatisch zusammenlegen, Paketpreis).
- **Weitere Astra-Runde Design nötig** (Standard Abschnitt 4): neue Bildschirmfotos (aus dem [fotos]-Lauf) + Blindtest Unter-Agent und Astra mit Cal-AI-Bezug.
- **Logo**: Astra-Symbole A (beleuchtetes Zeilenfenster) und C (Klammer Original↔Abschrift, passt zu ManuLinea) in
  `docs/qualitaet/gegenlesen/frage-name-zeilenweise-1.md` Abschnitt 3 (SVG, Zinnober → auf UV-Orchidee umfärben). Claude: ≥ 3 eigene Symbole
  (`icon_motif.py` ist Platzhalter), blind gemeinsam bewerten, Astra-Auftrag `frage-logo-manulinea-1`, dann AppIcon ersetzen.
- **Übersetzungen**: Astra-Befunde eingearbeitet (`entwuerfe/sprachen-gegenlesen-1.md`); offen: Datenschutz-Wortlaut A17 (Inhaber-Frage).
- TestFlight-Lauf 49443494803 (Fassung 1, alter Stil) – Ergebnis prüfen.

## Nächste Schritte
1. Astra-Ergebnis lesen, Astras HTML zu Bildern rendern (entwuerfe/astra/), alle Entwürfe gemeinsam bewerten, bis 3 Runden → Platz 1 (vorab freigegeben).
2. (erledigt bis auf Astra) Entwürfe: STILREGISTER lesen; 5 eigene Grundstile (kein Sepia/Creme-Klischee); Bildschirme: Lesen (Start/Mappe-Übersicht), Fotografieren,
   Ergebnis zeilenweise, Wort-Detail, Wörterbuch, Ich/Sprache, Bezahlseite; je Bildschirm Marktführer-Nachzeichnung + 4 eigene;
   Astra-Entwürfe + Abstimmung (qa/gegenlesen.py, Workflow „Konzept-Gegenlesen“ – Zeile in docs/qualitaet/gegenlesen/anfrage.txt); Platz 1 bauen.
3. (erledigt, Fassung 1) Bau mit Platz 1 sofort beginnen (Stil Lichttisch, Empfehlungen x-2), nicht auf Astra warten: `cp -R Apps/Restlos Apps/Zeilenweise/…`-Muster
   nach docs/NEUE_APP_HINZUFUEGEN.md (Restlos als Vorlage, `.premium` + `.textRole`), appID `zeilenweise`, Models.swift passend zum Proxy-Schema
   (lines[].top/bottom für den Zeilen-Streifen), Views: Lesen, Ergebnis zeilenweise, Wort-Detail, Mappe, Wörterbuch (lokale JSON-Liste), Ich mit
   Sprachauswahl (L10n.swift, 8 Sprachen), Demo-JSON (Feldpost 1916). Theme zentral, damit Grundstil/Varianten austauschbar bleiben.
4. Erkennungs-Probe mit gemeinfreien Kurrent-/Latein-Seiten (H3), Kosten je Seite messen (H4).
5. check_strings (grün). Prüflauf 49338359914 (b8a37720) wurde nach 1,5 h ohne freien Mac-Rechner abgebrochen (kein Code-Fehler).
   Neuer Lauf per workflow_dispatch: 49392126209 (b31825e5, 14.12. 22:05 Wien, 2. Lauf des Tages). Durchsicht des Codes durch Unter-Agenten: keine Fehler gefunden.
   **Lauf 49392126209 GRÜN (Bau + Tests).** TestFlight-Lauf 49443494803 gestartet 15.12. ~03:05 Wien (Ordner Zeilenweise) – Ergebnis prüfen.
   Bildschirmfotos: nächster Bau-Commit mit `[fotos]` (nach Einbau Name/Design/Übersetzungen).
   (erledigt) dann TestFlight (Workflow „TestFlight“, Ordner Zeilenweise,
   höchstens 1×/Tag) und Bildschirmfotos (Commit mit `[fotos]`).
6. Name + Logo (Aufträge 19:40/19:50): eigene 8 Namen in `marke/claude-namen-1.md` (Platz 1 Ductus, 2 Lectio, 3 Tintra; Marken-/Domain-/App-Store-Prüfung
   noch offen). Astra-Auftrag `frage-name-zeilenweise-1` steht in anfrage.txt (cznay1, 14.12. ~18:05 Wien); Ergebnis `docs/qualitaet/gegenlesen/frage-name-zeilenweise-1*.md`
   → blind gemeinsam bewerten (bis 3 Runden), Ergebnis ohne Rückfrage übernehmen, dann Logo und ggf. Grundstil anpassen.
   Astra-Läufe nie parallel anstoßen (SOLL.md 20:20): nur dispatchen, wenn kein Lauf „Konzept-Gegenlesen“ läuft/wartet.
7. (erledigt, Teil 3) Wörterbuch-Bedeutungen in FR/ES/IT/PT/NL/PL (a1caceca, Test prüft alle 8 Sprachen). Astra-Gegenlesen aller Texte + Wörterbuch
   beantragt: `sprachen-zeilenweise-1` (cznay1, Ergebnis `docs/qualitaet/gegenlesen/sprachen-zeilenweise-1*.md`) → Befunde einarbeiten.
   Erzeuger der Textliste: Skript im Scratchpad (liest Resources/*.lproj + glossary.json), bei Bedarf neu schreiben.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 17.12.2026 | ja |
| Erkennungs-Probe Kurrent/Latein | 18.12.2026 | ja |
| Erste Testversion (TestFlight) | 22.12.2026 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 15.01.2027 | ja |
| Veröffentlichung im App Store | 25.01.2027 | ja |
