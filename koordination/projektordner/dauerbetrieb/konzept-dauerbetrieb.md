# Dauerbetrieb ohne Leerlauf (Stand 5.12.2026, 14:00 UTC)

Auftrag Niels 5.12. 13:56 UTC: keine Leerstände mehr, höchstens etwa 1 Minute Lücke, technisch abgesichert, mit Selbstkontrolle, Token sparen, Abo 2 stärker nutzen.

## Ursache der Stillstände
Ein Strang arbeitet nur, wenn ihn etwas weckt. Nach einem fertigen Schritt oder bei „wartet auf Niels/Bau“ endete er, und nichts weckte ihn (4./5.12.: 22:34–02:55 und 09:06–11:28 UTC).

## Lösung in drei Schichten
| Schicht | Was | Takt | Kosten |
|---|---|---|---|
| 1 Eigener Wecker | Jeder Arbeits-Strang setzt am Ende jeder Runde einen Wecker in 1 Minute („Weiter-Takt“). Immer genau einer offen. Fällt er in eine laufende Runde, wartet er bis zu deren Ende. | Lücke ca. 1 Min | keine Extra-Runden: der Wecker startet genau die Arbeit, die ohnehin ansteht |
| 2 Sicherheitsnetz | Stündliche geplante Aufgabe direkt am GainPlate-Strang (kürzer erlaubt das System nicht). Fehlt der Weiter-Takt, setzt der Strang ihn neu. | 60 Min | eine kurze Runde je Stunde |
| 3 Kontrolle durch den Koordinator | Prüft, ob der Strang in den letzten Minuten aktiv war; nur bei Stillstand Anstoß. | erst 5, nach erfolgreichem Test 15 Min, bei null Eingriffen weiter strecken | kurze Prüfung, wenig Text |

Nie stehen: Wartezeit auf Bau (CI/Mac) wird mit der nächsten Aufgabe gefüllt. Jede App mit Dauerbetrieb hat in `Apps/<Name>/AUFGABEN.md` einen „Dauer-Vorrat“ mit mindestens 5 Aufgaben ohne Ja. „Wartet auf Niels“ hält nur diesen einen Schritt an. Ist der Vorrat leer, meldet der Strang das dem Koordinator, statt still zu enden.

## Messung
- `/mnt/project-files/dauerbetrieb/wecker-gainplate.csv`: eine Zeile je Runde mit Anlass (wecker, netz, netz-eingriff, anstoss, ereignis, niels).
- `/mnt/project-files/dauerbetrieb/kontrolle.csv`: eine Zeile je Kontrolle (ok oder eingriff).
- Auswertung: Eingriffe von Netz und Kontrolle = Stellen, an denen der eigene Wecker versagt hat. Bericht an Niels 6.12. 14 Uhr Wien; Zeile „Gearbeitet/Stillstand“ im 19-Uhr-Bericht.

## Zwei Abos
- Abo 1 (Niels' Hauptkonto, 50–60 % verbraucht): nur kritischer Pfad von GainPlate, Kern, Zusammenführen, Koordinator. Kontrollen klein halten.
- Abo 2: trägt Mengen- und Nebenarbeit. Neu: geplante Aufgabe stündlich rund um die Uhr statt 4× am Tag, und innerhalb einer Runde eigene Weiter-Wecker im 2-Minuten-Takt, solange Aufträge offen sind. Zugang 1 hält immer mindestens 3 offene Aufträge bereit. Je Runde eine Zeile in `docs/abstimmung/zugang2-takt.md`.
- Stand 5.12.: Abo 2 hat heute in drei Runden nichts geliefert (Ursache wird geprüft, vermutlich Hochlade-Sperre auf neue Zweige). Bis das gelöst ist, trägt Abo 1 allein.

## Modelle und Kontingent
- Opus 5.5 für Bauen und Steuern, Sonnet 5.5 für Suchen, Abgleichen, Abschreiben, Fable nur für Entscheidungen mit langer Wirkung.
- Dauerbetrieb verbraucht mehr Kontingent. Bremse: Kommt Abo 1 vor Wochenmitte über 50 %, läuft dort nur noch GainPlate; über 80 % wandern alle Pakete, die nicht Kern oder Zusammenführen sind, an Abo 2.

## Ehrliche Rest-Lücken
1. Der Wecker greift nur, wenn der Strang ihn wirklich setzt. Vergisst er es, fängt ihn die Kontrolle (15 Min) oder das Netz (60 Min) auf.
2. Eine einzelne sehr lange Runde ist keine Lücke, aber auch kein neuer Start; das ist gewollt.
3. Kürzer als stündlich lassen sich feste Zeitpläne nicht einstellen; deshalb die Kette aus 1-Minuten-Weckern.
4. Das Kontingent selbst können wir nicht ablesen, nur Niels unter „Nutzung“. Bei Erreichen der Grenze steht Abo 1 bis zur Freigabe; dann muss Abo 2 laufen.
5. Bauen auf dem Mac geht nur, wenn er an ist; sonst GitHub (langsamer, kostenlos).

## Nachtrag 5.12. 16:26 UTC: ohne Niels (Inhaber, ausdrücklich)
- Niels ist nicht Teil des Betriebs: keine Meldungen an ihn, kein Warten auf ihn, er muss nichts kontrollieren. Er kann sich einmischen, muss aber nicht.
- Vorrat knapp: Strang füllt selbst auf und arbeitet weiter (eigene Aufgaben ohne Ja, dann pausierte Apps vorziehen: zuerst Wiederwert, dann Zutatenklar). Nur eine Zeile an den Koordinator für den Tagesbericht.
- Konto 2: läuft, wo es ohne Niels geht, über eine eigene Weiter-Kette in seiner Hauptsitzung. Ein fester Stundenplan dort braucht ein Wort des Inhabers im Konto-2-Chat; das ist eine Rest-Lücke, kein Auftrag an ihn.
- Messung 13:59–16:23 UTC: 87 Runden, im Schnitt 1,7 Min Abstand, längste Lücke 3,7 Min, 63 Starts durch den eigenen Wecker, 0 Eingriffe der Kontrolle.
