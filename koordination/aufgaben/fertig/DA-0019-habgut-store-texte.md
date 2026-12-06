# DA-0019 Habgut: Store-Text-Entwurf aus dem echten Funktionsumfang

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein ehrlicher Store-Text-Entwurf DE+EN für Habgut (Untertitel, Werbetext, Beschreibung, Stichworte), jede Aussage durch eine vorhandene Funktion belegt (inkl. nahe Fassung HG-1 bis HG-6). |
| Abnahmekriterien | Neue Datei `Apps/Habgut/docs/store-texte-entwurf.md` mit Tabelle Aussage → Datei/Funktion; keine unbelegten Zahlen oder Versprechen, keine Versicherungs- oder Rechtsaussagen; Feldlängen eingehalten (Untertitel 30, Stichworte 100 Zeichen); nur Doku, `[skip ci]`. Kern nicht ändern. |
| Eingaben | `Apps/Habgut/APP.md`, `SOLL.md`, Sammelzweig `claude/zugang2-habgut-nah`; Vorbild `Apps/Wiederwert/docs/store-texte-pruefung.md` (Sammelzweig Wiederwert). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:21 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/90 (an `claude/zugang2-habgut-nah`, nur `Apps/Habgut/docs/store-texte-entwurf.md`, [skip ci]). DE+EN mit Tabelle Aussage → Datei/Funktion (57 Zeilen, Spalte Fassung). Längen: Untertitel 25/26 (≤30), Werbetext 140/142 (≤170), Stichworte 98/92 (≤100), Beschreibung 3967/3802 (≤4000; DE nur 33 Zeichen Luft). Bezahlseite: 5 Raumfotos gratis, Jahresabo mit 7 Tagen gratis, Monatsabo, keine Preise im Text. Bewusst weggelassen: Versicherungs-/Rechtsaussagen (`check.noverdict`), Zeitversprechen, Preise/Konkurrenzvergleich, „nicht gespeichert/nicht zum Training“ beim KI-Dienst (nicht belegt; nur der Vermittler speichert nichts), Länderversprechen, „alles gesperrt“ (Sperre deckt Kamera/Bezahlseite nicht), Funktionen nur der nahen Fassung (`NewSurface.released = false`). Befunde: `APP.md` veraltet (A21-Zustimmung ist im Code: `ScanFlow.swift:336-351`, `AnalysisClient.swift:129`); Sicherung nur lokal, nicht iCloud; vor Einreichen prüfen: 7 Tage gratis in App Store Connect, Platzhalter Name/Anschrift/E-Mail auf Datenschutz-/Support-Seite (Niels), Gerätetest PDF/Sicherung/Sperre. |

Angelegt von Zugang 1 am 6.12.2026 05:19 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0019`, PR in den Sammelzweig `claude/zugang2-habgut-nah`. Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1, 6.12. 05:25 UTC.
