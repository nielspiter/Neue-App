# Kennzahlen Restlos

Stand: 2026-11-29 03:04 UTC. 17 von 18 gemessen, 6 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | 2 | 0 | Befund | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | 50 % (10 von 20) | ≥ 85 % | Befund | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 88 % | ≥ 85 % | erfüllt |  |
| Wiederholbarkeit (gleiches Foto 5×) | 5 von 5 gleich, Streuung 461 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 2.9 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 4.7 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.39 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | 31.1 s | < 2 s | Befund | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | 9 | ≤ 12 | erfüllt | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | 67.1 s | < 90 s | erfüllt | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | 0 | 0 | erfüllt |  |
| Kontrast-Verstöße | 14 | 0 (≥ 4,5 : 1) | Befund | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | 0 | 0 | erfüllt |  |
| Knöpfe ohne Vorlese-Beschriftung | 3 | 0 | Befund |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 78 % (mit Gruenteller) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 0 % | < 15 % (vorläufig) | erfüllt |  |
