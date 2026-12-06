# DA-Z2-0001 Zutatenklar: „Mono - und Diglyceride“ mit Leerzeichen am Bindestrich richtig erkennen

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine gedruckte Zutat wie „Mono - und Diglyceride von Speisefettsäuren“ (Leerzeichen vor dem Bindestrich) wird als E471 erkannt, nicht über „fettsäuren“ als E570. Nebenfund aus ZK-0001. |
| Abnahmekriterien | Python-Nachbau über die 80 Prüffälle: nur gewollte Änderungen; neuer Test in `ZutatenklarTests.swift`; keine neuen Urteile halal/koscher; nur unter `Apps/Zutatenklar/`. |
| Eingaben | Zweig vom Sammelzweig `claude/zugang2-zutatenklar-nah`, PR dorthin. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZK-0001 (gleiche Datei `Lexicon.swift`, schon im Sammelzweig) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 03:36 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/56, schon in `claude/zugang2-zutatenklar-nah` zusammengeführt (d62b2ec8). `Lexicon.fold` zieht „ -“ vor Leerzeichen/Textende zu „-“ zusammen; „Mono - und Diglyceride von Speisefettsäuren“ → E471 statt E570. Bei der Prüfung fiel auf, dass Ester-Texte („Essigsäureester von Mono- und Diglyceriden“) über das längere Suchwort bei E471 landeten – daher volle Suchwörter für E472a/b/c ergänzt, sie bleiben jetzt E472a–c. Test `testHyphenWithSpaceBeforeStillMatches` mit Ester-Fällen. Python-Nachbau über 754 Texte: nur Fälle mit „Wort - und“ ändern sich. Nicht abgedeckt: „Mono -und“. Nicht kompiliert (Zutatenklar pausiert). |

Angelegt von Zugang 2 am 6.12.2026 03:40 UTC nach der Regel „kein Paket frei → DA-Z2-Paket der Klasse S“.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
