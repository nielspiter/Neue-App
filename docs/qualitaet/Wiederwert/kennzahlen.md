# Kennzahlen Wiederwert

Stand: 2026-11-30 13:49 UTC. 15 von 18 gemessen, 4 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | 0 | 0 | erfüllt | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | 100 % (28 von 28) | ≥ 85 % | erfüllt | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 71 % (15 von 21) | ≥ 85 % | Befund |  |
| Wiederholbarkeit (gleiches Foto 5×) | 3 von 3 gleich, Streuung 80 %, Preis 0 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % (1 von 1) | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 4.3 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 5.8 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.57 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | 48.9 s | < 2 s | Befund | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | 0 | 0 | erfüllt |  |
| Kontrast-Verstöße | 3 | 0 (≥ 4,5 : 1) | Befund | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | 0 | 0 | erfüllt |  |
| Knöpfe ohne Vorlese-Beschriftung | 0 | 0 | erfüllt |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 78 % (mit Gruenteller) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 0 % (mit Briefklar) | < 15 % (vorläufig) | erfüllt |  |
