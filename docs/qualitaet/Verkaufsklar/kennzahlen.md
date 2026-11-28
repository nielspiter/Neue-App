# Kennzahlen Verkaufsklar

Stand: 2026-11-28 22:08 UTC. 14 von 18 gemessen, 6 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | noch nicht gemessen | 0 | offen | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | noch nicht gemessen | ≥ 85 % | offen | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 69 % (11 von 16) | ≥ 85 % | Befund |  |
| Wiederholbarkeit (gleiches Foto 5×) | 3 von 5 gleich, Streuung 338 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % (5 von 5) | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 4.0 s | < 8 s | erfüllt | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 5.5 s | ≤ 15 s | erfüllt |  |
| Kosten je Auswertung | 0.60 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | 85.3 s | < 2 s | Befund | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | 0 | 0 | erfüllt |  |
| Kontrast-Verstöße | 45 | 0 (≥ 4,5 : 1) | Befund | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | 3 | 0 | Befund |  |
| Knöpfe ohne Vorlese-Beschriftung | 6 | 0 | Befund |  |
| App-Größe | 11.1 MB | < 30 MB | erfüllt | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 79 % (mit Gruenteller) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 1 % (mit Wiederwert) | < 15 % (vorläufig) | erfüllt |  |
