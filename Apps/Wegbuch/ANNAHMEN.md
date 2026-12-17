# Kilovia (Wegbuch): Annahmen zu den Anforderungen des Finanzamts

Stand 14.12.2026, gespeichert 17.12.2026 (am 14.12. wegen eines Befehlsfehlers nicht angelegt, Inhalt unverändert).
Grundlage: Entscheidung des Inhabers 14.12.2026 04:00 Wien („Kannst du nicht bei Fahrtenbuch auch mit Annahmen arbeiten?“ → Bau mit dokumentierten
Annahmen; Steuerberater-Prüfung vor der Veröffentlichung, `koordination/entscheidungen/fahrtenbuch.md`).
Jede Annahme hat eine öffentliche Quelle. Keine davon ist eine Rechtsauskunft; im Store und in der App wird **nichts** davon als
„anerkannt“ oder „GoBD-konform“ versprochen (Sperrpunkt X1). Die Liste geht vor der Veröffentlichung an einen Steuerberater.

| Nr. | Annahme | Wie die App sie umsetzt | Quelle |
| --- | --- | --- | --- |
| A1 | Je Dienstfahrt Pflicht: Datum, Kilometerstand zu Beginn und Ende, Reiseziel (bei Umwegen die Route), Reisezweck, aufgesuchter Geschäftspartner | Pflichtfelder; ohne sie bleibt eine Fahrt „unvollständig“ (sichtbar in Buch und PDF) | BMF-Schreiben 04.04.2018 (Privatnutzung von Kfz), R 8.1 Abs. 9 Nr. 2 LStR; wiedergegeben in lexware.de/wissen (Fahrtenbuch führen) |
| A2 | Privatfahrten: Datum und Kilometerstände genügen; Wege Wohnung–Arbeit: kurzer Vermerk | Zweck „Privat“ und „Arbeitsweg“ ohne weitere Pflichtfelder | ebd. |
| A3 | Zeitnah: Einordnung innerhalb von etwa 7 Tagen | Fristen-Zähler, Erinnerung vor Fristende, Kennzeichen „nach Frist eingeordnet“ | Driversnote-Hilfe (7 Tage für DE), Vimcar-Hilfe „Legal requirements“ (7 Tage); BFH VI R 64/04 („zeitnah“) |
| A4 | Elektronisches Fahrtenbuch: nachträgliche Änderungen technisch ausgeschlossen oder in der Datei selbst dokumentiert und offengelegt | Einträge nur anhängen (Kern `SealedChain`), Änderungen als sichtbare Korrekturzeile mit Grund und Zeitpunkt, Prüfsumme; Protokoll in App **und** PDF | BFH-Beschluss VI B 37/23 (12.01.2024), BFH VI R 87/04 |
| A5 | Excel/frei änderbare Dateien gelten nicht | CSV nur als Zusatz-Export, maßgeblich ist das PDF mit Prüfsumme | BFH VI R 64/04 |
| A6 | Lückenlos und fortlaufend, Kilometerstände schließen aneinander an | Lücken werden als eigene Zeile gezeigt, nie geglättet | BMF 04.04.2018 |
| A7 | Kennzeichen und Stand zum Jahresbeginn/-ende | Fahrzeug mit Kennzeichen; Stand im Buch | Konkurrenz-Erfassung 4.12.2026, Abschnitt 4 |
| A8 | Aufbewahrung 10 Jahre | Hinweis bei Sicherung; Export immer erlaubt, auch ohne Abo | § 147 AO |
| A9 | Kein amtliches Siegel für Apps; das Finanzamt prüft das Buch | Keine Siegel-Aussage im Store, Hinweis „Finanzamt entscheidet“ im Bericht | Vergleichsseiten (hackceleration.com, 14.12.2026) |
| A10 | Rein lokale Speicherung ohne fremden Zeitstempel ist zulässig, wenn A4 erfüllt ist | **Unsicherste Annahme.** Möglicher Zusatz: Monatsbericht an die eigene E-Mail (fremder Zeitstempel), ohne Versprechen | offen → Steuerberater |
| A11 | Österreich: Kilometergeld 0,50 €/km (ab 1.1.2025), elektronisch erlaubt bei Unveränderbarkeit | später, nicht im ersten Stand | Forvis Mazars AT, Newsletter März 2026 |
| A12 | Kilometerstände aus dem Standort (automatische Erkennung) sind nur Vorschläge; maßgeblich ist der bestätigte Tachostand | automatische Fahrten kommen offen in den Eingang, Tacho muss bestätigt werden | offen → Steuerberater (Ergänzung 17.12.: gebaut ist ein Vorschlag aus dem Standort, Eintrag 14.12. „keine Tachostände aus GPS“ widerspricht) |
