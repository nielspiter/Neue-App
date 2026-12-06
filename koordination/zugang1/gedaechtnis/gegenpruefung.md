# Gegenprüfung (unabhängiger Prüfer) – Kurzfassung der Notizen bis 5.12.

Vollständiges Protokoll mit allen Zahlen und eingefrorenen Regeln: docs/qualitaet/gegenpruefung.md auf Zweig claude/project-thread-2pechx. Ergebnis je App in Apps/<Name>/SOLL.md unter „Geprüft“.

## Prüfregeln
- „erfüllt“ nur mit Foto/Test/Messwert; nur Code = teilweise; nachweislich falsche Aussage = offen.
- Bild-Datum im Repo ist kein Alter (CI legt nur geänderte Bilder ab). Foto-Alter per git log prüfen.
- Jeden geschätzten Nebenwert, Titel und Export auf Nr. 37 (offener Zustand bleibt überall offen) und Nr. 38 (keine Scheinzahlen) prüfen, nicht nur den Hauptwert.
- Regeländerung nach Ergebnis gilt nie rückwirkend. Nicht am verdeckten Satz iterieren. Fallnamen der verdeckten Fotos nie weitergeben.
- Genauigkeit getrennt ausweisen (bekannte Fälle, verdeckter Lauf, Chat-Vergleich), Vermerk „hängt am Testmodell“.
- A17 (Datenweg) erreicht man mit einem Abfang-Test wie GainPlate Tests/DataSheetTests.swift (Feld für Feld gegen APP.md).
- Store-Stichwörter mit fremden Marken (vinted, ebay …) = Ablehnungsrisiko Apple 2.3.7, bei allen Apps prüfen.
- Prüfer läuft auf Opus; Fable nur für die echte Freigabe-Prüfung vor dem Einreichen.

## Letzte Zahlen (Fassung 3.2, Stand der Notiz)
GainPlate 89,3 / 88,3 (vor Neuaufbau, neu zu bewerten) · Wiederwert 85,5 · Fangbuch 86,9 · Haarbild 86,3 · Fundwert 83,9 (86,4 nach Behebung) · Rotstift 89,3 · Zutatenklar 85,6 · Haltungscheck 83,2 · Kartenwert 81,5 · Ketoblick 81,5 · Grünteller 81,2 · Stilfaden 80,7 · Wandklar 79,2 · Habgut 79,1 · Leichtraum 69,5. Keine App ist freigegeben (Freigabetest mit Veröffentlichungs-Modell, iPhone-Test, Recht, Ja des Inhabers fehlen).

## GainPlate-Sonderregeln
- G-15 Fassung d (Circa-Zahl, eingefroren 2.12.): Abweichung ≤25 % (Eiweiß 30), kleine Portionen gesondert mit Absicherung K („Bei kleinen Portionen schätzt das Foto oft zu hoch“, unter 300 kcal „Sehr grobe Schätzung“). Gerundet (50/25 kcal, 5 g), „ca.“ überall. Wertungslauf nur einmal nach Modellwahl, Kosten im Rahmen 15 €.
- Abnehmen und Definieren bleiben AUS (LoseRules.released=false in jedem Bau prüfen) bis Prüfung durch jemand vom Fach (Niels 4.12.). Messlatte Nr. 42 (G-A9–A14) für Schutzregeln. BMI-Schutzgrenze 17,5.
- Keine Nährwertzahl ohne nachprüfbare Quelle (USDA mit FDC-Nummer, Workflow vergleicht erzeugte mit Repo-Dateien).
- Neue Oberfläche (Neuaufbau): geprüft nur mit Bildern, die nicht offen ins Repo kommen; ein „ca.“ je Bildschirm + Satz „ungefähr/circa“ reicht dort.
