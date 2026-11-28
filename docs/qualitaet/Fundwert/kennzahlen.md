# Kennzahlen Fundwert

Stand: 2026-11-28 18:26 UTC. 8 von 16 gemessen, 2 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Erkennungsrate Testfotos | 100 % | ≥ 85 % | erfüllt |  |
| Wiederholbarkeit (gleiches Foto 5×) | 3 von 3 gleich, Streuung 38 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 50 % | ≥ 90 % | Befund |  |
| Dauer je Auswertung (Mittel) | 6.4 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 7.1 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.56 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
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
