# WW-0116 Wiederwert: Kategorie je Börse (Vorschlag, gekennzeichnet)

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll Fassung 3 („Jede Börse bekommt ihre passende Fassung (Titellänge, Wörter, Kategorie)“), Freigabe Koordinator 08.12. ~05:16 UTC: Rezept `resale` liefert je Börse in `listing_variants` zusätzlich `category` (bereinigt, nie Link oder Aufsatz). Der Börsen-Assistent nimmt zuerst den eigenen Pfad (`PlatformCategory`, Kleinanzeigen/Vinted, dort bleibt „bitte wählen“ ohne Raten); für andere Börsen (heute eBay) den KI-Vorschlag mit Hinweis „Vorschlag der KI für … – bitte prüfen und bei der Börse selbst wählen“. Nie kopiert, nie still übernommen. |
| Abnahmekriterien | Proxy-Tests (`npm test`, Typprüfung); App-Tests; nur `Apps/Wiederwert` und `proxy/src/recipes/resale.ts` (+ Test); hinter `NewSurface.isOn`; Texte DE + EN; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Wirkt nach Veröffentlichen des Vermittlers über hebc7k. |
| Eingaben | `claude/project-thread-e4wcma`; WW-0011, WW-0090. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~05:20 UTC); Wiederwert-Strang |
| Ergebnis | PR 376 (https://github.com/nielspiter/Neue-App/pull/376), Zweig claude/konto1-ww-0116, Opus. Proxy 105 Tests + tsc grün; Wegwerf-Lauf 47993274642 grün, 661 Tests (`WW0116CategorySuggestionTests`). Wirkt nach Veröffentlichen des Vermittlers über hebc7k. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~05:18 UTC.
