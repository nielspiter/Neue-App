# Menüwahl, Lauf 4 (28.12.2026)

Auftrag: L-2, L-1, L-3, L-4 aus `nachpruefung/Menuewahl.md`, „28.12., Funktion nach Lauf 3“, dazu `user_note` entfernen und Datenschutzseite.

| Was | Nummer |
| --- | --- |
| App-Stand `claude/menuewahl-leitbild` | `b7666d18b04030321f7f2a11a88fe135a773e9d7` |
| Kern: Ordner nicht in die Geräte-Sicherung (unverändert übernommen aus `3632b5fb7`) | `a513771eba819747f8014613d5245d06214e2241` |
| Kern L-4: Ablauf und Zustimmung (setzt den Commit darüber voraus) | `020271c3bdf4cc5917ccb05d4608ac8343d5260e` |
| Kern L-3: Zählen mit Notiz (setzt `81a980115` voraus) | `ebf03ef633472f689b5397d2eb1e43ad8878308b` |
| Prüfzweig `claude/pruef-menuewahl4` | `1d486cd057115be6838f6ab5ae115785590f1f67` |
| Prüflauf mit Kern-Tests | 52258647057 |
| Voller Fotosatz | 52258662898 |

## Stand der Prüfung
- Linux-Nachbau ohne Ansichten: 89 Tests, 0 Fehler. 23 Tests und `DatenblattTests` brauchen iOS und liefen dort nicht. Langsamster eigener Test unter 2 Sekunden.
- Gegenprobe: fünf Stellen absichtlich kaputt gemacht, die Tests zu L-1, L-2 und L-3 schlagen an.
- Dienst: 172 von 172 Tests, Typprüfung ohne Fehler. Übersetzungsprüfung ohne Fehler.
- **Erster Mac-Bau der App:** Der Stand aus Lauf 3 (`8047a5599`) ließ sich im Foto-Lauf 52219760127 bauen, ohne Baufehler. Der jetzige Stand ist noch nicht auf einem Mac gebaut.
- **Kern-Tests sind noch nie gelaufen**, auch die aus Lauf 3 nicht. Unter Linux liefen nur zwei der vier neuen Tests zum Zwischenspeicher (Löschen nach Ablauf, beim Lesen und beim Speichern).
- Alle vier Kern-Commits in Reihenfolge auf `hebc7k` (`870de4ef4`) gerechnet: kein Konflikt. Dort nicht gebaut.

## L-2: „laut Karte vegan“
- **Regel:** Das Wort zählt nur im ersten Teil des Namens, vor „mit“, „und“, „auf“ und ihren Entsprechungen, oder wenn es für sich steht („Linsencurry (vegan)“). Es zählt nicht bei „auf Wunsch“, „kann“, „nicht“, Fragezeichen und „Rind / Vegan“.
- **Wortliste:** Sie bleibt an. „Rindfleischburger mit veganer Mayo“ fliegt bei vegan heraus. Heißt das Gericht vegan und nennt der Name zugleich Fleisch, Fisch, Ei oder Milch („Vegan chicken curry“), oder widerspricht die Beschreibung, heißt es „erst fragen“. Bekannte Ersatzgerichte (Schnitzel, Käsekuchen, Cheeseburger …) bleiben „laut Karte vegan“.
- **Allergien** sind von der Regel nicht berührt.

| Liste (`Tests/Ernaehrungsnamen.swift`) | Zu Unrecht „laut Karte“ | Harmloses fragt unnötig |
|---|---|---|
| 103 Namen, vor dem Bau geschrieben, alter Stand | 50 von 55 | 0 von 48 |
| dieselben, erste Messung mit neuer Regel | 0 von 55 | 0 von 48 |
| 47 weitere, nach dem Bau geschrieben, erste Messung | 2 von 27 | 3 von 20 |
| beide Listen, jetziger Stand | 0 von 82 | 3 von 68 |

Die zwei Fehler der zweiten Liste („Pasta senza opzione vegana“, „Waffle vegan syrup“) sind behoben. Die erste Liste habe ich selbst geschrieben und die Regel danach gebaut; aussagekräftiger ist die zweite. Unnötig fragen noch „Vegan Mac and Cheese“, „Vegane Lasagne mit Linsenbolognese“, „Tagliatelle al ragù vegano“.

## L-1: Die KI entwarnt nie
- Versteht das iPhone die Notiz nicht sicher als harmlos, steht „erst fragen“ und der Hinweis, dass sie nicht sicher verstanden ist. Die Meldung der KI kann nur noch etwas hinzufügen.
- „Makes me sick“, „mi fa male“, „mir wird schlecht“, „schwillt“, „Notfallset“ und Ähnliches zählen neben einer Zutat als Allergie. 20 eigene Notizen: 19 bei der ersten Messung erkannt, jetzt 20, mit und ohne „harmlos“ der KI.
- **Preis:** Von 36 harmlosen Notizen fragten bei der ersten Messung 14 unnötig, nach Ergänzung der Wörter 5. Die Ergänzung kam aus derselben Liste, bei fremden Notizen wird es öfter sein. Übrig sind Wünsche mit einer Zutat („Heute Lust auf Fisch“).
- Zwei Erwartungen im alten Test sind umgedreht („Heute gern Fisch“ und „Romantischer Jahrestag“ mit „harmlos“ der KI): Früher still, jetzt Nachfrage. Das ist die neue Regel, strenger als vorher.
- Nebenfund behoben: „sharing“ galt als Fisch (enthält „haring“).

## L-3: Zählen mit Notiz
Klein und ohne Folgen für andere Apps, deshalb gebaut: `countsWithNote` ist freiwillig, ab Werk aus. Sortiert allein die Notiz alles aus, zählt der Versuch nicht mehr; der Satz auf der Seite stimmt damit. Kern-Test und App-Test dabei.

## L-4: Zwischenspeicher
- Abgelaufene Antworten werden beim Start und bei jedem Lesen oder Speichern gelöscht.
- Zustimmung zurücknehmen leert den Speicher. Eine Auswertung, die dann noch läuft, legt nichts mehr ab.
- Ein vorhandener Ordner kommt schon beim Start aus der Sicherung, nicht erst beim nächsten Speichern.
- **Folge für alle Apps:** Wer die Zustimmung zurücknimmt und wieder gibt, zahlt für dasselbe Foto einen neuen Versuch.
- **Einzelner Besuch:** Die zugehörige Antwort wird nicht mitgelöscht. Der Besuch kennt ihren Schlüssel nicht; dafür müsste der Kern ihn im Ergebnis mitgeben, eine Löschfunktion anbieten und die App ihn am Besuch speichern. Die Datenschutzseite sagt das offen.

## Dienst und Datenschutzseite
- `user_note` ist aus `menu.ts` heraus (Schema, Anweisung, `finalize`), der Test prüft, dass es nicht zurückkommt. Fassung bleibt 3, nichts veröffentlicht. In den Antworten stehen weiter `note_check` und die Frage ans Personal.
- Seite in 8 Sprachen: Antworten bis zu 14 Tage auf dem iPhone, danach beim nächsten Öffnen gelöscht, sofort bei „Alle Daten löschen“ und Rücknahme der Zustimmung, nicht beim Löschen eines Besuchs, nicht in der Sicherung. Nicht veröffentlicht. Sie stimmt erst mit den Kern-Commits oben.

## Offen
- Ergebnis von Prüflauf und Fotos; Warnungen auf 14*, 15*, g14* ansehen.
- Neue Texte nicht muttersprachlich gelesen. Echte Antworten der KI fehlen. K8 (Fassung 3 veröffentlichen).
- Die übrigen Datenschutzseiten nennen den Zwischenspeicher laut Nachprüfung noch nicht.

## Läufe
Abgebrochen: 52219898822 (App-Bau und Kern-Tests nicht begonnen). 52219760127: Der erste Abbruch blieb ohne Wirkung, der App-Bau lief durch; beim zweiten Abbruch wartete nur noch der Foto-Teil, die Fotos wären veraltet gewesen. Prüf-Arbeitsbaum entfernt.
