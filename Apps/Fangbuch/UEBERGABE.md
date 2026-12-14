# Übergabe Fangbuch (Bau-Chat, Zugang 1) · Stand 14.12.2026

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

## Offen (nächste Schritte, in dieser Reihenfolge)
1. Aussehen nach Platz 1 je Bildschirm (`entwuerfe/README.md`): Start-A1 (Knopf oben, Am-Wasser-Zeile, Schonzeit-Hinweis, letzte Fänge),
   Fang-B2 (Urteil ganz oben), Leiste-A1, Fangbuch-A1, Statistik-B1, Profil-A1. Sobald die Wahl des Inhabers kommt, danach richten.
2. „Ich“: Kopf mit Fänge · Arten (Profil-A1), Gruppen Regeln/Fangbuch/Konto.
3. Danach ein Prüflauf (Ja der Steuerung für die Testversion), Bildschirmfotos prüfen, Testversion.
4. Leitbild-Lücken am echten iPhone schließen (Menünamen, deutsche Preise).
