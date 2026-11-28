# Kennzahlen Wiederwert

<<<<<<< HEAD
Stand: 2026-11-28 18:26 UTC. 2 von 16 gemessen, 0 unter der Schwelle.
=======
Stand: 2026-11-28 19:22 UTC. 8 von 18 gemessen, 2 unter der Schwelle.
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | noch nicht gemessen | 0 | offen | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | noch nicht gemessen | ≥ 85 % | offen | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 71 % (12 von 17) | ≥ 85 % | Befund |  |
| Wiederholbarkeit (gleiches Foto 5×) | 5 von 5 gleich, Streuung 75 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % (4 von 4) | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 2.3 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 3.2 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.32 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | noch nicht gemessen | < 2 s | offen | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | noch nicht gemessen | 0 | offen |  |
| Kontrast-Verstöße | noch nicht gemessen | 0 (≥ 4,5 : 1) | offen | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | noch nicht gemessen | 0 | offen |  |
| Knöpfe ohne Vorlese-Beschriftung | noch nicht gemessen | 0 | offen |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
<<<<<<< HEAD
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 78 % (mit Restlos) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
=======
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 80 % (mit Gruenteller) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
| Gleiche Sätze wie die ähnlichste Schwester-App | 1 % (mit Briefklar) | < 15 % (vorläufig) | erfüllt |  |
