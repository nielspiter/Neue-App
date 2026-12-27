# Kilovia (Wegbuch): Annahmen zu den Anforderungen des Finanzamts

Stand 14.12.2026, gespeichert 17.12.2026 (am 14.12. wegen eines Befehlsfehlers nicht angelegt, Inhalt unverändert).
Grundlage: Entscheidung des Inhabers 14.12.2026 04:00 Wien („Kannst du nicht bei Fahrtenbuch auch mit Annahmen arbeiten?“ → Bau mit dokumentierten
Annahmen; Steuerberater-Prüfung vor der Veröffentlichung, `koordination/entscheidungen/fahrtenbuch.md`).
**Nachgeprüft am 24.12.2026** an BMF-Schreiben, Lohnsteuer-Richtlinie, Gesetz und Urteil (A1, A3, A4, A6, A8, A11 berichtigt).
Jede Annahme hat eine öffentliche Quelle. Keine davon ist eine Rechtsauskunft; im Store und in der App wird **nichts** davon als
„anerkannt“ oder „GoBD-konform“ versprochen (Sperrpunkt X1). Die Liste geht vor der Veröffentlichung an einen Steuerberater.

| Nr. | Annahme | Wie die App sie umsetzt | Quelle |
| --- | --- | --- | --- |
| A1 | Je Dienstfahrt Pflicht: Datum, Kilometerstand zu Beginn und Ende, Reiseziel (bei Umwegen die Route), Reisezweck, aufgesuchter Geschäftspartner | Pflichtfelder; ohne sie bleibt eine Fahrt „unvollständig“ (sichtbar in Buch und PDF) | R 8.1 Abs. 9 Nr. 2 LStR; BMF-Schreiben 03.03.2022, IV C 5 – S 2334/21/10004 :001 (ersetzt das Schreiben vom 04.04.2018) |
| A2 | Privatfahrten: Datum und Kilometerstände genügen; Wege Wohnung–Arbeit: kurzer Vermerk | Zweck „Privat“ und „Arbeitsweg“ ohne weitere Pflichtfelder | ebd. |
| A3 | Zeitnah. 7 Kalendertage für den Anlass gelten nur für Bücher, die Fahrten automatisch aufzeichnen; für Einträge von Hand gibt es keine feste Zahl. Nicht zugeordnete Fahrten gelten als privat | Automatisch erkannte Fahrten enden nach 3 Minuten Stillstand; solange das iPhone „im Auto“ meldet (Stau, Tunnel), erst nach 15 Minuten. 7 Tage als eigene Frist für alle Fahrten (in der App so erklärt), Zähler bis Mitternacht des letzten Tages, Erinnerung vorher, Kennzeichen „nach Frist eingeordnet“ | BMF 03.03.2022, Rn. 28 und 29; BFH VI R 64/04 („zeitnah“) |
| A4 | Elektronisches Fahrtenbuch: nachträgliche Änderungen technisch ausgeschlossen oder in der Datei selbst dokumentiert und offengelegt | Einträge nur anhängen (Kern `SealedChain`), Änderungen als sichtbare Korrekturzeile mit Grund und Zeitpunkt, Prüfsumme; Protokoll in App **und** PDF | BMF 03.03.2022, Rn. 28; BFH-Beschluss VI B 37/23 (12.01.2024), BFH VI R 87/04 |
| A5 | Excel/frei änderbare Dateien gelten nicht | CSV nur als Zusatz-Export, maßgeblich ist das PDF mit Prüfsumme | BFH VI R 64/04 |
| A6 | Lückenlos und fortlaufend, Kilometerstände schließen aneinander an | Lücken werden als eigene Zeile gezeigt, nie geglättet, auch vor der ersten und nach der letzten Fahrt bis zum abgelesenen Stand; Widersprüche der Stände und überschneidende Fahrten stehen in Buch, Bericht und Tabelle | R 8.1 Abs. 9 Nr. 2 LStR; BFH VI R 64/04 (fortlaufend, geschlossene Form) |
| A7 | Kennzeichen und Stand zum Jahresbeginn/-ende | Fahrzeug mit Kennzeichen; Stand im Buch | Konkurrenz-Erfassung 4.12.2026, Abschnitt 4 |
| A8 | Aufbewahrung je nach Art der Unterlage 10, 8 oder 6 Jahre; welche Frist für das Fahrtenbuch gilt → Steuerberater | Hinweis bei Sicherung; Export immer erlaubt, auch ohne Abo | § 147 AO |
| A9 | Kein amtliches Siegel für Apps; das Finanzamt prüft das Buch | Keine Siegel-Aussage im Store, Hinweis „Finanzamt entscheidet“ im Bericht | Vergleichsseiten (hackceleration.com, 14.12.2026) |
| A10 | Rein lokale Speicherung ohne fremden Zeitstempel ist zulässig, wenn A4 erfüllt ist | **Unsicherste Annahme.** Möglicher Zusatz: Monatsbericht an die eigene E-Mail (fremder Zeitstempel), ohne Versprechen | offen → Steuerberater |
| A11 | Österreich: Kilometergeld 0,50 €/km (ab 1.1.2025), elektronisch erlaubt bei Unveränderbarkeit | nicht enthalten; die App sagt für Österreich und die Schweiz, dass sie keine geprüfte Liste hat (Schweiz: keine Quelle geprüft) | oesterreich.gv.at (0,50 €/km seit 1.1.2025, höchstens 30.000 km im Jahr). Die App zeigt keine Kilometersätze |
| A12 | Kilometerstände aus dem Standort (automatische Erkennung) sind nur Vorschläge; maßgeblich ist der bestätigte Tachostand | automatische Fahrten kommen offen in den Eingang, Tacho muss bestätigt werden. Übernommene Vorschläge und aus der Route gerechnete Stände tragen seit 27.12.2026 in Buch, PDF und Tabelle den Vermerk „gerechnet, nicht abgelesen“ | offen → Steuerberater (Ergänzung 17.12.: gebaut ist ein Vorschlag aus dem Standort, Eintrag 14.12. „keine Tachostände aus GPS“ widerspricht) |
