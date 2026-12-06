# ZK-9 Zutatenklar: Funde im Foto markieren (später, erst Machbarkeit)

| Feld | Inhalt |
| --- | --- |
| Ziel | Klären und belegen, ob die Auswertung Positionen der gelesenen Zutaten liefern kann; nur dann Funde direkt im Foto markieren. |
| Abnahmekriterien | Schritt 1 (nur Bericht): Probe mit 5 Testfotos, ob der eingestellte KI-Anbieter verlässliche Positionen liefert, Ergebnis mit Zahlen; Schritt 2 nur bei Ja und nach Niels’ Freigabe: Proxy-Schema um Positionen erweitert (Proxy-Tests grün), Kern-Wunsch für Anzeige über dem Foto an Zugang 1; Profil geht weiter nie an den Dienst. |
| Eingaben | `proxy/src/recipes/` (Rezept `halal`), `Apps/Zutatenklar/Sources/Models.swift` (`LabelReading`); Kern `ScanFlowView` (nur lesen); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | X (Fable) |
| Abhängigkeiten | ZK-6; Niels’ Ja; Kern-Wunsch (Zugang 1). |
| Bearbeiter und Prüfer | |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Später. Stützt sich auf Leitbild TagHalal (Nr. 6); Markierung im gelesenen Text gibt es schon (SOLL P2). Kein Einkreisen mit roter Marke (SOLL Abschnitt 12).

Zugang 1, 6.12. 01:20 UTC: laut Bauplan „später“, darum vorerst blockiert.
