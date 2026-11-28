# Qualitäts-Checkliste für die Durchsicht der Bildschirmfotos

Wird jede Nacht (und nach jedem Lauf der Qualitätsprüfung) gegen die Fotos in `docs/qualitaet/<App>/`
geprüft. Jeder Verstoß wird ein Eintrag in der Aufgabe „Qualitätsbefunde: <App>“.

## Darstellung
1. Kein Text abgeschnitten, überlappend oder mit „…“ an wichtiger Stelle.
2. Abstände und Ränder gleichmäßig; nichts klebt am Rand oder an der Menüleiste.
3. Dunkler Modus und große Schrift: alles lesbar, kein weißer Kasten auf dunklem Grund.
4. Keine leeren Bereiche ohne Erklärung (leere Liste braucht einen freundlichen Hinweis mit nächstem Schritt).
5. Bilder und Symbole scharf, nicht verzerrt; App-Symbol passt zur App.

## Texte
6. Kein Textschlüssel, Platzhalter oder Testtext sichtbar.
7. Englische Fassung vollständig englisch, deutsche vollständig deutsch.
8. Ton einfach, freundlich, ohne Fachbegriffe; keine Versprechen, die die App nicht hält.
9. Gesundheits-, Körper- und Geld-Apps zeigen den Hinweis, dass die KI irren kann.

## Ablauf
10. Auf jedem Bildschirm ist klar, was der nächste Schritt ist (ein deutlicher Hauptknopf).
11. Fragebogen höchstens so lang wie nötig; jede Frage erkennbar mit Nutzen für das Ergebnis.
12. Ergebnis der Auswertung verständlich in 5 Sekunden: Kernaussage oben, Details darunter.

## Bezahlseite (Apple-Regel 3.1.2, ehrliche Bezahlseite)
13. Preis, Zeitraum und Testzeit klar; Schließen-Knopf sichtbar.
14. „Wiederherstellen“, Nutzungsbedingungen und Datenschutz erreichbar.
15. Keine Fake-Rabatte, kein künstlicher Zeitdruck.

## Eigenständigkeit (Apple-Regel 4.3)
16. Die App sieht nicht aus wie eine Schwester-App mit anderer Farbe: Aufbau, Menüleiste und Startbildschirm
    unterscheiden sich sichtbar (Abgleich mit `docs/VARIANTEN.md`).

## Aus der Messlatte (docs/MESSLATTE.md, Fassung 1.1)
Prüfbare Punkte; ⛔ = Sperrpunkt, verhindert das Einreichen.

17. ⛔ A1: Erstes echtes Ergebnis vor der Bezahlseite (Foto bis Ergebnis ohne Kauf möglich).
18. A2: Preis spätestens am Ende des Fragebogens sichtbar.
19. ⛔ A3: Bezahlseite zeigt Preis, Zeitraum, Testphase und Abbuchungstag; Schließen sofort sichtbar; Wiederherstellen
    vorhanden (Roboter prüft Wiederherstellen, Bedingungen, Datenschutz und Preis automatisch).
20. ⛔ A4: Kein vorausgewähltes Wochenabo; nach „Schließen“ kein zweites Angebot.
21. A6: Kündigen und Abo verwalten im Profil erklärt und verlinkt.
22. A7/A8/A14: Ergebnis zeigt Spanne mit Sicherheitsstufe, je Kernaussage eine Begründung und einen klaren nächsten Schritt.
23. ⛔ A12: Keine Wörter wie „garantiert“ oder „sicher“ bei Schätzungen; „nichts gefunden“ ist nie „sicher“
    (Gegenproben in `qa/testfotos/faelle.json`).
24. A17: Datenschutz-Satz vor dem ersten Foto („bleibt auf deinem iPhone“).
25. ⛔ A21: Zustimmungs-Bildschirm mit Namen des KI-Dienstes vor der ersten Auswertung.
26. ⛔ A19: Stufe 1 ohne Befund „hoch“ (Abstürze, Abschneiden, dunkler Modus, große Schrift, DE und EN vollständig).
