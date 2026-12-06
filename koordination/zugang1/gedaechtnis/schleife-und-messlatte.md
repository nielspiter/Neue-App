# Branchenführer-Schleife, Messlatte, Prüfen (Notizen 28.11.–4.12.)

Feste Regeln stehen im Repo: docs/SCHLEIFE.md, docs/MESSLATTE.md, docs/SOLL_VORLAGE.md, docs/PORTFOLIO.md, docs/BAUHANDBUCH.md (cznay1). Hier nur, was dort leicht übersehen wird.

## Punktzahl und Freigabe
- 0–100 je App; 85 ohne offenen Pflichtpunkt = Schwelle; Ziel 90–92, beste Apps 93–96. Punktzahl und Freigabe sind getrennt (Messlatte 3.1 Nr. 11).
- Nur der unabhängige Prüfer (Gegenprüfung) zählt; Selbstnoten lagen 18–28 Punkte zu hoch. An Niels nur Prüfer-Zahlen melden.
- Einreichen erst, wenn ALLES fertig ist und nur mit Niels' Ja; kein Zeitdruck. Gestaffelt: erst eine App allein, ähnliche Apps mindestens 3 Wochen Abstand; Stopp aller Einreichungen bei erster 4.3-Ablehnung.
- Vor dem Einreichen einer App: Modellwahl mit Zahlen neu vorlegen, dann neu messen. Freigabe-Prüfung mit Astra.

## Niels' Leitlinien nach seinem iPhone-Test (28.11., Messlatte 3.2 Nr. 24–34)
- Pizza-Regel / beste Vorlage: Vorteile der 2–3 besten gleichen Apps als eigene Umsetzung, Nachteile weg, dann Eigenes. Vor allem das Drumherum (Speichern, Verlauf, Tagebuch, Ziele, Auswertungen, Export).
- Wert einer App: schneller und einfacher ans Ziel als ein neuer ChatGPT-Chat, nicht bessere KI. Direktvergleich 10 Fotos gegen ChatGPT; Rezept nicht einengen.
- Design hochwertig, clean, Apple-Stil mit Farbakzenten, „auf keinen Fall billig“; Funktion vor Politur.
- Reihenfolge: erst EINE App zur Perfektion, dann wenige weitere, dann der Rest.
- Wiederwert-Wunschablauf: Foto → Preis → Plattform vorausgewählt → Anzeigentext → übergeben → nächstes Teil; nicht an eine Plattform gebunden.

## Testen
- Stufen: Roboter im Simulator, KI-Qualität mit Testfotos, simulierte Nutzer mit Gegenprüfung, echte Menschen (nur mit Niels' Ja).
- Foto-Tests nur, um unseren eigenen Teil zu prüfen (KI-Anweisung, Verarbeitung), nur bei Änderung, kleine Sätze, nie über alle Apps. Reine Rechnung in kostenlose Proxy-Tests.
- Genauigkeit der Auswertung getrennt von Ablauf/Bedienung ausweisen. Falsche Entwarnung = Sperrfehler.
- Verdeckte Freigabe-Fotos (qa-freigabe) nie an App-Stränge.
- Menschen-Tests: Mechanical Turk geschlossen; Optionen TestFlight-Link, Prolific, TestFi. Reddit ist aus der Cloud gesperrt.
- Recherche: nur ca. 100 Seitenabrufe/Std für alle Agenten zusammen; Recherchen nacheinander.

## OpenAI / Astra
- Für Bewertung, Kritik, Soll-Konzepte bei OpenAI NUR gpt-6.2-astra („Astra“), nie Sol, kein stiller Rückfall; nur an wichtigen Stellen. Deckel 50 € im Monat (Obergrenze, kein Ziel); drohende Überschreitung früh melden. Protokoll docs/qualitaet/kosten.md. Werkzeug qa/gegenlesen.py (Auftragsarten apps, gesamt, plan, dialog, tabelle-…, markt-…).
- Foto-Auswertung in den Apps ist davon getrennt (siehe kern-und-ci.md).

## Soll-Tabellen je App
- Je App eine Tabelle gegen die 3–5 besten Apps (Farben: dunkelgrün umgesetzt … rot nicht geplant). Daten docs/branche/soll-tabellen/daten/<App>.txt, Erzeuger qa/soll_tabellen.py (Zweig i2n12f). Seite: https://claude.ai/artifact/S2PBoiAkQi9KpYBbCvffDW
- Rote Zeilen selbst ins SOLL.md übernehmen (bei aktiven Apps).

## Produktionsstraße und Nachschub
- docs/NACHSCHUB.md (Punkte-Regeln, Ideen) und docs/PRODUKTIONSSTRASSE.md (Stufen bis 100 Apps/Monat). Zieh-Regel: neue Idee erst nach bestandenem Pilot, ≥5 Apps mit geprüfter 85 und erster App im Store. Heute gilt zusätzlich die Rangliste ohne Kapital (technik-und-markt.md).

## Handbuch-Proben
- Übergabe-Proben 4.12.: 94,7 % (15/15 Kontrollfragen). docs/ERSTER_TAG.md entstand daraus.
