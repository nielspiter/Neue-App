# DA-Z2-0001 Zutatenklar: „Mono - und Diglyceride“ mit Leerzeichen am Bindestrich richtig erkennen

| Feld | Inhalt |
| --- | --- |
| Ziel | Eine gedruckte Zutat wie „Mono - und Diglyceride von Speisefettsäuren“ (Leerzeichen vor dem Bindestrich) wird als E471 erkannt, nicht über „fettsäuren“ als E570. Nebenfund aus ZK-0001. |
| Abnahmekriterien | Python-Nachbau über die 80 Prüffälle: nur gewollte Änderungen; neuer Test in `ZutatenklarTests.swift`; keine neuen Urteile halal/koscher; nur unter `Apps/Zutatenklar/`. |
| Eingaben | Zweig vom Sammelzweig `claude/zugang2-zutatenklar-nah`, PR dorthin. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | ZK-0001 (gleiche Datei `Lexicon.swift`, schon im Sammelzweig) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 03:40 UTC |
| Ergebnis | |

Angelegt von Zugang 2 am 6.12.2026 03:40 UTC nach der Regel „kein Paket frei → DA-Z2-Paket der Klasse S“.
