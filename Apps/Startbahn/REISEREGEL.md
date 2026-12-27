# Reiseregel: in welchem Flug sitzt man?
Gültig ab Runde 16. Umgesetzt an einer Stelle (`Sources/Reise.swift`, `Journey`), geprüft von einem Vergleichsmodell, das die App-Regel nicht kennt
(`Tests/ReisemodellTests.swift`). Start, Gratis-Plätze, Erinnerungen und Logbuch fragen alle diese Regel. „Rechte“ hat eine eigene, strengere
(`Faelle.swift`): Dort geht es um Geld, darum fragt sie, wo diese Regel nur annimmt.

## Was die App weiß
Nur, was eingetragen ist: Strecke, geplante Zeiten, neuer Abflug, Ankunft, „annulliert“, „nicht mitgenommen“, Antworten. Von Zug, Bus und Taxi
weiß sie nichts. Darum gibt es für jeden Flug drei Antworten:
- **Ja:** Nichts spricht dagegen, oder der Nutzer hat es gesagt (Ankunft eingetragen, „Mitgeflogen: Ja“).
- **Nein:** ausgefallen, ohne einen abgeflogen, vom Nutzer verneint, durch einen anderen ersetzt, oder man landete erst nach seinem Abflug.
- **Offen:** Der Flug davor fand für einen nicht statt, und nichts zeigt, wie man zum Abflugort kam. Dann behauptet die App nichts und fragt.

## Regeln
1. **Reihenfolge.** Die Flüge werden einmal in der Reihenfolge ihres Plans durchgegangen. Für jeden steht dann fest, womit man an seinem
   Abflugort ankam.
2. **Wer Ersatz braucht:** ein ausgefallener Flug, einer ohne den Nutzer, einer, den man nach den Zeiten nicht mehr erreichte.
3. **Was Ersatz sein kann,** in dieser Reihenfolge: dieselbe Strecke; ein Weg über andere Orte ans Ziel; gleich bis zu einem späteren Ziel der
   Reise; zuletzt ein Weg ab oder zu einem anderen Flughafen in der Nähe (Zug oder Bus dazwischen), wenn er näher ans Ziel führt.
4. **Was kein Ersatz ist:** ein Flug, vor dem man planmäßig wieder am Abflugort war. Er gehört zu einer anderen Reise (Pendler, dieselbe Strecke
   am nächsten Tag). „Ersatzflug: Nein“ gilt immer.
5. **Fällt auch der Ersatz aus,** geht es ab dort um ihn, nicht mehr um den ersten Flug.
6. **Was der Ersatz überspringt,** in dem sitzt man nicht.
7. **Knapper Umstieg ist kein verpasster.** Nur ein eingetragener neuer Flug auf derselben Strecke, noch am selben Tag, ersetzt ihn.
8. **Pause ab vier Stunden** nach einem ausgefallenen Flug kann ein Aufenthalt sein: Der nächste Flug zählt, wenn man auch ohne Flug dorthin
   kommen konnte. Nach einem Flug, zu dem man gar nicht erst kam, zählt er nur ab dem Ort, an dem man hängen blieb.

## Zustände
| Zustand | Start | Plätze | Erinnerungen | Logbuch | Rechte |
|---|---|---|---|---|---|
| gebucht | der nächste Flug | zählt | ja | nach der Landung | nichts |
| verspätet, Umstieg reicht | der verspätete Flug | beide | beide | beide | nach Ankunft |
| verspätet, Anschluss weg | in der Luft der verspätete, danach „gelandet, Anschluss weg“ | Anschluss, bis Neues da ist | nicht für den Anschluss | Anschluss nicht | eine Reise |
| ausgefallen / nicht mitgenommen, nichts eingetragen | dieser Flug, bis zur (erwarteten) Ankunft | zählt nicht | nein | nein | der Fall |
| Anschluss danach, nichts eingetragen | „Anschluss gefährdet“ | zählt | ja | **offen: Frage** | Frage |
| Ersatz auf derselben Strecke | der Ersatz, auch vom Vorabend | nur der Ersatz | nur der Ersatz | nur der Ersatz | Teil des Falls |
| Ersatz über Umweg | immer der Teil, in dem man sitzt oder als Nächstes sitzt | nur der Umweg | nur der Umweg | nur der Umweg | Teil des Falls, sonst Frage |
| zweiter Teil des Umwegs fällt aus | bis zur ersten Landung der erste Teil, dann der ausgefallene | nur der erste | nur der erste | nur der erste | Frage |
| Ersatz gleich ans letzte Ziel | der Ersatz | ohne die übersprungenen | ebenso | ebenso | je nach Buchung |
| Ersatz ab oder zu anderem Flughafen | der eingetragene Flug; der ausgefallene steht darunter | der eingetragene | ebenso | ebenso | fragt, nimmt nichts an |
| Ersatz kommt nach dem Anschluss an | Ersatz, danach „gelandet, Anschluss weg“, bis Neues da ist | wie „Anschluss weg“ | nicht für den Anschluss | Anschluss nicht | eine Reise |
| neuer Anschluss, direkt oder über Umweg | der neue | nur der neue | nur der neue | nur der neue | wie bisher |
| Zug zum Anschluss | „Anschluss gefährdet“, weil niemand es weiß | zählt | ja | **offen: Frage** | Frage |
| Aufenthalt | nächster Flug | zählt | ja | zählt | getrennte Reisen |
| dieselbe Strecke später noch einmal | jede Reise für sich | alle | alle | alle | getrennt |
