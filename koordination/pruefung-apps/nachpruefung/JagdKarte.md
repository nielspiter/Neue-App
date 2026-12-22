# JagdKarte · Durchsicht des Stands 2f57862a8 (21.12.2026, fremder Unter-Agent, für den Jagd-Karte-Chat)
Keine vollständige Nachprüfung: Quelltext und CI-Lauf 50927045073 (grün, 15 Tests), Bilder noch nicht gesehen (Foto-Lauf 50927059105).
**Bearbeiter bleibt der Jagd-Karte-Chat.** Der Chat „Alle Apps zu TestFlight (Konto 2)“ pusht nicht auf jagdkarte-leitbild.

Offene Lücken, in dieser Reihenfolge:
1. **Datenschutz:** Ohne Revier geht der gerundete eigene Standort an Apple Wetter. Der App-Text sagt „nur der Ort deines Reviers“; docs/jagdkarte/privacy.html nennt Apple Wetter nicht.
2. **P2 halb:** Außerhalb der Karte zählt weiter zuerst der eigene Standort (Abschuss vom Sofa landet zu Hause); Bearbeiten mit Sitz „keiner“ springt dorthin; die Ortswahl nimmt auch die Mitte einer Landkarte an.
3. **P1 halb:** SitView.swift setzt `date` nur einmal; bei offener App veralten Restzeit und „Heute“.
4. **P4 halb:** Wind heute von Hand gesetzt → keine Vorhersage für morgen.
5. **D1/D3/D4 halb:** heller Kartengrund #EEF3F1 fehlt; Namen überdecken sich nah herangezoomt; Hauptknopf heißt „Abschuss hier“ statt „Hier ansitzen“.
P3, P6, P7, D2, D5, D6 im Quelltext umgesetzt; P5 braucht den Inhaber.

Zum Übernehmen: Zweig `claude/z2-jagdkarte-zweitfassung` (Commit 34afb0d25) schließt diese Lücken laut Bauer, wurde aber **nie kompiliert**.
testflight.yml auf hebc7k fehlt weiter der Schritt „Berechtigungen ins Archiv eintragen“ (Apple Wetter).
