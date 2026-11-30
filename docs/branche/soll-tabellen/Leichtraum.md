# Soll-Tabelle: Leichtraum

Stand 2026-11-30 · erzeugt aus `daten/Leichtraum.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Foto vom unordentlichen Raum: kleine Ausmist-Aufgaben, eine nach der anderen, und der Mensch entscheidet je Ding

„Foto vom Zimmer, Plan in kleinen Schritten“ gibt es schon dreimal, alle aus den USA und für Menschen mit ADHS gedacht: Clean AI, „Zimmer aufräumen in Schritten“ und Mopkin. In Deutschland ist keine davon eingeführt. Geliebt wird hier Tody, ein ruhiger Putzplan ohne Foto. Verglichen wird deshalb mit den drei Foto-Apps (Clean AI mit deutschem Text, „Zimmer aufräumen“ mit Vorlesen, Mopkin als bester Ablauf) und den zwei beliebtesten Haushalts-Planern im deutschen Store (Tody, Tidy).

**Unser Preis:** Monat 5,99 €, Jahr 26,99 €, 7 Tage kostenlos (entschieden von Niels, 10 % unter Clean AI; steht nicht in PREISE.md, aber im Datenblatt der App) · **Geprüfte Punktzahl:** 69,5 von 100 (unabhängiger Prüfer, 28.11., Fassung 3.2), nicht einreichbar

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Clean AI | USA / Deutschland | 4,7 Sterne (300 USA), DE 5,0 (7) | Woche 2,99 €, Jahr 29,99 €, einmalig 59,99 € | Foto ergibt Plan, deutscher Text |
| Zimmer aufräumen | USA | 4,7 Sterne (176 USA) | Woche 5,99 €, Monat 6,99 €, Jahr 39,99–44,99 € | Foto in Schritten, liest vor |
| Mopkin | USA | 5,0 Sterne (24 USA) | nicht auslesbar | Bester Ablauf: Kraft wählen, ein Schritt, Hauptvorlage |
| Tody | Deutschland / international | 4,7 Sterne (2.115 DE), geschrieben 4,7 | einmalig 9,99 €, Duo 24,99 €, Familie 39,99 € | Beliebtester Haushalts-Helfer |
| Tidy | Deutschland / international | 4,6 Sterne (228 DE) | Monat 5,99 €, Jahr 24,99 € | Putzplan mit Belohnung |

## Design und Optik

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhige Startseite mit genau der nächsten Aufgabe | k. A. | k. A. | ●●● ein Knopf „Foto vom Chaos“ | k. A. | k. A. | „Heute“: eine Aufgabe, Uhr, „Dein Warum“ | **Umgesetzt** |  |
| Erscheinungsbild | Eigenes Gesicht | k. A. | k. A. | ●●● eigene Figur und Welt | ● alte Oberfläche | k. A. | Eigener Start mit Aufgabe des Tages und Uhr | **Teilweise** | Prüfer: Zustimmung, Profil, Bezahlseite sehen aus wie bei den Schwester-Apps; Leiste verdeckt Inhalte |
| Tonfall | Freundlich, nichts Wertendes, kein Befehlston | k. A. | k. A. | ●●● „gut, wenn ich überfordert bin“ | k. A. | k. A. | „Fertig ist besser als perfekt“, Vorschläge als Fragen | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Aufgabe ohne Bezahlen | ● Bezahlseite vor dem ersten Foto | ● Foto verbraucht, kein Plan | ●● gratis | k. A. | k. A. | Gratis-Auswertung, Fehlversuch zählt nie | **Umgesetzt** |  |
| Einstieg | Ohne Konto, kaum Einrichten | k. A. | k. A. | ●●● | ● alles von Hand anlegen | k. A. | Zwei Fragen, dann sofort das erste Foto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●● | ●● | – nur Englisch | ●●● | ●● | Deutsch und Englisch | **Umgesetzt** |  |
| Ablauf | Zeit und Kraft vor dem Plan wählen | k. A. | k. A. | ●●● „wie viel Energie hast du?“ | k. A. | k. A. | „5 Min., 15 Min., 1 Std.“, auch jederzeit auf „Heute“ | **Umgesetzt** |  |
| Ablauf | Wenige Tipper bis zur laufenden Uhr | k. A. | k. A. | ●●● etwa 3 | k. A. | k. A. | Beim zweiten Mal 1 Tipper bis die Uhr läuft | **Teilweise** | Am Gerät nicht gezählt |
| Ablauf | Reihenfolge frei wählen, „Später“ | k. A. | k. A. | ●●● „nicht dieser“ | ● nicht sortierbar | k. A. | „Als Nächstes“ und „Später“ an jeder Aufgabe | **Umgesetzt** |  |
| Ablauf | Rückgängig machen | k. A. | k. A. | ●● | k. A. | k. A. | Häkchen zurücknehmen | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | – kein Foto | – kein Foto | Plan in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Aufgaben beziehen sich wirklich auf das Bild | ●● | ●● | ●●● | – | – | Jede Aufgabe nennt eine Stelle aus dem Foto | **Teilweise** | Kein Direktvergleich mit einer allgemeinen KI, kein Freigabe-Lauf; Modellwahl vor dem Einreichen |
| Auswertung | Sagt, was sie nicht sehen kann | k. A. | k. A. | k. A. | – | – | „Die Schranktür ist zu, was dahinter liegt, sehe ich nicht“ | **Umgesetzt** | Eigenes, mit Bild belegt |
| Auswertung | Unbrauchbares Foto zählt nicht | k. A. | ● Foto verbraucht | k. A. | – | – | Unbrauchbare und Nachher-Fotos kosten keine Auswertung | **Umgesetzt** | Mit Test belegt |
| Daten | Privates im Foto wird nicht ausgewertet | ● Bilder-Verwendung nicht abschaltbar | k. A. | ●● KI abschaltbar | ●● kein Foto | ●● kein Foto | Personen, Unterlagen, Bildschirme werden nicht beschrieben | **Teilweise** | Nur in der KI-Anweisung; nicht mit Testfotos geprüft |
| Daten | Daten nur auf dem iPhone | ● | k. A. | ●●● | k. A. | k. A. | Alles lokal, Datenschutz-Satz vor dem ersten Foto | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Plan aus dem Foto | Foto ergibt Aufgaben mit Dauer | ●● | ●● | ●●● | – | – | Aufgaben mit Zeitspanne und Grund | **Umgesetzt** |  |
| Plan aus dem Foto | Ein Schritt zur Zeit | ●● klarere Schritte | ●● | ●●● | ●● | k. A. | Genau eine Aufgabe „dran“, Schritte in der Uhr zum Abhaken | **Umgesetzt** |  |
| Plan aus dem Foto | Stelle im eigenen Foto markiert | k. A. | k. A. | ●●● Rahmen je Schritt | – | – | Heller Rahmen um die Stelle der Aufgabe | **Geplant** | Im Vorlagen-Blatt zur Übernahme vorgesehen, nicht gebaut |
| Plan aus dem Foto | „Warum diese Aufgabe zuerst?“ | k. A. | k. A. | ●●● | – | – | „Warum zuerst: …“ an der Aufgabe | **Umgesetzt** |  |
| Plan aus dem Foto | Raum in Zonen, eine „jetzt dran“ | – | – | – | ●● Bereiche | – | Zonen im Raum, umbenennbar | **Umgesetzt** | Eigenes |
| Plan aus dem Foto | Schritte vorlesen | – | ●●● natürliche Stimme | k. A. | – | – | Lautsprecher-Knopf in der Uhr | **Umgesetzt** |  |
| Plan aus dem Foto | Uhr für den Ausmist-Block | k. A. | k. A. | ●● | – | – | Uhr mit Schritten, Erinnerung am Ende | **Umgesetzt** |  |
| Plan aus dem Foto | Plan mit Korrekturen neu auswerten | k. A. | k. A. | k. A. | – | – | Eigene Änderungen zählen beim nächsten Plan | **Geplant** | Im Soll als offen vermerkt |
| Plan aus dem Foto | Eigene Aufgaben hinzufügen, Aufgaben streichen | k. A. | k. A. | k. A. | ●●● | ●● | Aufgaben streichen und selbst anlegen | **Umgesetzt** |  |
| Entscheiden je Ding | Entscheidungshilfe je Gegenstand | – | – | – | – | – | Hilfsfrage, Vorschlag, vier Stapel: behalten, verkaufen, spenden, weg | **Teilweise** | Gebaut; Prüfer fand kein Bild der Stapel |
| Entscheiden je Ding | „Bleibt immer“-Liste | – | – | – | – | – | Dinge, die die KI nie wieder vorschlägt | **Teilweise** | Wird still gesammelt und an die KI gegeben, aber man kann die Liste nicht sehen oder bearbeiten |
| Entscheiden je Ding | Verkaufen-Stapel an Wiederwert übergeben | – | – | – | – | – | Ein Tipper vom Stapel zum Verkaufs-Helfer | **Geplant** | Im Soll als offen vermerkt |
| Entscheiden je Ding | Euro-Wert der Dinge | – | – | – | – | – | Bewusst nicht: lenkt vom Ausmisten ab | **Bewusst nicht** |  |
| Dranbleiben | Serie ohne Strafe | k. A. | k. A. | ●●● Tage, Wochenpunkte | k. A. | ●● | Serie mit Pausentag | **Umgesetzt** | Mit Test belegt |
| Dranbleiben | Etwas wächst mit jedem Tag | k. A. | k. A. | ●●● kleine Welt | – | ●● Stempel-Album | „Wird jeden Tag leichter“: Balken je Tag, Minuten, Dinge weg | **Umgesetzt** |  |
| Dranbleiben | Abzeichen und Ausmist-Reise | k. A. | k. A. | ●● | k. A. | ●● | Ziele, Abzeichen, „Dinge weg“ | **Umgesetzt** |  |
| Dranbleiben | Erinnerung | k. A. | k. A. | ●●● erst nach dem Erfolg gefragt | k. A. | k. A. | Tägliche Erinnerung mit eigenem Warum, abschaltbar | **Teilweise** | Gebaut; wird nicht erst nach dem ersten Erfolg angeboten |
| Dranbleiben | Bedarfs-Balken je Raum | k. A. | k. A. | k. A. | ●●● grün bis rot | ●● | Je Raum: wann zuletzt ausgemistet | **Geplant** | Im Vorlagen-Blatt als „später“ vermerkt |
| Dranbleiben | Freiwillige Challenge („30 Tage“) | k. A. | k. A. | k. A. | – | k. A. | Freiwillige Runde, ohne Druck | **Geplant** | Im Soll als „später“ vermerkt |
| Dranbleiben | Kleines Fenster auf dem Startbildschirm (Widget) | k. A. | k. A. | k. A. | k. A. | k. A. | Kleines Fenster „Heutige Aufgabe“ auf dem Startbildschirm | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Dranbleiben | Wiederkehrender Putzplan | ●● | k. A. | k. A. | ●●● | ●●● | Bewusst nicht: anderes Produkt | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Räume mit früheren Einsätzen | k. A. | k. A. | ●●● „frühere Einsätze“ | ●● | k. A. | Reiter „Räume“ mit Aufgaben, Stapeln, Häkchen | **Umgesetzt** |  |
| Verlauf und Weitergeben | Echtes Vorher und Nachher | ●● größere Fotos | k. A. | ● gemalte Vorschau | – | – | Eigene Fotos nebeneinander, mit Schieberegler | **Teilweise** | Gebaut; Prüfer fand kein Bild davon |
| Verlauf und Weitergeben | Abschluss-Seite mit Zeit und Schritten | k. A. | k. A. | ●●● | k. A. | k. A. | „Geschafft“ mit Minuten, Dingen, Vorher und Nachher | **Teilweise** | Teile da, als eigene Seite nicht belegt |
| Verlauf und Weitergeben | Liste der Stapel teilen | k. A. | k. A. | ●● Teilen | k. A. | k. A. | Stapel-Liste für Spende oder Familie, frei | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |
| Verlauf und Weitergeben | Gemeinsames Zuhause, Aufgaben verteilen | ●● | k. A. | k. A. | ●●● Personen, Filter | ●● | Aufgaben an Familienmitglieder | **Geplant** | Im Soll als „später prüfen“; Abgleich zwischen Geräten widerspricht „nur lokal“ |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | – (Woche 2,99 €) | 6,99 € | ? | – | 5,99 € | 5,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Preis | Preis im Jahr | 29,99 € oder einmalig 59,99 € | 39,99–44,99 € | ? | einmalig 9,99 € | 24,99 € | 26,99 € | **Gebaut, Test offen** |  |
| Fairness | Kostenlos testen, Abbuchungstag sichtbar | k. A. | k. A. | k. A. | k. A. | ● doppelte Abbuchung | 7 Tage kostenlos, Datum der ersten Abbuchung | **Umgesetzt** |  |
| Fairness | Kein Wochenabo | – Wochenabo | – Wochenabo | k. A. | ●●● | ●●● | Zwei Stufen: Monat und Jahr | **Umgesetzt** |  |
| Fairness | Räume bleiben ohne Abo offen | k. A. | k. A. | k. A. | ●●● Einmalkauf | k. A. | „Deine Räume bleiben immer offen, auch ohne Abo“ | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Clean AI | Zimmer aufräumen | Mopkin | Tody | Tidy | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was ChatGPT oder ein Putzplan nicht bietet | Der Mensch entscheidet, nie „wirf das weg“ | k. A. | k. A. | k. A. | – | – | Die App fragt, schlägt vor, der Mensch tippt | **Umgesetzt** |  |
| Was ChatGPT oder ein Putzplan nicht bietet | Plan läuft über Tage weiter | ●● | k. A. | ●● | – | – | Start zeigt immer die nächste Aufgabe; ein Chat weiß am zweiten Tag nichts mehr | **Umgesetzt** |  |
| Was ChatGPT oder ein Putzplan nicht bietet | Das eigene „Warum“ am Ziel | – | – | – | – | – | „Dein Warum“ auf dem Start und in der Erinnerung | **Umgesetzt** |  |
| Was ChatGPT oder ein Putzplan nicht bietet | Nie ein erfundenes Nachher-Bild | k. A. | k. A. | ● gemalte Vorschau | – | – | Nur echte Fotos | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Gemalte Vorschau des aufgeräumten Raums (Mopkin) gegen Ehrlichkeit: Wir zeigen nur echte Fotos, das echte Nachher ist die Belohnung.
- Wiederkehrender Putzplan (Tody, Tidy) gegen schmale App: Wir bleiben beim Ausmisten in kleinen Blöcken; den Putzplan lassen wir weg.
- Gemeinsames Zuhause (Clean AI, Tody) gegen „Daten nur auf dem iPhone“: Erst prüfen, ob ein Abgleich ohne eigenen Server geht; bis dahin nicht.
- Einmalkauf (Tody) gegen Abo: Niels hat Abo ohne Einmalkauf entschieden; dafür bleiben die Räume auch ohne Abo offen.
