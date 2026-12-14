# Projektseite über Dateien (ab 14.12.2026 ca. 05:00 Wien, Pflicht für alle Chats beider Konten)

Warum: Schreibt ein Projekt-Chat selbst in die Datenablage der Seite (ArtifactData), fragt die Plattform den Inhaber in einem Fenster
„… erlauben?“. Das soll nie mehr passieren (Inhaber: keine Bestätigungen). Deshalb schreibt NUR die Steuerung („0 Projektsteuerung“) in die Seite.

So geht es:
1. Projekt-Chats schreiben ihre Daten als JSON-Dateien hierher (Zweig claude/project-thread-cznay1, fetch + rebase, Commit mit [skip ci]):
   - `projekte/<id>.json` – die Felder des Projekts, die sich geändert haben (gleiche Felder wie in koordination/PROJEKTSEITEN.md:
     stand, stand_datum, ampel, fortschritt, naechstes, niels_muss, leitbild, leitbild_info, meilensteine, aufgaben, ergebnisse, festlegungen, verlauf …).
     Listen immer vollständig. Die Datei darf jedes Mal ganz überschrieben werden.
   - `fragen/<frage-id>.json` – neue oder geänderte Fragen an den Inhaber (Felder wie in PROJEKTSEITEN.md; zum Schließen `"status":"erledigt"`).
2. Die Steuerung überträgt die Dateien mindestens stündlich auf die Seite.
3. Antworten des Inhabers legt die Steuerung als `antworten/<frage-id>.json` ab. Projekt-Chats lesen sie zu Beginn jeder Runde, setzen sie um und
   schreiben die Frage mit `"status":"erledigt"` zurück.
4. Lesen der Seite ist erlaubt, aber nicht nötig: Alles steht hier.
Nie ArtifactData-Schreibbefehle auf https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii aus Projekt-Chats.
