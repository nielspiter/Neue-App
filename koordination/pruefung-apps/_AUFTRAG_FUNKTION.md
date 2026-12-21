# Prüfauftrag je App (nur lesen, nichts ändern, nichts pushen, keine Läufe starten)
Repo /home/user/Neue-App. Nie auschecken; lesen mit `git show <zweig>:<pfad>` und `git grep <muster> <zweig> -- Apps/<App>`. Zweige: siehe unten (Vorsatz origin/claude/).
Der Inhaber will wissen, ob jede Funktion WIRKLICH tut, was sie verspricht. Beispiel für den gesuchten Fehler: Wiederwert hatte einen Knopf „bei der Börse einstellen“, dessen Ausfüllen nie an einem Formular geprüft war und den Titel ins Suchfeld schrieb.
Vorgehen je App:
1. Soll sammeln: SOLL.md, LEITBILD.md, BEGRUENDUNG.md, VORSTELLUNG.md, UEBERGABE.md der App (Marktführer-Funktionen, dazu die Ideen von Nr. 2 und 3).
2. Jede versprochene Funktion im Quelltext von der Taste bis zur Wirkung verfolgen (auch Fehlerfall, leerer Zustand, verweigerte Berechtigung, ohne Netz). Einstufen: geht · halb · Schein (nur Beispieldaten/Attrappe/feste Werte/Knopf ohne Wirkung) · fehlt. Texte, die mehr versprechen als der Code tut, sind ein Befund.
3. Belege: Datei:Zeile. Behauptungen aus den Papieren der App nie ungeprüft übernehmen. Unsicheres als „unsicher“ markieren.
4. Vorhandene Tests ansehen: prüfen sie die Wirkung oder nur Texte?
Design wird hier NICHT bewertet.
Ergebnis je App als Datei /tmp/claude-0/s/817574311366/scratchpad/audit/berichte/<App>.md (höchstens 70 Zeilen):
  Kopf (App, Zweig, Commit, Urteil in einem Satz) · Tabelle „Funktion | Soll-Quelle | Stufe | Beleg“ · „Aufgaben“ nach Wirkung sortiert, höchstens 8, jede mit: ID (<App>-P1 …), Problem, genaue Änderung (Datei), Abnahme (woran der Nachprüfer es im Simulator oder per Test erkennt), braucht-Inhaber ja/nein.
Bericht an mich knapp: je App 3 Zeilen (Urteil, schlimmster Befund mit Beleg, Zahl geht/halb/Schein/fehlt). Keine Einleitung, keine Höflichkeit.
