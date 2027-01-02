# Pakuno (Ordner Paketlotse)

**Zweck:** Alle Pakete in einer Liste: was heute kommt, was abgeholt werden muss und wo noch Geld aus einer Rücksendung
aussteht. Neue Sendung in höchstens drei Tipps (Etikett scannen oder Nummer einfügen, Dienst wird erkannt, Speichern).

**Bauvorgabe:** `SOLL.md` · Leitbild `LEITBILD.md` (pkge) · Entwürfe `entwuerfe/README.md` (Entwurfsseite https://claude.ai/artifact/9g6QJHjatFsMKWmnQCo28S).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.paketlotse` |
| Proxy | keiner (keine Foto-KI; Texterkennung des iPhones) |
| Abos | `paketlotse.plus.yearly` (9,99 €, 7 Tage gratis), `paketlotse.plus.monthly` (1,99 €); kein Wochenabo |
| Gratis | bis 5 offene Sendungen und 2 offene Rücksendungen, alle Grundfunktionen |
| Aufbau (SOLL.md 10) | floating · segments · tiles · links · straightToScan · timeline · calm · none · cards · outlined · block, gradient · grouped · default, heavy |
| Farben | Oberfläche „Aushang“ (Entwurf C6, 24.12.2026): Weiß `#FFFFFF`, Schrift und Knöpfe `#10151F`, gezeichnete Pakete in Blau mit Klebeband in Koralle; dunkel eigene Werte. Alle Farben in `Sources/Recipe.swift` (`Palette`) |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Auswahl in „Ich → Sprache“ |
| Symbol | Ecke eines Pakets mit abgerissenem Klebeband, hell, dunkel und einfarbig (`marke/symbol-*.svg`); das frühere Symbol liegt in `store/altes-symbol/` |

## Eigener Nutzen (Apple 4.3)
- **Rücksende-Wächter:** Frist, abgeschickt am, Erstattung erwartet bis (sonst 14 Tage nach Absenden), Betrag; Summe „Noch offen“; Erinnerungen.
- **Abholen:** Abholcode groß zum Vorzeigen, Ort, Frist mit Erinnerung am Vortag, „Ich hab’s abgeholt“ mit einem Tipp.
- **Ehrlicher Stand:** nur vom Paketdienst oder vom Nutzer; Zeitleiste zeigt, woher jeder Eintrag stammt. Keine erfundenen Zeiten.

## Datenblatt
Auf dem iPhone: Sendungen, Namen, Abholcodes, Beträge, Notizen. Kamera liest nur Text/Strichcode (VisionKit), kein Bild gespeichert.
Hinaus nur auf Tippen: „Bei … ansehen“ öffnet die Seite des Dienstes mit der Nummer. Automatische Abfrage folgt (Sendungsnummer + Dienst,
Inhaber-Ja 14.12.2026), sobald ein Abfrage-Schlüssel da ist (`koordination/entscheidungen/paket.md`).

## Wünsche an den Kern
- `TabShell` mit frei belegbarem Mittelknopf (heute eigene Leiste in `Views/RootView.swift`, weil der Kern-Knopf die Foto-Auswertung startet).

## Teilen und Einfügen (28.12.2026)
- „Teilen“ (Ziel `PaketlotseShare`): markierter Text oder Link aus Mail, Shop, Safari. Nummer und Dienst erkennt `Carriers` auf dem iPhone; bei mehreren Diensten wählt der Nutzer. Ablage `Eingang` in der App-Gruppe `group.com.nielspiter.paketlotse`, die App übernimmt beim Öffnen (`Ledger.uebernimmGeteiltes`). Die Gratis-Grenze gilt auch hier.
- „Einfügen“ steht auf dem Start neben dem Datum, sobald Text in der Zwischenablage liegt; gelesen wird erst beim Tippen.
- Vor dem nächsten TestFlight-Upload bei Apple freischalten: App-ID `com.nielspiter.paketlotse.share` und App Groups für beide IDs (`scripts/asc_faehigkeiten.json`).

## Löschen, Sichern, Erinnern (30.12.2026)
- Löschen fragt nicht nach: „Rückgängig“ steht zehn Sekunden da und bringt alles zurück (`SendungKopie`, `RetourenKopie`). Nur „Alle Daten löschen“ fragt.
- Jedes Sichern läuft über `ModelContext.sichern()`: Geht es nicht, steht alles wieder wie davor, und die App sagt es.
- Eine Nummer, die schon offen in der Liste steht, lässt sich nicht noch einmal anlegen; der Knopf führt zur vorhandenen Sendung.
- Nach Mitteilungen fragt iOS erst, wenn der erste Tag mit Erinnerung eingetragen ist. Sind sie im iPhone aus, steht das in „Ich“ mit dem Weg zu den Einstellungen.

## Neue Gestaltung des Starts (31.12.2026, nur Testversionen)
- Ein großes Paket ist zuerst dran (Name, Dienst, der eine Knopf), darunter liegen flache Schichten (`Stapel.swift`, `Views/StapelStart.swift`). Alle haben dieselbe Breite und Tiefe.
- Überschrift: was heute ist. „Heute kommt“ steht nur da, wenn alles im Wagen ist, sonst „Heute: 1 Paket“. Bei Verspätung steht sie rot da („Überfällig seit …“).
- Ist eine Abholung zuerst dran, stehen Ort, Code groß, Frist und Klebeband je Tag auf dem großen Paket.
- Eigene Schichten: die nächste Abholung (Resttage und Klebeband), das erste zu Klärende, was heute noch kommt. Alles andere liegt in „3 weitere Pakete“; daneben steht rot „2 zu klären“, sonst „1 abholbereit“ oder „nächstes morgen“.
- Code, Ort und letzter Tag der zweiten Abholung: ein Tipp auf ihre Schicht, unter „Abholen“ und in der Liste hinter „weitere Pakete“ (`OffeneView`, alle offenen Sendungen).
- Klebeband der Frist im Stapel: Es beginnt mit „heute“ (blass), dann ein volles Feld je verbleibendem Tag, am Ende steht „bis Fr“. Nur Wochentage ohne dieses Wort und ohne „heute“ waren nicht zu verstehen (Prüfung 2.1.2027). Unter „Abholen“ und bei Retouren: so viele Felder wie „noch 6 Tage“ (morgen bis letzter Abholtag, `FristBand.verbleibend`), darunter die Wochentage; blau, erst bei höchstens zwei Tagen korallenrot.
- Das große Paket ist so hoch wie sein Inhalt; bleibt unter „Zugestellt“ Platz, wächst es um bis zu 140 Punkt, statt dass dort eine Lücke steht. Ein Zeitfenster der Zustellung kennt die App nicht, darum steht keins da.
- Die untere Leiste hat Zeichen über den Wörtern; der gewählte Reiter liegt auf blauer Fläche.
- „Zugestellt“ liegt ohne Rollen entweder ganz über der Leiste oder ganz darunter (`StapelRechnung.luft`).
- Gilt auch ohne Pakete und in den Bedienungshilfen-Größen. Umschalten: „Ich“, „Gestaltung zum Testen“ (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`); „Alle Daten löschen“ setzt zurück. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
