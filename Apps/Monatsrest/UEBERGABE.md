# Übergabe: Quedo (Ordner Monatsrest, Projekt „haushaltsbuch“)

Chat: „1 App-Programmierung › Haushaltsbuch“ (Konto 2, Startauftrag `koordination/start/haushaltsbuch.md` auf cznay1) · Zweig `claude/haushaltsbuch-leitbild` (von `claude/project-thread-hebc7k`)
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-haushaltsbuch · Entscheidungen: `koordination/entscheidungen/haushaltsbuch.md` (cznay1)
Nachfolger ab 14.12.2026 ca. 22:00 Wien: „1 App-Programmierung › Haushaltsbuch (Teil 2)“ (session_017o49zBhgb4gWVDE2V2hH2h); Wecker „Wecker › Haushaltsbuch (Teil 2) (stündlich)“ (trig_01WbWgHLkHp28QXTj3E3w31m) zeigt auf ihn. Keinen weiteren anlegen.
Nachfolger ab 15.12.2026 ca. 05:30 Wien: „1 App-Programmierung › Haushaltsbuch (Teil 4)“; (session_017o49zBh87TxVyp29K6LA1k); Wecker „Wecker › Haushaltsbuch (Teil 4) (stündlich)“ (trig_01JEL9EjKU7CogXLFTYbXHWn) zeigt auf ihn, Teil-3-Wecker gelöscht.
Besitzer ab 18.12.2026: Konto-1-Chat „1 App-Programmierung › Haushaltsbuch“ (kein Wecker, arbeitet durch).
Offen jetzt (18.12.): nur der App-Eintrag bei Apple (Niels) → dann TestFlight starten (Befehl unten, Schritt 1). Früher offen: Inhaber-Antwort App-Eintrag (dann TestFlight); danach Gerätetest-Fälle (große Schrift, offline) und Store-Bildschirmfotos.

## Stand (neueste oben)
- 28.12.2026, Mangel der Gegenprüfung (nicht gebaut, Tests nicht gelaufen): Ein einzelner unlesbarer Eintrag fällt weg, alle anderen bleiben (`Lossy`, `DecodeLoss`);
  unbekannte Kategorie = „Sonstiges“. Die ursprüngliche Datei bleibt als `monatsrest.json.defekt` (dann `.defekt2` …) liegen, die App sagt es. Eigene Namen werden so
  bereinigt, dass sie sich immer wieder lesen lassen. `testHiddenAmountKeepsItsPlace` misst in der Textbreite des jeweiligen iPhones (vorher fest 345).
- 28.12.2026, Funktionsrunde (Zweig `claude/funktion-monatsrest`, FM1 bis FM3; nur Syntax und Texte geprüft, **nicht gebaut, Tests nicht gelaufen**):
  - **Regelmäßige Abbuchungen** im Kontoauszug (`Sources/RecurringCosts.swift`): gleicher Empfänger, höchstens 15 % Unterschied, lückenlos in festem Rhythmus
    (mindestens dreimal, jährlich zweimal). Vorschlag ohne Haken; erst der Tipp legt Fixkosten an und verknüpft die Zahlungen mit ihren Terminen (nie doppelt).
  - **Eigene Kategorien** (`Category` ist jetzt ein Wert mit Schlüssel „own|Zeichen|Name“, `Sources/Views/OwnCategories.swift`): Profil, Tippen („Mehr“), neuer Topf.
    Sicherungen mit eigenen Kategorien tragen Fassung 2, ohne sie bleibt es 1. Der Bon-Dienst erfährt sie nicht.
  - **Widget „Noch pro Tag“** (Ziel `QuedoWidget`, Ordner `Widget/`, `Shared/`): App-Gruppe `group.com.nielspiter.monatsrest`, Adresse `quedo://ausgabe`. Die App schreibt
    14 Tage voraus (`Sources/WidgetSync.swift`); mit App-Sperre oder „Beträge verbergen“ steht kein Betrag in der Datei.
  - **Vor dem nächsten TestFlight-Lauf:** Kennung `com.nielspiter.monatsrest.widget` und App-Gruppe bei Apple anlegen (`scripts/asc_faehigkeiten.json`, noch ohne Quedo), sonst
    scheitert das Signieren. **Am Gerät offen:** Widget-Anzeige, Taste bei geschlossener App, bei offener App und mit App-Sperre.
- 18.12.2026 ca. 17:30 Wien (Konto 1): **TestFlight erreicht** – App-Eintrag „Quedo: Haushaltsbuch“ von Niels angelegt, Lauf 50296263418 hochgeladen,
  Build 259 VALID/READY_FOR_BETA_TESTING (noch keine interne Gruppe → Niels fügt sich hinzu, FUER_NIELS_AM_ENDE.md). VORSTELLUNG.md, BEGRUENDUNG.md fertig.
  Bildschirmfotos: Läufe 50288014581, 50309117184, 50322955696 bekamen keinen Mac (abgebrochen), automatischer Wiederholungslauf läuft. Fehlen die
  Bilder `docs/screenshots/Monatsrest-*.jpg` danach noch: screenshots.yml mit apps=Monatsrest erneut starten (zu ruhiger Zeit). Nächste Runde:
  Rückmeldung von Niels aus TestFlight einarbeiten (Projektseite antworten/), sonst Feinschliff nach MESSLATTE.
- 18.12.2026 ca. 12:45 Wien (Konto 1): **Prüflauf 50254256485 grün** (18 Tests). Name **Quedo** (8 Sprachen; Ordner/Bundle bleiben Monatsrest), neues
  App-Symbol C3 „Tagesbalken“ (Blindprüfung, `marke/`), **App-Sperre** (Face ID/Code) und **Beträge verbergen** (Auge auf Monat, Profil) aus der
  Video-Auswertung (`Sources/Views/PrivacyLock.swift`, `Decimal.shown`), Store-Texte + Datenschutzseite ergänzt, **BEGRUENDUNG.md** und **VORSTELLUNG.md**.
  Apple-Abfrage 50253369162: App-ID angelegt, App-Eintrag fehlt → TestFlight blockiert (FUER_NIELS_AM_ENDE.md, Frage haushaltsbuch-appstore-eintrag).
  Bildschirmfotos-Lauf gestartet (Ergebnis docs/screenshots/Monatsrest-*.jpg).
- 15.12.2026 ca. 08:00 Wien (Teil 4): **Prüflauf 49450605029 grün** (17 Tests inkl. Prüffälle, faire Bon-Grenze). Store-Texte 8 Sprachen gegengelesen (zweiter Prüfer, Knopfnamen wie in der App). Keine Inhaber-Antwort zum App-Eintrag.
- 15.12.2026 ca. 06:30 Wien (Teil 4): **Entwurfs-Frage v3** (`fragen/haushaltsbuch-entwuerfe-v3.json`, Tagspur + je Bildschirm gewählt/2 andere, Bilder) und
  Projektseite (Besitzer Teil 4, Aufgaben 12/13 erledigt, Ergebnisse) auf cznay1. **Prüffälle als Logik-Tests** (7 neue: Rest 0, 12.846,90 €, Gehaltstag
  25. über Jahresende, letzter Tag, Fälligkeit am 31., 40 Fixkosten + 18 Töpfe, 35 Bonposten). **Fehler behoben:** „2.400“ wurde als 2,40 € gelesen
  (Tausenderpunkt, `Decimal.parse`). Unbenutzt entfernt: MRPerDayPill, pots.col.*. **Ehrliche Bezahlseite:** Premium versprach „∞“ Bons → faire Grenze
  `AppRecipe.premiumReceiptsPerMonth = 150` (Annahme), Hinweis bei Erreichen, Plus-Menü zeigt Rest auch für Premium (3 Texte × 8 Sprachen).
  **Store-Texte DE/EN** in `STORE.md` (Längen geprüft). APP.md: pauschaler Datenschutz-Satz ersetzt. **Prüflauf 49450605029** (Commit 04e214a, deckt beides) wartet auf einen Mac-Rechner (14 Läufe in der Warteschlange); alter Lauf 49450243014 abgebrochen.
  Danach Store-Texte FR/ES/IT/PT/NL/PL ergänzt (STORE.md, [skip ci]; Begriffe „Bon lesen“, „senza banca“/„bez banku“ beim Gegenlesen prüfen).
  Nächste Runde zuerst: Lauf 49450605029 prüfen (gh api …/runs/49450605029/jobs, bei Fehler Logs | grep error:).
- 15.12.2026 ca. 05:30 Wien (Teil 3 → Teil 4): **Prüflauf 49447137278 grün** beim ersten Versuch (Tagspur + Astra-Bildschirme, Bau + Tests).
  Inhaber hat `fragen/haushaltsbuch-appstore-eintrag.json` noch nicht beantwortet. Übergabe an Teil 4, Wecker umgestellt.
- 15.12.2026 ca. 05:15 Wien (Teil 3): **Abstimmung abgeschlossen** (entwuerfe/abstimmung.md „Ergebnis“): Grundstil **Tagspur** (Astra, #6542CE, DM Sans + Manrope,
  keine schwarzen Knöpfe) einstimmig; Bildschirme Astra 1-a/2-a/3-a/4-a/6-b/7-a, Töpfe Claude V3. Stilregister-Zeile auf cznay1. **Eingebaut** (Commit f16299d,
  ohne [skip ci]): MRStil.tagspur = Standard (andere wählbar), Schriften Manrope Light–SemiBold + DMSans Regular–SemiBold (Resources/Fonts, UIAppFonts),
  alle Views umgebaut, 60 neue Texte × 8 Sprachen (check_strings OK). **Prüflauf 49447137278 läuft.** Compiler-Risiken laut Bau-Agent: ForEach über
  Tupel-Array (id: \.day), MRStyle-Feld tintHex mit Standardwert in Memberwise-Init, DatePicker in ViewThatFits, Image(uiImage:).
  Bei Fehlern: Log lesen (gh api …/actions/jobs/<id>/logs | grep error:), nur Monatsrest-Dateien fixen, Push ohne [skip ci].
- 15.12.2026 ca. 04:30 Wien (Teil 3): **Prüflauf 49441808819 grün** (Frühlicht, Bau + Tests). Claude-Blindbewerter Runde 2 fertig (abstimmung.md):
  Töpfe V3 + Fix V2 einstimmig; Stil-Platz 1 Astra „Tagspur“ (Frühlicht: schwarzer Knopf zu schwer), Profil Astra 7-a. **Töpfe als feine Balken
  eingebaut** (PotsView.swift: PotRow/PotBar, Glas im Bearbeiten-Blatt; Texte pots.row/over/perDayShort, check_strings OK) – committet mit [skip ci],
  noch NICHT kompiliert; mit dem Umbau nach Astra-Runde 2 in einem Prüflauf bündeln (Push ohne [skip ci]).
- 15.12.2026 ca. 03:40 Wien (Teil 3): **Astra Runde 1 ausgewertet** (entwuerfe/abstimmung.md): Einigkeit Monat/Tippen/Buchungen/Fix V2; Astra wählt Bon V4
  („Foto mit Nummern“), Töpfe V3 (feine Balken), Profil V5, Stil Kobaltluft (Gleichstand mit Frühlicht). Gemeinsamer Wert: Bon V4 und Töpfe V3 vorn,
  Profil offen (81:80), Stil bleibt Frühlicht. Pflicht-Änderungen aus Astras Kritik in abstimmung.md (Datenschutz-Satz, Töpfe-Balken = Rest, Bon prüfen …).
  Runde 2 wird vorbereitet: Astras 14 eigene Entwürfe (Stil Tagspur) gerendert nach entwuerfe/astra/, blindes Paket aller Varianten astra-eingabe-v3/
  (Schlüssel astra-schluessel-v3.md), Claude-Blindbewerter → pruefer_runde2.json; danach Astra-Zeile frage-prio-design-monatsrest-v3-1 auf cznay1.
  Umbau Bon/Töpfe/Profil erst nach Runde 2 (vermeidet Doppelarbeit). Fixkosten werden bereits nicht doppelt abgezogen (Budget.swift fixedID).
- 15.12.2026 ca. 02:55 Wien (Teil 2 → Teil 3): Prüflauf 49408931912 scheiterte nur an einer überzähligen „}“ in ProfileView.swift:239 → behoben,
  **neuer Prüflauf 49441808819 läuft** (weitere Compilerfehler waren hinter dem Parserfehler verdeckt, also Log genau lesen). Klammer-/Klammerpaar-Prüfung
  aller Monatsrest-Swift-Dateien ausgeglichen. Nachfolger „(Teil 3)“ übernimmt; Wecker auf ihn umgestellt.
- 14.12.2026 ca. 23:55 Wien (Teil 2): **Frühlicht eingebaut** (Commit f4ae7cf12, OHNE [skip ci]): MRStil = fruehlicht (Standard)/glashaus/himbeere/kobaltluft mit
  Hell/Dunkel, neue Bausteine in MRStyle.swift (MRPill, MRPerDayPill, MRSegment, Kapsel-Knöpfe …), alle Views nach entwuerfe/theme-platz1-v2.md, Schriften
  Onest (Light/Regular/Medium/SemiBold) + Figtree (Regular/Medium/SemiBold) statt Geologica/Reddit, Texte 8 Sprachen neu (check_strings OK).
  **Prüflauf 49408931912 läuft** – Compiler-Risiken laut Bau-Agent: AttributedString-Schlüssel im Profil-Satz, MRHeader mit @ViewBuilder-Init,
  Text+Text mit foregroundStyle. Bei Fehlern: Logs lesen, nur Monatsrest-Dateien fixen, Push ohne [skip ci].
- 14.12.2026 ca. 23:30 Wien (Teil 2): **TestFlight-Lauf 49389842436**: Archiv gebaut, Hochladen scheitert mit „Error Downloading App Information“ = App-Eintrag
  in App Store Connect fehlt → Frage `fragen/haushaltsbuch-appstore-eintrag.json` (Inhaber, Bundle-ID com.nielspiter.monatsrest, SKU monatsrest). Nach „Erledigt“:
  testflight.yml mit app=Monatsrest auf diesem Zweig erneut starten. **Entwürfe v2 fertig** (entwuerfe/: 4 Grundstile Frühlicht/Glashaus/Himbeerluft/
  Kobaltluft, 7×5 Varianten, Platz 1 Frühlicht #FF5A3C + Weiß, Onest/Figtree, Bauwerte theme-platz1-v2.md, alte Runde in entwuerfe/alt/). cznay1: Frage
  `haushaltsbuch-entwuerfe-v2.json`, Stilregister-Zeilen v2, Astra `frage-prio-design-monatsrest-v2-1` (blind, Schlüssel entwuerfe/astra-schluessel-v2.md) und
  `frage-prio-design-monatsrest-entwurf-2` (Astra-eigene Stile). Einbau Frühlicht in Swift läuft (Unter-Agent, noch nicht committet).
- 14.12.2026 ca. 22:55 Wien (Teil 2): **Prüflauf 49339122146 grün** beim ersten Versuch (Bau + Tests). **TestFlight-Lauf 49389842436** gestartet
  (wartet auf Mac-Rechner). Neue Inhaber-Regeln 22:55/23:00/23:05 (leicht und modern, Cal AI-Vorbild, kein Beige, alle Varianten neu): alter Stil
  „Überweisungsträger“ (0-px-Ecken, Ziffern-Kästchen) fällt durch → Entwürfe v2 laufen (Unter-Agent: ≥ 3 leichte Grundstile, 7 × 5 Varianten, alt → entwuerfe/alt/,
  Bauwerte entwuerfe/theme-platz1-v2.md, blinde Astra-Eingabe entwuerfe/astra-eingabe-v2/). Astra-Zeilen 1a/1b/1c + entwurf-1 in anfrage.txt zurückgezogen,
  neu `frage-prio-design-monatsrest-entwurf-2` (Astra: 3 leichte Grundstile + 14 Varianten; Ergebnis docs/qualitaet/gegenlesen/frage-prio-design-monatsrest-entwurf-2.md).
  Besitzer-Feld in projekte/haushaltsbuch.json gesetzt (Teil 2).
- 14.12.2026 ca. 21:50 Wien: **Erster Stand gebaut** (nicht kompiliert): eigene Menüleiste, Monat (Tagesstreifen), Tippen (3 Tipps + Rückgängig),
  Bon über Kern-`ScanFlowView` mit `recipeID: "receipt"`, Buchungen, Töpfe (Gläser mit Heute-Strich), Fix (Kalender, als bezahlt buchen), Profil
  (Satz zum Monat, Stilwahl `MRStil`, Sprache, CSV), 248 Texte × 8 Sprachen (`werkzeuge/texte.py`), 10 Tests, `docs/monatsrest/`.
  Prüflauf: `scripts/aktive_apps.txt` auf DIESEM Zweig nur `Monatsrest` (nie in den Sammelzweig übernehmen). Astra wartet auf OpenAI-Guthaben.
  Offen: Bon-Grenze zählt die App selbst; Stilwechsel wirkt auf Kern-Bildschirme erst nach Neustart; andere Stile ohne eingebettete Schriften;
  Platzhalter Name/Anschrift in docs/monatsrest/*.html (Inhaber).
- 14.12.2026 ca. 20:45 Wien: **Entwürfe fertig** (`entwuerfe/`: 5 Grundstile, Empfehlung „Überweisungsträger“ #E0521F, Geologica/Reddit Sans/Reddit Mono,
  0-px-Ecken, Ziffern-Kästchen; 7 Bildschirme × 5, Platz 1 überall Variante 2; Bauvorlage `theme-platz1.md`). Stilregister + Entwurfs-Frage
  (`fragen/haushaltsbuch-entwuerfe.json`, erledigt – vorab freigegeben) auf cznay1. Astra Runde 1 blind angefragt: `frage-design-monatsrest-1a/1b/1c`
  (Ergebnis `docs/qualitaet/gegenlesen/frage-design-monatsrest-1a.md` usw.), Astra-Entwürfe `frage-design-monatsrest-entwurf-1`. Blinde Zweitbewertung
  (Unter-Agent) → `entwuerfe/pruefer_runde1.json`. Bau mit Platz 1 läuft (Unter-Agent).
- 14.12.2026 ca. 20:15 Wien: Leitbild (`LEITBILD.md`: Finanzguru gesamt, Money Manager für Hand-Eingabe, YNAB US-Maßstab), Soll (`SOLL.md`),
  Proxy-Rezept `proxy/src/recipes/receipt.ts` + `proxy/test/receipt.test.ts` (95 Proxy-Tests grün), Rechenlogik `Sources/Budget.swift`
  (Abrechnungsmonat ab Gehaltstag, Monatsrest, pro Tag, Fixkosten-Fälligkeiten, Kündigungsfrist, Betrag-Eingabe), `Sources/BudgetStore.swift`
  (JSON lokal, Dateischutz, CSV), `Tests/MonatsrestTests.swift` (8 Tests, nicht kompiliert). Entwürfe laufen (Unter-Agent, `entwuerfe/`),
  Astra-Entwurfsauftrag `frage-design-monatsrest-entwurf-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1) → Ergebnis
  `docs/qualitaet/gegenlesen/frage-design-monatsrest-entwurf-1.md`; danach Astra-HTML nach `entwuerfe/astra/` rendern.
- 14.12.2026 19:45 Wien: Start, Name Monatsrest (Annahme), Projektseite, Hürde (Bonfoto → KI) in `koordination/HUERDEN.md`.

## Nächste Schritte
1. Antwort auf `fragen/haushaltsbuch-appstore-eintrag.json` (cznay1: koordination/projektseite/antworten/) prüfen; nach „Erledigt“ TestFlight starten:
   gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/haushaltsbuch-leitbild -f inputs[app]=Monatsrest
2. (erledigt 15.12.) Entwurfs-Frage v3 für den Inhaber (zum Ansehen, vorab freigegeben): koordination/projektseite/fragen/haushaltsbuch-entwuerfe-v3.json mit `bildschirme`
   (bild_repo: Apps/Monatsrest/entwuerfe/astra/<bs>-a.jpg bzw. fix-b.jpg, Töpfe bilder/toepfe-3.jpg, Stil astra/stil-tagspur.jpg; Zweig claude/haushaltsbuch-leitbild),
   Vorlage koordination/projektseite/LIESMICH.md „Fragen mit Entwürfen“; alte Frage haushaltsbuch-entwuerfe-v2 auf status „erledigt“. Dazu `ergebnisse` in projekte/haushaltsbuch.json.
3. (Logik-Tests erledigt 15.12.; offen: große Schrift, offline am Gerät) Feinschliff nach Astras Freigabe-Prüffällen (astra-e2.md Abschnitt 3.5, auf cznay1 docs/qualitaet/gegenlesen/frage-prio-design-monatsrest-entwurf-2.md): Rest 0 €,
   12.846,90 €, Monatsbeginn am 25., letzter Tag, 35 Bonposten, 18 Töpfe, 40 Fixkosten, große Schrift, offline, Gratis/Premium – als Logik-Tests wo möglich.
   Unbenutzte Texte (pots.col.*, MRPerDayPill) aufräumen. Fixe vom Bündel-Push: ein Prüflauf je Bündel.
4. Weiter nach Meilensteinen (SOLL.md, MESSLATTE): Store-Texte FR/ES/IT/PT/NL/PL (STORE.md, DE/EN gegenlesen mit qa/frei_llm.py), Datenschutzseite docs/monatsrest/privacy.html mit Datenblatt abgleichen, Gegenlesen der Übersetzungen (Aufgabe 21).
5. Ab ca. 150.000 Tokens: Nachfolger „(Teil n+1)“ starten, eigenen Wecker umstellen (delete_trigger + create_trigger mit persistent_session_id).

## Meilensteine bis zum App Store (Schätzungen)
| Meilenstein | Datum | Status |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | erledigt |
| Entwürfe mit Astra, Platz 1 | 15.12.2026 | erledigt (Tagspur) |
| Bau erster Stand (8 Sprachen) | ca. 19.12.2026 | gebaut, Prüflauf grün; Feinschliff |
| Erste Testversion (TestFlight) | ca. 23.12.2026 | offen |
| Rückmeldung eingearbeitet | ca. 10.1.2027 | offen |
| Store-Texte, Fotos, Datenschutz | ca. 20.1.2027 | offen |
| Ja des Inhabers, Einreichen | ca. 27.1.2027 | offen |
| Veröffentlichung im App Store | ca. 3.2.2027 | offen |
