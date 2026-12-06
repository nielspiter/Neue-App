# WW-0013 Wiederwert: Konzeptnotiz „Eintippen ohne Foto“ (nicht bauen)

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine Konzeptnotiz, wie ein Teil ohne Foto per Text angelegt werden kann, mit genauem Kern-Wunsch (Textmodus wie GainPlate „Beschreiben statt fotografieren“). |
| Abnahmekriterien | Datei `Apps/Wiederwert/docs/konzept-eintippen-ohne-foto.md`: Nutzen, Ablauf in 5–7 Schritten, nötige Kern-Änderung (Schnittstelle, Dateien in `Packages/PhotoCore`, nur beschreiben), Proxy-Rezept-Änderung, Risiken (Ehrlichkeit ohne Foto-Beleg), Aufwand; nichts bauen, nur Doku, `[skip ci]`. Nur hinter `NewSurface`, nur Wiederwert-Dateien, Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 024d78f8; Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:32 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/98 nach e4wcma (Basis 382c779e; seit 024d78f8 nur Bildschirmfotos dazu), nur neue Datei `Apps/Wiederwert/docs/konzept-eintippen-ohne-foto.md`, nichts gebaut. Befund: Kern kann Text ohne Foto schon senden (`AnalysisClient.analyze(_:text:)`, AnalysisClient.swift:59–71); Engpass ist das Proxy-Rezept `resale` ohne `allowsTextOnly` (Proxy lehnt mit `missing_image` ab, proxy/src/index.ts:268); `ScanResult.image` = `images[0]` (ScanFlow.swift:141) passt nicht zu Text. **Kern-Wunsch an Zugang 1:** (1) Pflicht: `resale.ts` `allowsTextOnly: true` + Regeln für Text (nur übernehmen, was der Text nennt; Zustand „bitte prüfen“; breitere Spanne), mit Tests – ca. 60–90 Min.; (2) empfohlen: Kern-Text-Weg `TextScanFlowView`/`TextScanResult` ohne Bild, nur hinzufügend – 2–3 Std.; (3) Ausweichweg ohne Kern: eigenes Blatt wie GainPlate (+1,5–2 Std. in der App). App-Teil 3,5–4,5 Std. Ehrliche Grenzen: kein Beleg für Marke/Größe/Zustand, Preis noch unsicherer, Plattformen verlangen ein Foto. Offen: Patch `wiederwert-korb2` war nicht erreichbar, abgleichen. |

Angelegt von Zugang 1 am 6.12.2026 06:56 UTC auf Wunsch des Wiederwert-Strangs (Abgleich Leitbild 6.12.). Eigener Zweig `claude/zugang2-ww-0013` von e4wcma 024d78f8, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt. Wiederwert ist in der CI pausiert: Swift sorgfältig ohne Mac prüfen (Importe, Optionals), Tests schreiben; sie laufen über WW-0010.

Übernommen nach e4wcma (ba71046e) durch den Wiederwert-Strang, 6.12. 07:53 UTC.
