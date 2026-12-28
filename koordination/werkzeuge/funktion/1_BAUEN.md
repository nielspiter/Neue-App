# Bauauftrag Funktion (F1–F4)
S = eigener Arbeitsordner; S/cz = dieser Zweig, S/fmbau/<app> = Arbeitsbaum des App-Zweigs, S/quelle = ausgecheckte App-Quellen. Je App: Aufgaben in S/cz/koordination/funktion-messung/<App>.json, Arbeitsbaum S/fmbau/<app klein>/ (Zweig claude/funktion-<app>, App in Apps/<App>/). Regeln: S/cz/koordination/pruefung-apps/_AUFTRAG_UMSETZEN.md (Abschnitte „Ehrlich bleiben“, „Nicht erlaubt“, „Funde der Nachprüfer“) und S/cz/koordination/FUNKTION_MESSWERTE.md.
1. Jede Aufgabe erst selbst am Quelltext prüfen. Ist sie falsch, schon erledigt oder schadet sie (Sicherheit, Datenschutz-Zustimmung vor dem Versand, Gratis-Zähler, bewusste Entscheidung im Soll oder in S/cz/entscheidungen/): nicht bauen, begründen.
2. Alles mit braucht_inhaber=false umsetzen; true überspringen. Kein Umbau des Aussehens: vorhandene Bausteine, Farben und Abstände verwenden.
3. `autoAnalyzeAfterFirstShot`: in Packages/PhotoCore/.../Capture nachlesen, was dann mit unscharfem Foto, „Weitere Fotos“ und Mediathek geschieht. Nur einschalten, wenn ein misslungenes Foto nichts kostet und mehrere Fotos leicht möglich bleiben.
4. Je Aufgabe ein Test, der die Wirkung prüft; bestehende Tests anpassen, nie abschwächen. Texte in allen Sprachen der App, `python3 scripts/check_strings.py`. Alte gespeicherte Daten müssen weiter laden. Bildschirmfoto-Abläufe (Demo-Zustände) anpassen, wenn Schritte entfallen.
5. Packages/ nicht ändern, außer die Aufgabe geht nur dort: dann nicht bauen, melden.
6. Swift kann hier nicht übersetzt werden: jede Änderung zweimal gegenlesen (Klammern, Typen, Aufrufstellen per Grep). Kein sed/awk. Nichts unter proxy/ ändern.
7. Commit je App auf ihrem Zweig, Nachricht deutsch, endet mit „[skip ci]“ in der ersten Zeile und den zwei Schlusszeilen:
Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: (Link der eigenen Sitzung)
Dann `git push -u origin claude/funktion-<app>`. Keine Läufe starten, keine weiteren Agenten, keine anderen Zweige.
Abgabe: je App eine Zeile: Commit, gebaute IDs, ausgelassene IDs mit Grund, Antippen vorher/nachher.

## Arbeiten mit wenig Platz auf dem Mac
Das Testskript stoppt unter 12 GB frei (28.12., 14:03 Wien erreicht). Kein fremdes Löschen; ist nichts frei, über GitHub testen (Commit ohne „[skip ci]“).

## Eigene Vorteile mitbauen (ab 28.12.2026)
Neben den FM-Aufgaben die Vorteile der App aus `koordination/leitstand/vorteile.json` (lesbar: `design-elemente/VORTEILE.md`) bauen: `stand` „ausbauen“ und „neu“, zuerst „klein“. Vorher am heutigen Programm prüfen, was schon da ist. `ja_noetig` nicht bauen. Nichts aus „weglassen“ bauen. Danach `stand` auf „vorhanden“ setzen und `werkzeuge/wettbewerb/bau.py` ausführen.
