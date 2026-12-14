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
- 2026-12-14 00:05 UTC · Fangbuch (Bau, Zugang 1) · INFO · Leitbild Fishbrain fertig (Apps/Fangbuch/LEITBILD.md), Auswahlseite von der Steuerung veröffentlicht. Baue jetzt mit Platz 1 je Bildschirm als vorläufiger Wahl: Menü Heute · Gewässer · [+ Fang] · Beißzeit · Ich (Kern-Leiste mit Mittelknopf), ohne Prüflauf bis zur fertigen Testversion. · Zweig claude/fangbuch-leitbild (4ba1008f)
