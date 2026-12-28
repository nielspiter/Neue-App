# Übergabe Preiswacht (Projekt preisalarme) – Konto 2

Stand 14.12.2026 ca. 23:50 Wien (Teil 2) · Zweig `claude/preisalarme-leitbild` (von hebc7k) · Prüflauf-Zweig `claude/preisalarme-leitbild-lauf`
(nur `scripts/aktive_apps.txt` = Preiswacht, damit die CI nur diese App baut; nie einmischen).

## Funktion FM3 (28.12.2026)
- „Bei anderen Shops suchen“ in den Angaben einer Wache (`Sources/Nachbarsuche.swift`): öffnet Google im Browser, ohne Partner-Kennung.
  Alle innerhalb einer Stunde geteilten Seiten kommen als weitere Shops zu dieser Wache, auch nacheinander (`Nachbarsuche.nimm`);
  „Anderes Produkt“ macht es rückgängig und beendet die Suche.
- FM1 und FM2 (Preisdatenquelle, Verlauf) brauchen den Inhaber.

## Stand
- Leitbild (idealo, Keepa) und Soll fertig (LEITBILD.md, SOLL.md mit „Kein KI-Look“, 4.3, Datenblatt, Hürden).
- Erste Fassung gebaut (noch nicht kompiliert gesehen – Prüflauf gestartet): Wache-Liste, Hinzufügen (Foto per KI / Link / Hand),
  Detail mit Preistreppe (Stufen-Diagramm), Wunschpreis, Messpunkte löschen, Nachkauf-Wache „Gekauft“ (Kassenbon), Profil mit
  Sprache (8), Alarme, Aussehen, Datenblatt. Hintergrundprüfung (BGAppRefresh, nur Plus). Proxy-Rezept `proxy/src/recipes/preiswacht.ts` + Test.
- Grundstil vorläufig „Pegellatte“ (Petrol #007C89, Tusche, Signalgelb nur Wunschpreis; Hubot Sans + Pathway Extreme + Victor Mono), alle Werte in
  `Sources/Views/Brand.swift`. Noch NICHT durch Entwürfe/Astra gewählt.

## Erledigt in Teil 2 (14.12. ca. 23:50)
- Platz 1 eingebaut (Commit d0a6355f, noch nicht kompiliert): Wache „Nächster Treffer“ (`NextHitHero` in WatchListView), Gekauft „Summe zuerst“ +
  `ClaimButton` „Zurückholen“ (Text in Zwischenablage + Shop öffnen, ohne Link teilen), Ich „Datenblatt zuerst“, Hinzufügen mit „Link erkannt“-Kasten
  (`PasteButton`, nur `hasURLs` beim Öffnen), Zielband im Diagramm beschriftet (`chart.target`), Willkommen-Text V2, eigene Leisten-Symbole (`TabGlyph`).
  Neue Texte in allen 8 Sprachen, check_strings grün.
- STORE.md: Langbeschreibungen FR–PL ergänzt.
- Astra blockiert: OpenAI-Guthaben leer (HTTP 429, Hürde in HUERDEN.md bekannt). Entwurfs-Astra-Runde und Gegenlesen warten.
- Name: „Preiswacht“ fällt durch (deutsch). Runde 1 Claude + blind: Platz 1 **Lowtag** vorläufig (marke/NAMEN.md); Astra-Auftrag
  frage-design-preiswacht-name-1 eingereiht.

## Erledigt in Teil 3 (14.12.)
- Prüflauf 49332429589 geprüft: weiter in der Mac-Warteschlange (queued, nur Bau-Job offen; Übersetzungen/Proxy grün).
- Markenprüfung Lowtag (Websuche): keine gleichnamige Marke/App; nah nur LOTAG (US, Ladegeräte) → Lowtag hält (marke/NAMEN.md).
- Markenidee festgehalten; 3 Logo-SVGs (marke/logo/), blind + Claude: Platz 1 „A Kerbe“ → als App-Symbol (icon.png) eingesetzt.
- Umbenennung sichtbar: CFBundleDisplayName, alle Localizable-Texte, Recipe.displayName, STORE.md → „Lowtag“ (Ordner, Zweig, Typnamen bleiben).

- Wecker 16:53 UTC: Astra wieder da (Auftrag 20:20). Zeilen frage-design-preiswacht-entwurf-1 und -name-1 in anfrage.txt offen; Lauf 49339915189 lief schon → keinen parallel starten.
  Ergebnisse dann in docs/qualitaet/gegenlesen/frage-design-preiswacht-*.md (cznay1). Logo-Form `TagMark` + `TagOutline` (Brand.swift) im Start-Kopf eingebaut (nicht kompiliert).

- Runde 20:53 UTC: Prüflauf 49332429589 (erste Fassung) **grün**. -leitbild in -lauf gemergt (9405c9f6) → neuer Prüflauf **49390307278** (Platz 1 + Lowtag + TagMark).
  Astra: Gegenlese-Lauf 49385352801 läuft (nicht parallel starten), unsere Zeilen noch offen. Video-Abgleich (Unter-Agent) → LUECKEN_VIDEOS.md.

- Video-Lücken (LUECKEN_VIDEOS.md, 45 Videos) → Top 5 + Profil „Gespart“ gebaut (Commit 87585362, nicht kompiliert): Versand (`Watch.shipping`,
  `PriceRules.total`, Abruf aus schema.org shippingDetails), Schnellknöpfe −5/−10/−15 %, Kennzahlen (Ø/Tief/Hoch, Abweichung), Diagramm `chartXSelection`
  + Zeitraum 1M/3M/Alles, Mitteilungs-Warnzeile + „Geprüft vor X“, Profil „Gespart“ groß. 5 neue Tests. Unsichere Stellen: chartXSelection-Binding,
  Text-Verkettung mit foregroundColor, notificationSettings() im MainActor.
- 49390307278 stand bei Commit noch in der Mac-Schlange → 87585362 noch NICHT in -lauf gemergt (Lauf nicht verdrängen).

- 21:53 UTC: Astra Name Runde 1 da (PricePing belegt → aus; Prezilo frei). Runde 2 `frage-design-preiswacht-name-2` in anfrage.txt (cznay1) eingereiht.
  Entwurf-Auftrag `frage-design-preiswacht-entwurf-1` noch offen. Prüflauf 49390307278 weiter in der Mac-Schlange.

## Erledigt in Teil 5 (15.12. ab 03:00 UTC)
- Prüflauf 49442503403: „App bauen (Preiswacht)“ weiter queued (Mac-Schlange) → nicht verdrängt.
- Astra Fassung 2 gerendert (entwuerfe/astra-v2/*.html, bilder/astra-*.png), blind gegen Claude-Platz-1 bewertet → entwuerfe/abstimmung.md.
  Grundstil **Tiefenlot** (Astra + blind einig) eingebaut in LimitBell-Türkis #007C89 (Brand.swift Palette, Radius 16, Tinte #14243B, Gelb #F5C400).
  Einig: Gekauft 4-b, Ich 5-a, Bezahlseite 6-a. Strittig Wache/Hinzufügen/Detail → Astra Runde 3 `frage-prio-design-preiswacht-entwurf-3` (cznay1, eingereiht; Lauf 49443493584 pending, nicht parallel starten).
- Logo-Runde 3: Astras D „Schwellenklang“ blind 23/25 → Feinschliff `marke/logo/g-schwellenklang-final.svg` ist App-Symbol. TagMark in Brand.swift = Glocke (BellOutline).
- Neu (nicht kompiliert!): `ZielSpalt` (Brand.swift, Canvas) in WatchListView-Zeilen und Treffer „Am Ziel“; Gekauft-Beträge neutral (Palette.ink).
- Ehrliche Texte 8 Sprachen: paywall.b.background ohne „stündlich“, bought.total/back/hint (Erstattung nicht versprochen), add.photo.hint (prüfen, Ladenpreis per neuem Foto); STORE.md 8 Sprachen angepasst.

## Nächste Schritte (Teil 6, falls nötig)
1. Prüflauf 49442503403 prüfen. Grün → -leitbild (ab c3397f8b bis heute: LimitBell, Logo, Tiefenlot, ZielSpalt) in claude/preisalarme-leitbild-lauf mergen, Push OHNE [skip ci].
   Fehler → auf -leitbild beheben. Unsichere Stellen: Brand.swift `switch` über Font.Weight, `.monospacedDigit()` auf Font.custom, chartXSelection, ZielSpalt-Canvas.
2. Astra Runde 3 abholen (docs/qualitaet/gegenlesen/frage-prio-design-preiswacht-entwurf-3.md auf cznay1), Platz 1 für Wache/Hinzufügen/Detail einbauen, abstimmung.md + Frage preisalarme-entwuerfe-v2.json nachziehen.
3. Bei grünem Lauf: TestFlight (testflight.yml), Bildschirmfotos, STORE.md gegenlesen lassen (Aufgabe 21).

## Erledigt in Teil 4 (14.12. ab 22:55 UTC)
- Prüflauf 49390307278 weiter queued (Mac-Schlange) → nicht verdrängt; 87585362 + Runde 2 noch NICHT in -lauf.
- Auftrag 23:05 „Varianten überarbeiten“: alte Entwürfe → entwuerfe/alt/; Runde 2 (gen_v2.py, 3 Stile × 24 Bildschirme, bilder/, auswahl.html),
  Blindprüfung bewertung-blind-v2.md, Ergebnis bewertung-v2.md (Klarwasser + V1/V1/V1/V1/V2/V1). Stilregister + Astra-Auftrag Fassung 2 (cznay1, 650804d6).
- Klarwasser in die App eingebaut (nicht kompiliert): Brand.swift neu (Onest-Light/Regular/Medium/SemiBold per PostScript-Name, Resources/Fonts/Onest-*.ttf,
  project.yml UIAppFonts), Views: Rahmen → Haarlinie + runde Ecken, Unterstriche Türkis, `upper` gibt normale Schreibweise zurück, Recipe elevated/capsule/medium.
  Unsichere Stellen: `.monospacedDigit()` auf Font.custom, `switch` über Font.Weight.

- 15.12. 02:00 UTC: Prüflauf 49390307278 **grün**. -leitbild (bis 4236f2da: Video-Verbesserungen + Klarwasser) in -lauf gemergt (c4c5d018) → neuer Prüflauf **49442503403**.
- Astra Name Runde 2 da: **LimitBell** Platz 1 (Astra 4,5), Claude stimmt zu → übernommen, sichtbar umbenannt (c3397f8b; Ordner/Zweig/Typen bleiben „Preiswacht“). marke/NAMEN.md.
- Astra Entwurf Fassung 2 da: docs/qualitaet/gegenlesen/frage-prio-design-preiswacht-entwurf-2.md (cznay1) – NOCH NICHT ausgewertet.
- Neu auf cznay1: koordination/DESIGN_STANDARD.md (23:25, Vorrang) und Klarstellung 23:35 – Klarwasser dagegen prüfen.

## Nächste Schritte (Teil 5, in dieser Reihenfolge)
1. Prüflauf 49442503403 prüfen (gh api repos/nielspiter/neue-app/actions/runs/49442503403/jobs). Fehler → auf -leitbild beheben, dann -leitbild in -lauf mergen, Push OHNE [skip ci].
   Unsichere Stellen: Brand.swift `switch` über Font.Weight, `.monospacedDigit()` auf Font.custom, chartXSelection (Video-Commit 87585362). Grün → c3397f8b (LimitBell) nachziehen.
2. Astra-Entwürfe Fassung 2 auswerten: HTML-Blöcke rendern (Playwright, Skript-Vorlage gen_v2.py/Fotos), mit Claude-Runde-2 blind gemeinsam bewerten (Claude-Unter-Agent + Astra Runde 3 als frage-prio-…-entwurf-3),
   DESIGN_STANDARD.md beachten; Platz 1 einbauen; Ergebnis entwuerfe/abstimmung.md, Frage preisalarme-entwuerfe-v2.json nachziehen, Stilregister.
3. Logo-Runde 3: Kerbe vs. Astras Entwurf D „Schwellenklang“ (Glocke) zum Namen LimitBell; App-Symbol ggf. tauschen.
4. TestFlight (testflight.yml) nach grünem Prüflauf, Bildschirmfotos, STORE.md prüfen (LimitBell), Projektseite + Meldung.

## Nächste Schritte (Teil 3, erledigt/abgelöst)
1. ERLEDIGT (grün). Jetzt Prüflauf 49390307278 prüfen; danach -leitbild (ab 87585362) in -lauf mergen und pushen (neuer Lauf mit Video-Verbesserungen); bei Fehlern auf -leitbild beheben, wieder in -lauf mergen. Alt: Prüflauf 49332429589 (claude/preisalarme-leitbild-lauf, Stand 3d14ca95 = erste Fassung) prüfen: gh api repos/nielspiter/neue-app/actions/runs/49332429589/jobs.
   Stand 23:50: noch in der Mac-Warteschlange. Nicht durch neuen Push ersetzen, solange er wartet (Platz in der Schlange). Danach: Fehler auf -leitbild beheben,
   -leitbild in -lauf mergen (aktive_apps.txt bleibt „Preiswacht“), Push OHNE [skip ci] → neuer Lauf mit Platz-1-Fassung.
2. ERLEDIGT (Teil 3): Markenprüfung Lowtag/Lowmark (Websuche EUIPO/USPTO, Domains), Ergebnis in marke/NAMEN.md. Hält Lowtag: Markenidee + ≥ 3 Logo-SVGs (marke/), Blindbewertung,
   dann Umbenennung (CFBundleDisplayName in Resources/*/InfoPlist.strings, Texte mit „Preiswacht“, STORE.md; Ordner/Zweig bleiben).
3. Astra Runde 2 Name/Logo abholen (frage-design-preiswacht-name-2.md), ggf. Runde 3, dann ohne Rückfrage übernehmen und umbenennen; Entwurf-Antwort abholen (Guthaben seit 20:20 Wien da; Ergebnis-Dateien auf cznay1 prüfen, ggf. Lauf starten wenn keiner läuft) (frage-design-preiswacht-entwurf-1, -name-1): Abstimmung bis 3 Runden, Ergebnis entwuerfe/abstimmung.md.
4. Grundstil aus Markenidee ableiten (SOLL 19:50 Nr. 3d); Abschnitt „Marke und Gestaltung“ in SOLL.md ergänzen.
5. Prüflauf grün → TestFlight (testflight.yml), Bildschirmfotos, Projektseite + Meldung.

## Aufgaben (Projektseite projekte/preisalarme.json)
| Nr | Aufgabe | Status |
|---|---|---|
| 1–9 | Leitbild, Videos-Auftrag, Soll | erledigt 14.12. |
| 10 | Aufbau-Variante: quiet · counter · rows · planThenMain · comparison · checklist · corners · stepper · panel | erledigt 14.12. |
| 15–20 | App-Ordner, Bau, 8 Sprachen | erste Fassung 14.12. |
| 11–13 | Entwürfe Runde 1 (30 Bildschirme, 5 Stile), blinde Bewertung | erledigt 14.12. |
| 14 | Platz 1 eingebaut; Astra-Abstimmung wartet auf Guthaben | in Arbeit |
| 26 | Store-Texte 8 Sprachen vollständig (Bildschirmfotos offen) | in Arbeit |
| 33 | Internationaler Name (Runde 1: Lowtag), Logo | in Arbeit |
| 34 | Hürde: Astra-Guthaben leer | offen |
| 21–29 | Gegenlesen, Prüflauf, TestFlight, Store, Hürden, Einreichen | offen |

## Meilensteine
Leitbild/Soll 14.12. (erledigt) · Erste Fassung 16.12. · Entwürfe+Astra 17.12. · TestFlight 18.12. · Hürden 8.1.2027 · App Store 20.1.2027 (Schätzungen).
