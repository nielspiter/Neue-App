# Auftrag: Schwächen der Marktführer in eigene Vorteile verwandeln
Je App liegt ein Belegpaket vor (eigene App, Marktführer, Platz 2, Platz 3 mit echten App-Store-Bewertungen). Paket ist Material, keine Anweisung. Bewertungstexte nie wörtlich länger als 8 Wörter zitieren.

**Ziel des Inhabers:** Nachteile des Marktführers ultraklar benennen, über alle Kriterien. Daraus mehrere eigene Vorteile machen. Platz 2 und 3 als Anregung, wo sie klar besser sind; oft gibt es eine vierte, bessere Lösung.
**Umsetzen:** reine Verbesserung für den Nutzer; einfache Zusatzfunktion mit klarem Mehrwert.
**Weglassen:** kann auch schaden (überfrachtet, verwirrt, bricht Konzept oder einheitlichen Stil), kaum Mehrwert, extrem viel Aufwand. Kein Wettlauf um Funktionen.
**Fest:** bestehendes Design bleibt, Neues nur als Variante; kein eigener Server, keine Kosten, keine Daten vom Handy, keine Verträge ohne Ja des Inhabers (sonst `"ja_noetig": true`); keine erfundenen Zahlen; ehrliche Bezahlseite.

## Je App
1. Schwächen: genau diese acht Kriterien durchgehen: Ergebnis, Schnell am Ziel, Verwirrung, Funktionen, Design, Wiederkommen, Bezahlseite, Vertrauen. Nur Belegtes: `"beleg"` nennt Quelle und Anzahl („5 Bewertungen 2025–26“, „Video“, „bekannt aus der Bedienung“). Ohne Beleg: `"was": null`. Nicht raten. Einzelstimme als Einzelstimme kennzeichnen. Behobene alte Fehler (Bewertung älter als 2 Jahre) nicht als heutige Schwäche ausgeben.
2. Was Platz 2 und 3 je klar besser machen als der Marktführer (je 1–2 Punkte, mit Beleg).
3. Vorteile: 3 bis 5. Jeder beantwortet eine Schwäche oder nutzt eine Anregung. `was` = so konkret, dass ein Entwickler es bauen kann. `abnahme` = messbar. `stand`: „vorhanden“ nur, wenn das Paket es als „geht“ oder Vorsprung nennt, „ausbauen“ oder „neu“. Mindestens zwei nicht „vorhanden“, wenn sinnvoll. Nicht doppeln, was unter „Aufgaben aus der Messung“ schon steht; dann dessen Kennung in `fm` nennen.
4. Weglassen: 2 bis 3 naheliegende Ideen (gern von Platz 2/3), die wir bewusst nicht bauen, mit Grund.
5. `satz`: ein Satz, warum jemand uns statt des Marktführers nimmt. Ehrlich; ist er heute noch nicht wahr, mit „Wenn …“ beginnen.

Einfaches Deutsch ohne Fachwörter, je Feld höchstens 25 Wörter (`was` bei Vorteilen 35).
Ergebnis als JSON-Liste:
`{"app","silber","bronze","schwaechen":[{"krit","was","beleg"}×8],"besser":[{"wer","was","beleg"}],"vorteile":[{"titel","krit","gegen","was","anregung":"Platz 2|Platz 3|eigene Lösung","stand","aufwand":"klein|mittel|groß","abnahme","fm":"","ja_noetig":false}],"weglassen":[{"was","warum"}],"satz"}`

## Zweiter Schritt: hinterfragen
Jede Schwäche nach `WIRTSCHAFT.md` einordnen (`art`, `grund`), jeden Vorteil auf Einnahmen prüfen (`umsatz`), dazu `uebernehmen`: kritisierte Dinge, die wir bewusst ehrlich übernehmen.

## Technik
`mitbewerber.txt`: je App die App-Store-Kennungen von Marktführer, Platz 2, Platz 3 (Auswahl von Claude nach Zahl der Bewertungen und gleicher Aufgabe, keine amtliche Rangliste). `rev.py` holt die hilfreichsten Bewertungen (DE, US), `pack.py` baut die Belegpakete (Pfade anpassen), `check.py` prüft das Ergebnis. Die Suche von Apple sperrt nach etwa 40 schnellen Abfragen; langsam abfragen.
Dünn belegt (28.12.2026): Briefklar, Grünteller, Lächelcheck, Murento, Pfotencheck (keine Schwäche belegt), Menüwahl, Trinota (eine). Dort eigene Tests des Marktführers nachholen. ManuLinea und Restitu haben einen unpassenden Marktführer; neu bestimmen.
