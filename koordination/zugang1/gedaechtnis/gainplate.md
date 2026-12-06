# GainPlate: Entscheidungen und Stand (Notizen bis 6.12.; aktueller Stand im Strang „Apps · GainPlate · …“ und auf rszyxa)

## Ausrichtung (Niels 3.12.)
- Kalorienzähler für ALLE Ziele (aufbauen, halten, abnehmen), kein reiner Aufbau-Stufenplan. Kernfunktionen wie die Großen, etwas mehr, besseres Design, günstiger. Ziel „Platz 4–5“ im großen Markt.
- Durchlauf 5 (3.12. 17:32): alle drei Ziele ab Januar; Abnehmen erst NACH Rechtsprüfung (Niels fragt selbst an), im Code fertig, aber aus (LoseRules.released = false). 4. Ziel „Körperumbau“ grundsätzlich ja, noch nicht bauen. Länder: DE zuerst, USA rasch danach.
- Kein Trainingsteil, keine Trainingsvideos, keine zweite App. Neuer Name ohne „Gain“ (GainPlate ist im Store vergeben; Name vorerst GainPlate).
- Datenschutz-Werbesatz: „Kein Konto. Dein Tagebuch bleibt auf deinem iPhone. Nur das Foto, das du schätzen lässt, geht kurz an den KI-Dienst.“
- Analyse: https://claude.ai/artifact/QDuNxqvUiHhntRyX5Jr8xt

## Neuaufbau (Niels 4.12. 19:24 UTC)
- GainPlate war „komplettes Durcheinander“. Cal AI ist das EINZIGE Leitbild (ersetzt MacroFactor-Maßstab), gilt als Regel für alle Apps. Neuaufbau-Plan: https://claude.ai/artifact/C8PTozusPngDPEdjQNzAM7
- Voller Umfang (MacroFactor-Umfang) bleibt Ziel; Restliste in Paketen.

## Bezahlmodell
- Regel GainPlate: Foto-/Text-Schätzungen nur im 14-Tage-Test und mit Premium; Tagesgrenze für Abonnenten 5/8 (laut Index), faire Obergrenze ca. 15 am Tag war früherer Stand. Eine Zahl mit „ca.“.
- Allgemein: 7 Tage gratis, dann Abo, kein Wochenabo, Preis und erste Abbuchung klar sichtbar, bis 10 % unter dem Marktführer.

## KI-Modell und Genauigkeit
- GainPlate bleibt bei Terra (Niels 30.11.). Vergleich: Astra nicht genauer, ca. 6-mal so teuer.
- Messung G-15 (1.12.): Foto allein trägt etwa ±30 %. Kein Genauigkeitsversprechen; Foto als schneller Entwurf mit ehrlicher Spanne, Genauigkeit über Berichtigen/Strichcode/Suche.
- Jeder bezahlte Messlauf braucht ein neues Ja von Niels.

## Prüfungen
- Gegenprüfung (unabhängiger Prüfer-Strang) vergibt die zählenden Punktzahlen; Selbstnoten geben nichts frei. Messlatte docs/MESSLATTE.md.

## Neuaufbau-Stufen (Niels 4.12.–6.12.)
- Stufe 1 „nahe Fassung“: Aufbau und Abläufe wie Cal AI (Niels 5.12.: wirklich eins zu eins), aber keine Cal-AI-Bilder, Logos, Symbole, Texte; nur interne TestFlight-Tester; keine offenen Bildschirmfotos davon im öffentlichen Repo. Eigene Elemente abschalten statt löschen; Fassungen in Apps/GainPlate/FASSUNGEN.md.
- STUFE 2 FREIGEGEBEN (Niels 6.12. 04:21 UTC): eigenes Aussehen fertig machen. Bedingung: mindestens gleiche Funktionen, eigenes Aussehen besser, nie schlechter.
- Umsetzung: Schalter `surfaceStage2` (Startargument `-surfaceStage2 YES`, ab Werk aus), Stufe 1 = Fassung 3. Pakete D191–D202 in Apps/GainPlate/AUFGABEN.md (Abschnitt „Stufe 2“). Stufe 2 wird in TestFlight erst eingeschaltet, wenn ein unabhängiges Urteil je Bildschirm (D193) kein „schlechter“ meldet und der Funktions-Gleichstand (D194) passt (D202, Zugang 1).
- Kein Google Analytics/Tracking (Zusage „Keine Daten erfasst“).
- Rückmeldung von Niels als Durchklick-Video mit Ton; Abschrift über Workflow „Video mit Ton“.
- Kaskaden-Prinzip (Niels 30.11.): Funktionen nicht wegen Aufwand streichen, sondern kaskadenartig ordnen wie iOS (Wichtigstes oben, Tiefe darunter). Weglassen nur bei Schaden, Zahlen ohne Grundlage oder Konto-Pflicht.

## Name
- „Gainplate“ ist im Store von einer fremden App belegt. Niels mag GainPlate nicht; Name muss nirgends existieren (Store, Marke, Website) und gut aussprechbar sein.
- Letzte Auswahl (5.12., Store/Adressen/Web frei, keine gleiche Marke): Kalblick (Empfehlung), Nomtalo, Kalnom, Kalkompass, Nomplot. Entscheidung im Fragebogen.
- Prüfwege: TMview-API (einzeln mit 4 s Pause), RDAP für .com/.de/.app, App-Store nur per Seitenaufruf („Keine Ergebnisse“).
- Umfragen nicht als Claude-Artifact (braucht Claude-Konto), sondern Google-Formulare per Skript; anlegen nur Niels selbst.

## Frühere Bau-Lehren
- FALLE Foto-Lauf: abgebrochene Foto-Teile erzeugten einmal einen Commit mit leeren Bildern. Bei Foto-Commits immer `git show --stat` prüfen („-> 0 bytes“).
- Abnehmen-Schutz: Ziel nie unter BMI 18,5, Tempo gedeckelt, keine Serien-Belohnung fürs Wenig-Essen.
