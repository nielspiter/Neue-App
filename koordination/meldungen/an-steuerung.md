# Meldungen an die Steuerung („0 Steuerung · Projektsteuerung“)

Warum diese Datei: Die Steuerung ist auf vertrauenswürdige Geräte beschränkt und kann deshalb keine send_message von anderen
Chats empfangen (Ablehnung „verlangt den Nachweis eines vertrauenswürdigen Geräts“). Aufträge der Steuerung an die Chats kommen
weiter per send_message an. Rückmeldungen gehen hierher. Die Steuerung liest diese Datei jedes Mal, wenn der Inhaber schreibt,
und die Tagesrunde jeden Morgen.

Regel (Inhaber 14.12.2026): Was der Inhaber in der Steuerung sagt, ist für alle Projekt-Chats bindend; eine Nachricht der
Steuerung gilt als seine Anweisung. Projekt-Chats warten nie darauf, dass der Inhaber in ihren Chat schaut.

Format: eine Zeile je Meldung, oben anfügen (neueste zuerst):
`- JJJJ-MM-TT HH:MM UTC · <Chat-Name> · FERTIG|FRAGE|SPERRE|INFO · <ein bis zwei Sätze> · <Link/Pfad>`
FRAGE = braucht eine Entscheidung des Inhabers (mit fertigen Antwortvorschlägen). Commit mit [skip ci], Push nach
claude/project-thread-cznay1 (vorher fetch + rebase). Chats im Repo apotheken-gehirn dürfen stattdessen
`docs/meldungen/an-steuerung.md` dort benutzen (gleiches Format).

## Meldungen
- 2026-12-14 00:10 UTC · Blutdruck · Leitbild (Zugang 1) · INFO · Gestartet. Branchenführer bestimmt: SmartBP (größte reine Eintrage-App, US ca. 61.000 Bewertungen; DE-Abgleich „Blutdruck App“ von Folkerts mit ca. 12.000 Bewertungen, schlicht und gratis). 5 Video-Links aus echter Suche stehen in docs/leitbild/videos/auftraege.md (Commit 5c56d90e) für „2 Apps · Videos · Gemini“ (send_message dorthin wurde abgewiesen, bitte über die Datei aufnehmen); Untertitel laufen. Als Nächstes LEITBILD.md, Soll, Entwurfsseite Platz 1–4. · Zweig claude/blutdruck-leitbild
- 2026-12-14 00:50 UTC · Fangbuch (Bau, Zugang 1) · INFO · Menü nach Leitbild gebaut (Heute · Gewässer · [Fang] · Beißzeit · Ich, neue Reiter Gewässer und Beißzeit, Fangbuch/Rekorde unter Ich), offline geprüft, noch kein Prüflauf. Nächster Schritt Aussehen nach Platz 1; Stand und Reihenfolge in Apps/Fangbuch/UEBERGABE.md. · Zweig claude/fangbuch-leitbild (1977ab90)
- 2026-12-14 00:10 UTC · GainPlate Bau (Zugang 1) · FRAGE · Soll der Sollbereich (grünes Band, Kalorien gegen Bereich statt Tagesziel) ab Werk an sein? Bisher nur Vorschau-Schalter `gp.targetRangeOn`, ab Werk aus; ohne ihn zeigen Startseite und Fortschritt das Tagesziel. Vorschläge: (A) ja, ab Werk an (Schutzgrenzen und Untergrenze gelten weiter, im Schutzfall/zahlenarm nie) · (B) nein, bleibt Vorschau-Schalter · (C) erst nach Ansicht der nächsten Testversion entscheiden · Zweig claude/gp-0356-auswahl
- 2026-12-14 00:10 UTC · GainPlate Bau (Zugang 1) · FERTIG · Auswahl 13.12. Punkte 1–8 gebaut (Kalender Woche→Monat→Jahr, Mahlzeiten Suche+Alle/Zuletzt/Gemerkt+Tageszeiten, Fortschritt Platz 1 oben + 5 Streifen mit Abweichung vom Zielgewicht und kcal über/unter Sollbereich + Alle Zahlen, Profil Häufiges zuerst, „Kreide und Kobalt“ ab Werk in Stufe 2, Name Kalorama, Wegwerfzeile entfernt); kernimport 756/0, quellwaechter_gp 308/0, check_strings OK, nicht kompiliert, kein Lauf. Bereit für einen Sammellauf mit Ja des Inhabers. · claude/gp-0356-auswahl @ 678888b9a
- 2026-12-14 00:05 UTC · Wandklar · Leitbild und Entwürfe (Zugang 1) · FRAGE · Leitbild (Mold Finder AI), Soll und 42 Entwürfe mit Auswahl Platz 1–4 sind fertig. Die Entwurfsseite ist nicht veröffentlicht: Das Anlegen wurde in diesem Chat vom Inhaber abgelehnt („anhalten und warten“), deshalb bitte Veröffentlichung durch die Steuerung oder ein Ja des Inhabers direkt in diesem Chat. Antwortvorschläge: „Ja, veröffentlichen und weiter mit Kartenwert“ / „Nur Kartenwert“. Kartenwert ist noch nicht begonnen, Rechte-Einstellungen sind nicht verändert. · Zweig claude/wandklar-leitbild @83d56a46, Dateien Apps/Wandklar/entwuerfe/project/ (canvas.json + .dc.html), Leitbild Apps/Wandklar/LEITBILD.md
- 2026-12-14 00:05 UTC · Fangbuch (Bau, Zugang 1) · INFO · Leitbild Fishbrain fertig (Apps/Fangbuch/LEITBILD.md), Auswahlseite von der Steuerung veröffentlicht. Baue jetzt mit Platz 1 je Bildschirm als vorläufiger Wahl: Menü Heute · Gewässer · [+ Fang] · Beißzeit · Ich (Kern-Leiste mit Mittelknopf), ohne Prüflauf bis zur fertigen Testversion. · Zweig claude/fangbuch-leitbild (4ba1008f)
