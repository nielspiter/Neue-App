# Preiswacht (LimitBell): Ergebnis Runde 9

App-Zweig `claude/preisalarme-leitbild`, Programmstand `998ddd0e84dd24706b1d0f256da4c31ea3e39bf6`, Fotos-Commit `2d787459ea6d4614e8183aebf062d8334ceeefc7`.
Geändert nur `Apps/Preiswacht/`, `docs/preiswacht/` und `docs/screenshots/Preiswacht-*`. Kern unverändert.

Der letzte Programmstand ist gebaut und getestet: 103 Tests, 0 Fehler. Der Fotosatz (92 Bilder) stammt ganz aus diesem Stand. **Zwei Bilder darin sind nicht brauchbar: 15 (Wunschpreis-Fenster fehlt) und 21 (Zustimmung fährt noch hoch).** Die vier erlaubten Läufe sind verbraucht.

## Punkte
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Oberfläche nach H3 | umgesetzt, Abweichungen unten | `Sources/Views/Stil.swift`, `Treppen.swift`, `Unterseite.swift` und alle Ansichten; Fotos neben den Entwurf gelegt | 90 von 91 Entwurfsbildern haben ein Foto, siehe „Fotos“ |
| O16 Link ohne https | umgesetzt | `Sources/Models.swift:466-484`; `testLinksWithoutHttpsAreLoadedEncrypted` | nicht gegen einen echten Shop versucht |
| O17 Knopf während des Holens | umgesetzt | `AddWatchView.swift`: Knopf gesperrt und beschriftet; bei anderer Adresse heißt er „Preis von der Seite holen“; Hinweis und Ansage für VoiceOver | Ansage nicht gehört |
| O18 Getipptes bleibt | umgesetzt | `AddWatchView.swift`: Name nur ersetzt, wenn leer oder unverändert; ein ersetzter eigener Preis wird genannt | – |
| O19 Datenschutz-Datei der Erweiterung | umgesetzt | `Share/PrivacyInfo.xcprivacy` | Prüfung durch Apple erst beim Hochladen |
| O20 Texte | umgesetzt | `STORE.md:32`, „Retour t/m“, eine Anrede in ES und IT | nicht muttersprachlich gegengelesen |
| O21 leere Zwischenseite | umgesetzt | `Einstieg.swift:71`, direkt `stufe = 2` | – |
| Unterste Zeilenlinie im Formular | umgesetzt für das kleine iPhone | `AddWatchView.swift`, `if !Screen.isSmall`; Foto probe-43 | auf dem großen iPhone bleibt sie wie im Entwurf |
| „Ich“ ohne Plus: Zusatz | umgesetzt | Foto 43 | – |
| Sätze passend zum Code | umgesetzt | App, `STORE.md`, `docs/preiswacht`; `testChecksHappenOnlyWhenTheTextsSaySo`, `testTextsPromiseOnlyWhatHappens` | – |
| „zuletzt geprüft“ ehrlich | umgesetzt | `Sources/Pruefstand.swift`: nur echte Prüfungen, gescheiterte werden genannt | – |

## Funktionen: vorher und nachher
Liste vor dem Umbau aus dem Quelltext von `41c69b411`, danach Punkt für Punkt im neuen Quelltext nachgesehen.

| Funktion (Stand Runde 8) | Runde 9 |
|---|---|
| Einstieg: Begrüßung, Beispieltreppe mit einmaliger Bewegung, Preis vor dem Start | da; Satz sagt, wann geprüft wird; danach direkt in den Hauptbereich |
| Wache: nächste Wache groß, Rest als Zeilen, sortiert nach Abstand | da |
| Treffer: eigene Ansicht, Mulde, Schwingen einmal je Treffer, Tippen, Knopf zum Shop | da |
| Wache: Ziehen zum Aktualisieren, langes Drücken löscht | da |
| Warnung „Mitteilungen sind aus“ mit Weg in die Einstellungen | nur noch mit Plus (Vorgabe) |
| Leerer Anfang: Foto oder Link | da, Rollen der Knöpfe getauscht |
| Tipp „in Safari teilen“ bei einer Wache | da |
| Zähler für Treffer an der Leiste, Plus-Knopf, Gratis-Grenze 3, Bezahlseite beim vierten | da |
| Teilen aus Safari, wartende Links ohne freien Platz | da |
| Wache: Preis, Abstand, Versand, Treppe, Goldlinie ziehen, Griff antippen, Wippen beim ersten Mal, Satz „Wunschpreis ziehen“ | da |
| Zeitraum 1 Monat, 3 Monate, alles | da, jetzt Menü „Seit …“ |
| Shops: Liste, mehr als drei aufklappen, öffnen, entfernen, weiteren hinzufügen, günstigster oben | da |
| Jetzt prüfen; geprüft vor …; Fehler je Shop; Ausführung wählen; „ab“-Preis eintragen; andere Währung | da |
| Währungsfrage, Neubeginn nach Shopwechsel, Währung wählen | da, als türkiser Text statt getönter Knopf |
| Gekauft melden aus der Wache, Shop wählen, Preisvorschlag folgt dem Shop | da, „Ich habe es gekauft“ |
| Preisverlauf, tiefster Preis, von Hand eintragen, Wischen und langes Drücken löscht, Rückgängig 5 s (VoiceOver 20 s) | da, Rückgängig als angedockte Zeile |
| Versand ändern, Hinweis „Preise ohne Gewähr“ | da |
| Wache löschen (nur langes Drücken) | zusätzlich sichtbar mit Rückfrage |
| Preis bewachen: Foto aufnehmen, Foto auswählen, Zustimmung vor dem ersten Foto, Gratis-Zähler, Beispiel-Hinweis ohne Dienst | da |
| Link einfügen mit dem Knopf von iOS, eintippen, „Öffnen“ auf der Tastatur, Fehlermeldungen, Ausführungen, zweiter Link | da |
| Von Hand eintragen | da, über den Reiter (zweiter Weg unten entfällt laut Vorgabe) |
| Noch einmal holen nach „keine Verbindung“ | da, unter der Meldung |
| Formular: Produkt, Laden, Versand, Wunschpreis, Link, Währung, Vorschlag 10 % | da |
| Gekauft: Betrag, Frist, Bild, Erstattung anfragen (Text kopieren oder teilen), Kauf hinzufügen, Erledigt, Löschen | da; „Als erledigt ablegen“ und „Kauf löschen“ jetzt auch sichtbar |
| Mehrere Käufe | da: einer groß, die anderen als Zeilen |
| Erinnerung zwei Tage vor Fristende, Kauf in anderer Währung oder Zeitzone | unverändert |
| Bezahlseite: Tarife, Test, Erinnerung, Wiederherstellen, Bedingungen, Datenschutz, Fehler, Testzugang | da |
| Ich: Gespart, Abo, Mitteilungen, Sprache (8), Aussehen, Datenblatt, Zustimmung zurücknehmen, Hilfe, alles löschen, Version | da |
| Hintergrundprüfung mit Plus, Prüfung beim Öffnen, höchstens stündlich | unverändert |
| Gespeicherte Daten | Speicherformat unverändert, `testOldPurchasesStayReadable` |

Nicht mehr da: der ungenutzte Fragebogen im Einstieg (die Liste der Fragen war leer) und ungenutzte Bausteine (Markenzeichen, helle Knopffläche, Kreispfeil).

## Abweichungen vom Entwurf
- **Von iOS vorgegeben:** Blätter beginnen 3 pt höher (59 statt 62). Niedrige Blätter schweben mit Rand; dadurch bricht „Foto auslesen mit OpenAI?“ in zwei Zeilen um. Eingabefenster, Tastatur (Pfeil statt „Öffnen“), Schalter und Stepper sind die von iOS. Nach dem Kopieren heißt der Einfügen-Knopf „Einsetzen“.
- **Wunschpreis-Fenster:** ohne Euro-Zeichen im Feld; auf dem Foto ohne Tastatur.
- **Eingabestrich** bei „Preis eintragen“ höher als die Ziffern.
- **Zurück-Pfeil** 2 pt höher, Kopftitel beim Rollen 4 pt tiefer: beide liegen auf einer gemeinsamen Mitte.
- **Größte Schrift:** mehrzeilige Texte je Zeile rund 1,5 pt höher, Titel 4,5 pt.
- **Griff** rund 3 pt breiter. Beim langen Namen erscheint dadurch eine gestrichelte Hilfslinie, die der Entwurf nicht zeigt; der Name bricht gleichmäßig um.
- **Zeitraum** bei weniger als drei Messungen grau ohne Pfeil (so der Text der Vorgabe, das Bild zeigt ihn türkis).
- **Beispiel-Daten:** Der Staubsauger hat einen Link, darum steht dort „Kopiert einen fertigen Text …“ und die Kaufseite zeigt Shops. Langer Name: zwei statt vier Wachen. Kaufpreis nach Treffer 70,10 € statt 75 €.
- „Ich“ gerollt zeigt einen anderen Ausschnitt; Version „1.0.0“ statt „1.0“. Englische Zeit „8:10 AM“.
- Zusätzlicher Text für gescheiterte Prüfungen, den der Entwurf nicht hat.

## Läufe
| Lauf | Prüfstand | CI | Fotos |
|---|---|---|---|
| 1 | `09f913ba7` | 51645766764 grün, 102 Tests | 51645899166 grün, 92 |
| 2 | `2ed251fc4` | 51688614763 grün, 103 Tests | 51688809289: Teil 1 fertig, Teil 2 durch Ausfall des Macs verloren |
| 3 | `2c27f9c64` | 51720020330 grün, 103 Tests | 51720118594: Bau zuerst am Netz gescheitert, dann grün; Teil 2 fertig; Teil 1 zweimal durch Ausfall des Macs verloren |
| 4 | `d83ec4b72` | 51766146522 grün, 103 Tests, 0 Fehler | 51766271865 grün, 92 Fotos |

Dazu kam ein von mir selbst abgelöster Start (`63072c0f8`, CI 51688578580), der keinen Mac bekam. In Lauf 3 habe ich nur ausgefallene Jobs wiederholt.
Tests vorher 89, jetzt 103. Keiner gelöscht; einige Erwartungen an neue Regeln der Vorgabe angepasst (Schreibweise der Beträge, Maßstab der kleinen Treppe, Zeilen der Bezahlseite, Zustimmungsschlüssel, gemeinsame Zeit, Griffbreite).

## Fotos
92 Fotos aus Lauf 4 unter `docs/screenshots/Preiswacht-*`, die 49 alten Bilder sind entfernt. Alle 92 angesehen und, wo es ein Entwurfsbild gibt, danebengelegt.

Nicht brauchbar, beide zu früh aufgenommen:
- **15-wunschpreis-tippen** zeigt nur die Seite, das Eingabefenster fehlt. In Lauf 3 war es umgekehrt: Fenster da, Seite dahinter leer. Ursache dort war eine Wartehilfe nur für Fotos; meine Korrektur in Lauf 4 hat die Seite zurückgebracht, aber das Foto kam vor dem Fenster. Dass sich das Fenster öffnet, belegt das Foto aus Lauf 3 (Commit `237cafbc2` auf `claude/pruef-preiswacht`).
- **21-zustimmung** zeigt das Blatt mitten im Hochfahren. In Lauf 3 stand es vollständig da (gleicher Commit). Probe-44 zeigt es im neuen Satz auf dem kleinen iPhone fertig.

Ich habe die beiden nicht durch Bilder aus Lauf 3 ersetzt, damit der Satz aus einem Stand bleibt. Behebung: vor diesen zwei Fotos fest warten, bis Fenster oder Blatt stehen; das braucht einen weiteren Fotolauf.

„11-detail-zeitraum-waehlen“ fehlt: Das Menü von iOS öffnet sich nur durch Tippen. Zusätzlich gibt es 47 (Link kopiert) und 49 (dunkles Datenblatt).

## Nicht geprüft
- echtes iPhone; Wischen, Ziehen und langes Drücken von Hand; VoiceOver mit Ton
- echte Shops, echter Kauf, zugestellte Mitteilungen, Prüfung im Hintergrund über Stunden
- geöffnetes Zeitraum-Menü
- Übersetzungen durch Muttersprachler
- Kern-Tests (in der CI übersprungen, Kern unverändert); gebaut wurde auf Intel-Macs

Beim Inhaber: Kontaktangaben, Rechtsprüfung, App Store Connect, Freigabe.
