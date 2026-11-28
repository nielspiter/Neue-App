# Kennzahlen Verkaufsklar

<<<<<<< HEAD
Stand: 2026-11-28 18:26 UTC. 1 von 16 gemessen, 0 unter der Schwelle.
=======
Stand: 2026-11-28 19:22 UTC. 7 von 18 gemessen, 3 unter der Schwelle.
>>>>>>> ded6b5b90a0716b60f272a68a1ffa4e9da2da06b
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | noch nicht gemessen | 0 | offen | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | noch nicht gemessen | ≥ 85 % | offen | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 79 % (11 von 14) | ≥ 85 % | Befund |  |
| Wiederholbarkeit (gleiches Foto 5×) | 3 von 5 gleich, Streuung 240 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % (5 von 5) | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 7.9 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 69.6 s | ≤ 15 s | Befund |  |
| Kosten je Auswertung | 0.59 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | noch nicht gemessen | < 2 s | offen | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | noch nicht gemessen | 0 | offen |  |
| Kontrast-Verstöße | noch nicht gemessen | 0 (≥ 4,5 : 1) | offen | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | noch nicht gemessen | 0 | offen |  |
| Knöpfe ohne Vorlese-Beschriftung | noch nicht gemessen | 0 | offen |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | noch nicht gemessen | < 90 % (vorläufig) | offen | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 1 % (mit Wiederwert) | < 15 % (vorläufig) | erfüllt |  |
