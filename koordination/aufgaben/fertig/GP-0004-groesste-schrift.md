# GP-0004 Größte Schrift: Fortschritt-Diagramme und Foto-Schnellblätter

| Feld | Inhalt |
| --- | --- |
| Ziel | Bei der größten Systemschrift sind auf der neuen Oberfläche die Fortschritt-Diagramme und die Foto-Schnellblätter vollständig lesbar und nichts ist abgeschnitten (AUFGABEN.md D174). |
| Abnahmekriterien | UI-Test oder Bildschirmfoto-Lauf mit größter Schrift (öffentliche Bildnamen, keine Essensfotos des Inhabers) zeigt keine abgeschnittenen Texte; feste Höhen 140/160 bzw. 150×150 durch an die Schrift angepasste Größen ersetzt; CI grün. |
| Eingaben | `Apps/GainPlate/Sources/` Fortschritt- und Foto-Schnellblatt-Dateien der neuen Oberfläche (Präfix `New`), Zweig `rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2 (Bearbeitung Sonnet-Helfer, Prüfung Opus), seit 5.12.2026 23:20 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/21, CI grün. Feste Höhen 140/160 (Gewichtskurve, Wochen-Balken) und Ring 150×150 (Schnellblätter Training/Gewicht) wachsen jetzt mit der Schriftstufe (Faktor 1,0 bis 2,3, NewTypeScaling); Symbolgröße 52 als @ScaledMetric. Unit-Test NewTypeScalingTests. Offen: ein Bildschirmfoto-Lauf mit größter Schrift fehlt noch (kein passender UI-Test vorhanden); Sichtprüfung bitte beim nächsten Fotolauf. Von Opus gegengelesen. |

Angelegt von Zugang 1 am 5.12.2026 23:20 UTC. Eigener Zweig `claude/zugang2-gp-0004`, Pull Request in den genannten Zweig; Zusammenführen macht Zugang 1.
Zusammengeführt von Zugang 1 nach rszyxa (Kopf 3e446294), 6.12. 00:22 UTC.
