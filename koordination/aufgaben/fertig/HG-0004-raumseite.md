# VORSCHLAG Z2-HG-2 Habgut: Raum-Seite mit sichtbarer Schnell-Aufnahme, Suche und Datum

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit Schalter zeigt die Raum-Seite die Serienaufnahme als sichtbaren zweiten Weg, ein Suchfeld über die Einträge dieses Raums und je Eintrag das Erfassungsdatum. |
| Abnahmekriterien | Nur mit Schalter: Knopf „Serienaufnahme“ steht außerhalb des eingeklappten Bereichs `roomdetail.other` in `RoomDetailView` (`RoomsView.swift`); Suchfeld im Raum nutzt `ItemSearch.results` nur mit `room.items`; `ItemRow` zeigt das Datum aus `Item.createdAt` mit eigenem Wort (z. B. „erfasst am“, nie „added“); neue Texte DE + EN, `scripts/check_strings.py` grün; Test: Suche im Raum findet keinen Eintrag eines anderen Raums; ohne Schalter unverändert; CI grün. |
| Eingaben | `Apps/Habgut/Sources/Views/RoomsView.swift`, `Apps/Habgut/Sources/Search.swift`, Sprachdateien unter `Apps/Habgut/Resources/` (hebc7k) |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | HG-1 |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:15 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/43 im Sammelzweig claude/zugang2-habgut-nah (048c6f1a, Textkonflikt mit HG-0007 von Zugang 2 gelöst). Mit Schalter: Serienaufnahme sichtbar unter dem Raumfoto-Knopf, Suchfeld nur über die Einträge des Raums (`ItemSearch.results(in:query:)`), „erfasst am …“ in `ItemRow` (auch in ClaimView und Gesamtsuche, nur mit Schalter). Test `testRoomSearchFindsOnlyItemsOfThisRoom`. **Nicht kompiliert** (Habgut in der CI pausiert). |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-2; Tabelle Zeilen H5 und H7). Habgut-Bau startet etwa am 24.12.2026; vorher nicht nehmen. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
