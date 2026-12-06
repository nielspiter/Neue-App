# DA-0013 Wiederwert: Store-Texte (STORE.md) gegen den echten Funktionsumfang prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Jede Aussage in `Apps/Wiederwert/STORE.md` ist durch eine vorhandene Funktion (inkl. nahe Fassung) belegt, jede Aussage durch eine vorhandene Funktion belegt, wie DA-0010 für GainPlate. |
| Abnahmekriterien | Neue Datei `Apps/Wiederwert/docs/store-texte-pruefung.md` mit Tabelle Aussage → Datei/Funktion, Korrekturvorschläge DE+EN; keine Zahlen, Bewertungen oder Versprechen, die nicht belegt sind; Längen der Felder eingehalten (Untertitel 30, Stichworte 100 Zeichen); nur Doku, `[skip ci]`. Kern (`Packages/PhotoCore`) nicht ändern. |
| Eingaben | `Apps/Wiederwert/STORE.md`, `APP.md`, `SOLL.md`, Sammelzweig `claude/zugang2-wiederwert-nah`; Vorbild `Apps/GainPlate/docs/store-texte-pruefung.md` auf `rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:31 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/71, schon in `claude/zugang2-wiederwert-nah` zusammengeführt. Neue Datei `Apps/Wiederwert/docs/store-texte-pruefung.md`: 56 Aussagen, 39 belegt, 14 teilweise, 2 nicht belegt, 1 nur am iPhone prüfbar; Ersatztexte DE+EN. Wichtig: deutsche Beschreibung 4125 Zeichen (Grenze 4000); „nach Gebühren der Plattform“ – Gebühr im Kern `.none`; Datenschutz-Satz ohne Gerätekennung/Rückfragen; `docs/wiederwert/privacy.html` hat noch Platzhalter beim Verantwortlichen (Niels muss füllen); Prüfhinweis „Fragen überspringbar“ falsch (nur Marktplatz-Frage). Liste fehlender Aussagen zu Datenschutz und Bezahlung. Nur gelesen, nicht kompiliert. |

Angelegt von Zugang 1 am 6.12.2026 04:27 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0013`, PR in den Sammelzweig `claude/zugang2-wiederwert-nah`. Zusammenführen macht Zugang 1.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
