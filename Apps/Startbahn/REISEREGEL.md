# Reiseregel: in welchem Flug sitzt man?
Gültig ab Runde 18. Umgesetzt an einer Stelle (`Sources/Reise.swift`, `Journey`), geprüft von einem Vergleichsmodell, das die App-Regel nicht kennt
(`Tests/ReisemodellTests.swift`). Start, Gratis-Plätze, Erinnerungen und Logbuch fragen alle diese Regel. „Rechte“ hat eine eigene, strengere
(`Faelle.swift`): Dort geht es um Geld, darum fragt sie, wo diese Regel nur annimmt.

## Was die App weiß
Nur, was eingetragen ist: Strecke, geplante Zeiten, neuer Abflug, Ankunft, „annulliert“, „nicht mitgenommen“, Antworten. Von Zug, Bus und Taxi
weiß sie nichts. Darum gibt es für jeden Flug drei Antworten:
- **Ja:** Nichts spricht dagegen, oder der Nutzer hat es gesagt (Ankunft eingetragen, „Mitgeflogen: Ja“).
- **Nein:** ausgefallen, ohne einen abgeflogen, vom Nutzer verneint, durch einen anderen ersetzt, oder man landete erst nach seinem Abflug.
- **Offen:** Der Flug davor fand für einen nicht statt, und nichts zeigt, wie man zum Abflugort kam, oder die Einträge widersprechen sich. Dann
  behauptet die App nichts und fragt.

## Wo eine neue Reise beginnt
Eine einzige Regel, für Hin- und Rückreise am selben Tag genauso wie für dieselbe Reise morgen:

> **Eine neue Reise beginnt mit dem ersten Flug ab einem Ort, von dem man schon weitergeflogen war und an den man nach Plan zurückkam.**

Daraus folgt beides, und mehr braucht es nicht (`Plan.feeds` und `Plan.startsAnew` in `Sources/Reise.swift`):
- **Zubringer:** Ein Flug bringt einen nur so lange zu einem anderen, bis man von dort woandershin weiterflog. Der Flug vom Morgen nach Frankfurt
  führt nicht zum Rückflug am Abend. Fiel der Flug dazwischen aus, ist man noch dort.
- **Ersatz:** Zwei Flüge gehören zu zwei Reisen, wenn man zwischen ihnen nach Plan wieder an ihrem Abflugort ankam. Das gilt in beide Richtungen:
  Weder der Flug von morgen noch der von gestern springt für den von heute ein.
- **Was dabei als Rückkehr zählt:** nur ein Flug, der stattfand. Fiel der Rückflug aus oder ging er ohne einen ab, ist man noch dort. Was selbst
  nur für einen anderen einsprang oder ersetzt wurde, zählt auch nicht.
- **Schon der Zubringer fiel aus:** Ein Flug vom Ziel zurück beweist die neue Reise. Jeder andere kann der Ersatz des Zubringers sein, außer er
  beginnt nach derselben Regel selbst eine neue Reise, etwa weil man vorher direkt nach Hause flog.

Die Regel gilt für Start, Plätze, Erinnerungen, Logbuch und bei „Rechte“ überall dort, wo die App selbst einen Ersatz sucht: für den ausgefallenen
Flug (`Plan.replacement`, `Plan.detour`), für den Anschluss danach (`Instead`), beim Verknüpfen und bei „Mitgeflogen“.
**Früher als geplant geflogen:** Bei „Rechte“ ist ein Flug bis 18 Stunden vor dem ausgefallenen noch der Ersatz (Vorabend). Noch früher ist es
unklar: Dann nennt die App keinen Betrag, sondern fragt. Ist die Ankunft mit dem Ersatz eingetragen, zählt sie. Seit Runde 19 fragt sie auch beim
Vorabend zuerst, ob es Ersatz gab; nach „Ja“ zählt der Flug vom Vorabend.
**Beide Wege ausgefallen (Runde 19):** Fiel zwischen zwei Flügen derselben Strecke auch der geplante Weg zurück aus und liegt der zweite an einem
anderen Tag, kann er die nächste Reise sein. „Rechte“ nimmt ihn dann nicht als Ersatz, sondern fragt beim ausgefallenen Flug nach der Ankunft.
**„Rechte“ ohne Beleg:** Ohne einen Ersatz, der nach dieser Regel zur selben Reise gehört, nennt die App keinen Betrag, sondern fragt.

## Regeln
1. **Reihenfolge.** Die Flüge werden einmal in der Reihenfolge ihres Plans durchgegangen. Für jeden steht dann fest, womit man an seinem
   Abflugort ankam.
2. **Wer Ersatz braucht:** ein ausgefallener Flug, einer ohne den Nutzer, einer, den man nach den Zeiten nicht mehr erreichte.
3. **Was Ersatz sein kann,** in dieser Reihenfolge: dieselbe Strecke; ein Weg über andere Orte ans Ziel; gleich bis zu einem späteren Ziel der
   Reise (ein Flughafen neben dem ersten Ziel ist keins); zuletzt ein Weg ab oder zu einem anderen Flughafen in der Nähe (Zug oder Bus dazwischen), wenn er näher ans Ziel führt.
4. **Was kein Ersatz ist:** ein Flug, mit dem eine neue Reise beginnt (siehe oben), oder einer, zu dem ein eigener Zubringer außerhalb des
   Ersatzwegs führt. „Ersatzflug: Nein“ gilt immer.
5. **Fällt auch der Ersatz aus,** geht es ab dort um ihn, nicht mehr um den ersten Flug.
6. **Was der Ersatz überspringt,** in dem sitzt man nicht.
7. **Knapper Umstieg ist kein verpasster.** Nur ein eingetragener neuer Flug auf derselben Strecke, noch am selben Kalendertag oder in der
   Nacht danach (unter sechs Stunden), ersetzt ihn, oder ein anderer Weg ans Ziel, der losging, als er noch in der Luft war. Dasselbe gilt, wenn man mit der Bahn zum Anschluss wollte.
8. **Pause ab vier Stunden** nach einem ausgefallenen Flug kann ein Aufenthalt sein: Der nächste Flug zählt, wenn man auch ohne Flug dorthin
   kommen konnte. Nach einem Flug, zu dem man gar nicht erst kam, zählt er nur ab dem Ort, an dem man hängen blieb.
9. **Landung an einem anderen Flughafen.** Von dort zum Abflugort rechnet die App mit einer halben Stunde und 100 km in der Stunde. Schneller als
   20 Minuten und 200 km in der Stunde geht es nie: Dann ist der Anschluss sicher weg. Dazwischen ist er **offen**.
10. **Widerspruch heißt Frage.** Ist nur angenommen, dass man in einem Flug saß, und geht es innerhalb eines Tages mit eigenen
    Flügen weiter, aber mit keinem ab dort, wo er landet, dann ist er **offen**.
11. **In der Luft geht vor.** Sitzt man nach den Einträgen gerade in einem Flug, zeigt der Start ihn und nicht einen offenen.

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
| Ersatz landet am Nachbarflughafen, Anschluss nicht zu schaffen | wie „Anschluss weg“, danach der neue | Anschluss nicht | nicht für den Anschluss | Anschluss nicht | fragt |
| Ersatz ab oder zu anderem Flughafen | der eingetragene Flug; der ausgefallene steht darunter | der eingetragene | ebenso | ebenso | fragt, nimmt nichts an |
| Ersatz kommt nach dem Anschluss an | Ersatz, danach „gelandet, Anschluss weg“, bis Neues da ist | wie „Anschluss weg“ | nicht für den Anschluss | Anschluss nicht | eine Reise |
| neuer Anschluss, direkt oder über Umweg | der neue | nur der neue | nur der neue | nur der neue | wie bisher |
| Zug zum Anschluss | „Anschluss gefährdet“, weil niemand es weiß | zählt | ja | **offen: Frage** | Frage |
| Aufenthalt | nächster Flug | zählt | ja | zählt | getrennte Reisen |
| Rückreise am selben Tag, Anschluss dort weg | „gelandet, Anschluss weg“ | Anschluss, bis Neues da ist | nicht für den Anschluss | Anschluss nicht | eine Reise je Richtung |
| dieselbe Strecke noch einmal, gestern oder morgen | jede Reise für sich | alle | alle | alle | getrennt |
