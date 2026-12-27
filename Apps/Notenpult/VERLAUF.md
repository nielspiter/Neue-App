# Verlauf Notenpult

| Zeit | Konto | Anweisung | Ergebnis |
|---|---|---|---|
| 14.12.2026 ~19:30 Wien | 2 | Startauftrag koordination/start/instrument.md | Branchenführer Simply Piano, LEITBILD.md, SOLL.md Fassung 1 |
| 14.12.2026 ~21:30 Wien | 2 | (Fortsetzung Startauftrag) | Entwürfe v1 + Bewertung, App geschrieben, Stichplatte eingebaut, Prüflauf gestartet; Astra wegen Guthaben gestoppt |
| 14.12.2026 Teil 2 | 2 | Fortsetzung (Übergabe Teil 1): CI auswerten, Astra, Platz 1, Name/Logo, bis TestFlight | Platz 1 eingebaut, Countdown, Zeichen, Namensprüfung, 3 Logos; Prüflauf 49341410118 |
| 14.12.2026 ~21:50 Wien | 2 | Wecker (stündliche Runde) | CI grün; 35 Videos gelesen, 40 bestellt; TestFlight-Hürde (App-Store-Connect-Eintrag) eingetragen; Astra läuft |
| 14.12.2026 ~23:00 Wien | 2 | Wecker (stündliche Runde) | Astra-Namensantwort: NotaVolta gemeinsam gewählt und eingebaut, Logo vorläufig, Astra Logo-Runde 2; Übergabe an Teil 3 (Großauftrag 23:05 Varianten neu) |
| 14.12.2026 ~23:10 Wien | 2 | Teil 3 Start: Großauftrag 23:05 (alle Grundstile + Varianten neu, leicht und modern, kein Beige) | Alte Entwürfe nach entwuerfe/alt/; Claude 3 Grundstile (Volta, Kammerton, Pianissimo) + 21 Varianten (v2); Astra-Auftrag Fassung 2 und blinde Astra-Bewertung Runde 1 gestellt; Stil Volta vorläufig in NotenpultStyle.swift (Mona Sans, Pillen-Knöpfe, feine Linien) |
| 15.12.2026 ~03:50 Wien | 2 | Wecker (Teil 3 ohne Wecker) | CI grün (Volta); Astra-Antworten eingelesen; Abstimmung v2 Runde 1: einig 1,3,4,5, uneinig 2,6,7 + Stil |
| 15.12.2026 ~08:00 Wien | 2 | Wecker (Teil 3 ohne Wecker) | Abstimmung v2 Runde 2: Einigung mit Astra – Stil Kammerton, 2-2, 6-3, 7-4 |
| 26.12.2026 Runde 6 | 1 | Mitlaufen nur, wenn das Stück sicher durchgeht; nach dem Spielen nur die Frage; Schatten und nicht erkannte Noten | Neues Feld `bar_flow` im Rezept (Proxy vor der App veröffentlichen; ohne das Feld läuft nichts mit) |
| 26.12.2026 Runde 7 | 1 | Feinschliff: Note nie im Text, Worte statt Zeichen, nicht erkannte Noten ohne Kasten, leeres Pult mit Kamera | Neue Angabe `areaBars` je Abschnitt (freiwillig, alte Daten lesbar); Rezept und Proxy unverändert |
| 27.12.2026 Runde 8 | 1 | Absturz beim mehrfachen Verbinden von Abschnitten, nie eine leere Notenfläche | `areaBars` wird nur noch geprüft gelesen, Überlappung zählt; bis das Blatt gerechnet ist, steht das Foto da; fehlende Bilddateien verschieben keine Seite mehr; Aufnahmen gehen beim Verbinden mit |
| 27.12.2026 Runde 9 | 1 | Üben entrümpelt, Notenzeilen bündig, Hauptknopf am Stück, Löschen als Blatt | „Ohne Metronom“ ist jetzt ein Schalter neben dem Tempo; Rand der Noten 16, Taktzahlen rücken über den Zeilenanfang; neue freiwillige Angabe `bars` je Aufnahme (alte Daten lesbar), „Früher gegen heute“ vergleicht nur gleiche Takte. „Foto der Noten hinzufügen“ statt „fotografieren“, weil dort die Fotos des iPhones aufgehen |
| 27.12.2026 Runde 10 | 1 | Dreistellige Taktzahlen, verschachtelte Abschnitte, Hinweise zu Takten und Metronom | Die Suche nach der Taktzahl endet an der ersten leeren Bildzeile; liegt ein gelesener Abschnitt in einem anderen (1–8 und 5–6), wird daraus 1–4 und 5–8, geteilte Grenztakte (1–8 und 8–16) bleiben; stehen andere Takte da als der Abschnitt hat, sagt es die Seite |
