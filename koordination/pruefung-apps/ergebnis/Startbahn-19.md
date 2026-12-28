# Startbahn (Avinota) – Bau Runde 19, 28.12.
Zweig `claude/flugtracker-leitbild`: `a14a8a6c5e4cc99a8e49875ce407de8295ad87b9` (vorher `b83378334`). Kern, Proxy und Beispieldaten unverändert. Pfade ab `Apps/Startbahn/`.
**Prüflauf und Fotolauf gestartet, Ergebnis steht aus.** Unter Linux gerechnet sind nur die Regeln und Texte. Die geänderten Seiten sind dort nur auf Schreibfehler gelesen: Übersetzung fürs iPhone, Abstände und Umbrüche sind noch nicht belegt.

## Hinweise aus der Design-Prüfung
| Punkt | Ursache und Änderung |
|---|---|
| **E1** Statuswort bricht um | Angaben und Status waren ein Fließtext. Der Status steht jetzt rot in eigener Zeile (`StateLine`). Gleicher Fehler mitbehoben: Unterzeile der Flugseite, Unterzeile auf dem Start (letzte Fassung konnte den Status abschneiden), Unterzeilen aller Titel und Blätter, „Gefordert am … · Antwort bis …“. Die Regel gilt unabhängig von der Sprache |
| **E2** | Knopf „Angaben ergänzen“, Text auf zwei Sätze gekürzt, 8 Sprachen |
| **E3** | Nach dem Kopieren mit Lücken heißt der volle Knopf „Name und IBAN ergänzen“, „Name ergänzen“ oder „IBAN ergänzen“ und öffnet das erste leere Feld; darunter „Noch einmal kopieren“. „Als gefordert markieren“ kommt dort erst nach dem Kopieren des vollständigen Textes, auf der Fallseite bleibt es |
| **E4** | Größte Schrift: 16 pt zwischen vollem Knopf und Textknopf an allen fünf Stellen, wo sie sich folgen; 12 pt vor „Nächste Schritte“. Weitere Ursache: Kleine Textknöpfe ragten unsichtbar über ihre Zeile und lagen bei größter Schrift auf der Nachbarzeile, auch im Logbuch und in der Schlusszeile des Starts |
| **E5** | **Echter Mangel**, die Uhr im Bild stimmte. Nach der Landung steht unter der Bahn rot „Direkt zu Gate Z 50“, darunter „Noch 35 min bis zum Abflug.“; ohne Gate „Direkt zum Anschluss“. „Anschluss verpasst?“ steht jetzt vor der Frage nach der Ankunft. Reicht die Zeit, erscheint nichts |
| **E6** | **Beides.** Das Foto rechnete ohne die gestellte Uhr. Echt war: Bei einer Vorverlegung konnte „Losfahren rückt auf 03:50“ um 4:00 dastehen. Losfahren und Boarding werden nur noch genannt, wenn die neue Zeit noch kommt; das Blatt benutzt die Uhr der Seite. Die geschätzte Ankunft bleibt stehen, sie ist kein Rat |
| **E7** | Leere Felder fehlen. Sind alle leer, ist es eine Karte ohne Abrisslinie |

**Foto-Uhr:** Elf ungültige Zeiten geändert (100 bis 106, p30, p33, p98, p99). p30 hat dafür 150 statt 90 min Verspätung. Neue Motive: `p100` klein, `p102` größte Schrift, `p103` dunkel (alle E5), `p101` klein und polnisch (E1).

## Punkte aus der Nachprüfung
| Punkt | Änderung |
|---|---|
| **N1, N4** falscher Betrag | **Ursache:** Ein ausgefallener Rückflug zählte nicht als Rückkehr, also galt der Flug von morgen als Ersatz. Fiel zwischen zwei Flügen derselben Strecke auch der Weg zurück aus und liegt der zweite an einem anderen Tag, nimmt „Rechte“ ihn nicht mehr an, sondern fragt beim ausgefallenen Flug (`Instead.isOtherTrip` in `Sources/Faelle.swift`). Passt die eingetragene Ankunft dazu, gehört er zum Fall |
| **N3** | Eigener Satz: „Sie sind nicht mitgeflogen. Diese Reise zählt für sich. Geld kann es nur für den Flug davor geben.“ |
| **N2** | Teilweise: Bei einem Flug vom Vortag kommt ohne Antwort immer zuerst die Frage nach dem Ersatzflug, nie gleich ein Betrag. **Bekannte Grenze:** Antwortet man „Ja“, zählt weiter der Flug vom Vorabend (125 €). Das zu ändern bräuchte eine neue Regel |

Start, Plätze, Erinnerungen und Logbuch sind nicht berührt (`Sources/Reise.swift` unverändert).

## Tests
- 10 neue in `Tests/Runde19Tests.swift`, 9 davon laufen unter Linux und sind grün (Bordkarte braucht das iPhone). Mit den alten Regeln sind 8 der 9 rot; der neunte schützt den echten Ersatz vom nächsten Tag.
- **Eine alte Erwartung ist geändert:** `testWholeDayTripMovedToTomorrow` (Y4) verlangte 250 € ohne Frage, mit genau den Einträgen aus N1. Jetzt: 0 €, Frage nach der Ankunft, danach 250 €. Dazu angepasst: Knopftexte des Schreibens (jetzt Satz und Knopf geprüft) und die Uhr in `testShiftNamesOnlyWhatMoves`.
- Alle unter Linux lauffähigen Tests grün außer `testPrivacyManifestIsComplete` (braucht das App-Paket, wie bisher). Übersetzungen OK.

## Geldprobe, vorher und nachher
| | Lauf 18 | Lauf 19 |
|---|---|---|
| Startzahl 7, 13.529 Reisen: zu hoch / fehlt still | 248 / 135 | 248 / 135, Reise für Reise gleich |
| Startzahl 101, 13.452: zu hoch / fehlt still / Flug aus fremder Reise | 222 / 113 / 2 | 222 / 112 / 0 |
| Startzahl 2027, 13.486: zu hoch / fehlt still | 221 / 127 | 221 / 127, gleich |
| Pendlerprobe, 39.172 Reisen (selbst gebaut, nicht die des Prüfers): zu hoch / fremder Flug mit richtigem Betrag / „prüfen lassen“ | 314 / 278 / 83 | **0 / 0 / 2** |

„Zu hoch“ in den ersten Zeilen sind die bekannten Abweichungen des Vergleichs. Startzahl 101: In Nr. 10064 fragt die App jetzt nach der Airline, statt still nichts zu nennen; Nr. 19154 (Umweg über Amsterdam) ist behoben.

## Offen
- Fallen Hin- und Rückflug aus, steht beim **Rückflug** „prüfen lassen“, bis die Ankunft des Hinflugs eingetragen ist. Danach fragt auch er. Nie ein falscher Betrag; unverändert.
- Nachmittags zeigen einige Fotos (p27, p31, p32, 103, 105) die 12-Stunden-Uhr. Nicht Teil des Auftrags, nicht geändert.
- Rechte-Texte juristisch prüfen lassen, Bedienung am iPhone: wie bisher.

## Läufe
- **Prüflauf (Bau, Tests): 52208071722**, **Fotolauf (alle Motive): 52208084413**, beide auf `claude/pruef-startbahn19` (`d977efac63704e03785a7257aa5fcd117ac1d160`, App-Ordner gleich `a14a8a6c5`). Noch kein Ergebnis.
- Prüflauf 52202255281 (Lauf 18): abgebrochen, der App-Bau hatte noch nicht begonnen.
