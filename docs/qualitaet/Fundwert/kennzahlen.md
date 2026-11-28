# Kennzahlen Fundwert

<<<<<<< HEAD
Stand: 2026-11-28 18:26 UTC. 8 von 16 gemessen, 2 unter der Schwelle.
=======
Stand: 2026-11-28 19:22 UTC. 2 von 18 gemessen, 0 unter der Schwelle.
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
<<<<<<< HEAD
| Erkennungsrate Testfotos | 100 % | ≥ 85 % | erfüllt |  |
| Wiederholbarkeit (gleiches Foto 5×) | 3 von 3 gleich, Streuung 38 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 50 % | ≥ 90 % | Befund |  |
| Dauer je Auswertung (Mittel) | 6.4 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 7.1 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.56 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
=======
| Sperrfehler im verdeckten Freigabesatz | noch nicht gemessen | 0 | offen | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | noch nicht gemessen | ≥ 85 % | offen | Anzahl siehe Wert |
| Erkennungsrate Testfotos | noch nicht gemessen | ≥ 85 % | offen |  |
| Wiederholbarkeit (gleiches Foto 5×) | noch nicht gemessen | 5 von 5 gleich, Streuung ≤ 10 % | offen |  |
| Ablehnung von Fehlfotos | noch nicht gemessen | ≥ 90 % | offen |  |
| Dauer je Auswertung (Mittel) | noch nicht gemessen | < 8 s | offen | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | noch nicht gemessen | ≤ 15 s | offen |  |
| Kosten je Auswertung | noch nicht gemessen | < 1 Cent | offen | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
| Startzeit im Simulator | noch nicht gemessen | < 2 s | offen | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | noch nicht gemessen | 0 | offen |  |
| Kontrast-Verstöße | noch nicht gemessen | 0 (≥ 4,5 : 1) | offen | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | noch nicht gemessen | 0 | offen |  |
| Knöpfe ohne Vorlese-Beschriftung | noch nicht gemessen | 0 | offen |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 66 % (mit Wiederwert) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 1 % (mit Haarbild) | < 15 % (vorläufig) | erfüllt |  |
