# DA-0023 Wiederwert: APP.md und SOLL.md an die nahe Fassung angleichen

| Feld | Inhalt |
| --- | --- |
| Ziel | APP.md und SOLL.md von Wiederwert beschreiben den heutigen Stand (nahe Fassung in e4wcma, TestFlight Build 116), nicht den alten. |
| Abnahmekriterien | Jede geänderte Aussage mit Datei/Funktion belegt; Abschnitt „Was sich mit der nahen Fassung geändert hat“; offene Punkte (W-12 Gerätetest, Preisart bei Vinted/eBay, KI-Preis später) klar markiert; nur diese zwei Dateien. Nur Doku, Commit mit `[skip ci]`. |
| Eingaben | `Apps/Wiederwert/APP.md`, `SOLL.md`, Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1), Zweig `claude/project-thread-e4wcma`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:31 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/96 nach e4wcma, nur `Apps/Wiederwert/APP.md` und `SOLL.md`, mit Quelldatei je Aussage. Veraltet war: „WW-1 bis WW-9 nicht gebaut, Schalter aus“ (gebaut sind WW-1–8; TestFlight ab Werk an, App Store aus, `released = false`), Fotoleiste/Preisart/Vorschau/Erfolgsseite als „fehlt“, Jahrespreis 30,99 € (App: 39,99 €/4,99 €), Fahrplan-Umbau 3.12. als „nicht gebaut“. Neu: Abschnitt „Was sich mit der nahen Fassung geändert hat“ (APP.md Tabelle, SOLL.md §16 N1–N11), Spalte „Stand 6.12.“ in 13.1. Offen markiert: W-12 Gerätetest (Inhaber), Preisart bei Vinted/eBay nicht belegt, KI-Preis nicht gebaut, Preis in App Store Connect (Inhaber; STORE.md-Vorschlag 7,99 €/Monat mit Frist 11.12.), Build 116 nur laut Auftrag. |

Angelegt von Zugang 1 am 6.12.2026 06:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0023`, PR nach `claude/project-thread-e4wcma`. Zusammenführen macht Zugang 1.

Übernommen nach e4wcma (ba71046e) durch den Wiederwert-Strang, 6.12. 07:53 UTC.
