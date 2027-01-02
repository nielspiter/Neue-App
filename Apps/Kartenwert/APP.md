# Kartenwert (Store-Name: Valtago)

**Zweck:** Sammelkarte oder Münze fotografieren und wissen, welche Ausgabe es ist. Die Stücke stecken in einem Ordner, der
fehlende Nummern zeigt. Einen Preis gibt es nur mit Quelle und Datum, sonst steht da „Preis unbekannt“.

**Zielgruppe:** Sammler und Eltern in Deutschland und Österreich, die wissen wollen, was im Album steckt, was fehlt und ob sich
Verkaufen oder Grading lohnt.

| Was | Wert |
|---|---|
| Name | Valtago (Ordner und Kennungen heißen weiter Kartenwert) |
| Bundle-ID | `com.nielspiter.kartenwert` |
| Proxy-IDs | `cards` und `coins` (`proxy/src/recipes/`) |
| Abos | `kartenwert.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `kartenwert.premium.monthly` (Vorschlag 5,99 €), kein Wochenabo |
| Gratis | 5 Auswertungen insgesamt; Sammlung, Marktpreise, „Preis ohne Foto nachsehen“ und Tabelle immer |
| Aufbau | Eigene Leiste mit vier Reitern (Start, Sammlung, Wert, Profil) und Kamera-Knopf mit Wort in der Mitte, erste Seite mit Foto und Preis-Satz, von dort ohne Fragen direkt zur Kamera (zwei freiwillige Fragen im Profil unter „Hilfe“), eigene Bezahlseite (`CardPaywall`): eigene Karten offen, der Rest verdeckt im Fächer, der abgebuchte Betrag groß, der Monatswert klein. Neue Gestaltung: auf der Wertseite ist die Summe die eine große Zahl, darunter steht die Veränderung mit der Zahl der Stücke, für die sie gilt, und die Karten dahinter gleich hoch auf einer Linie (`ValueChange`; größte Veränderung zuerst, Plus oder Minus groß darunter, ab der vierten als Zeile), zusammen ergeben sie genau die Veränderung; darunter steht in der Zeile „Preisverlauf“ „für diese 6 Stück“ und die kleine Linie mit dem Monat am Anfang und der Veränderung mit Monat am Ende (ab drei Monaten, `ChangeLine`), ohne zweite Summe neben der großen; die Summe dieser Stücke, zusammengerechnet mit denen ohne Verlauf, steht dahinter; groß und mit allen Karten steht sie dahinter, auf der Kartenseite stehen die vier Noten klein in einer Zeile unter dem Zustand, auf der Bezahlseite steht der Nutzen als eigene Zeile, die Sammlung ist eine dunkle Albumseite mit neun Klarsichttaschen; ein Ergebnis ohne Marktpreis zeigt die zwei Wege zum eigenen Preis (nicht bei offener Echtheit), und findet das Nachsehen ohne Foto keinen eindeutigen Preis, steht die Nummer groß zum Ändern da (`BoldStates.swift`) |
| Aussehen | Weißer Grund `#FFFFFF` (dunkel `#0B0B0F`), Knöpfe, Auswahl und Links `#111317`, Gemessenes (Randmaß, Lage des Marktpreises, Verlauf) `#4F5BFF`, Systemschrift, große leichte Zahlen, keine Kästen und keine Verläufe auf Flächen. Bunt sind nur Karten und Münzen |
| Markenzeichen | **Umdrehen und einordnen:** Auf dem Start liegen die eigenen Stücke als Bilder, die Bildfläche entspricht dem Betrag (Preis mal Anzahl, Münzen mit gleicher Fläche), nach demselben Betrag sind sie geordnet (`ValueWall`, `ValueSize`). Mehrfache liegen als Stapel. Im Ergebnis dreht sich die Karte um; ihr Platz nach Wert folgt nach dem Ablegen. Dazu die Ordnerseite mit 3 × 3 Taschen, fehlenden Nummern und einem Streifen aller Seiten, und das **Randmaß**: vier Striche mit Zahlen, nur wenn der Nutzer selbst gemessen hat, und nur in der Nahansicht |

## Preisregel (Kern der App)
1. **Marktpreis:** genau die Zahl der Datenbank, mit Quelle, Datum und Link. Nur für Magic (Scryfall), Pokémon (TCGdex) und
   Yu-Gi-Oh! (YGOPRODeck), nur in Euro und nur, wenn Name, Nummer, Set und Ausführung zusammenpassen. Im Zweifel kein Preis.
   Nennt die Datenbank mehrere Durchschnitte (TCGdex: gestern, 7 und 30 Tage), steht dort die Spanne daraus und der Marktpreis darin.
   Zu welchem Zustand der Preis gehört, sagt keine der drei Datenbanken; direkt über der Zahl steht darum „Marktpreis ohne Zustand“, darunter leise die Quelle mit Datum und als Knopf der Weg zu verkauften Karten.
   Die Skala heißt „Letzte 30 Tage“. Nennt sie nur einen Wert, steht nur dieser da; die App rechnet nie selbst eine Spanne.
2. **Eigener Preis:** vom Nutzer eingetragen, mit Datum. Er geht vor.
3. Sonst **„Preis unbekannt“**. Ist die Ausgabe nicht bestätigt: „offen“. Ohne Nachfrage gilt nur eine Erkennung mit „high“.
4. **Marktpreise verfallen**, sobald sich Spiel, Set, Nummer, Ausführung oder Sprache ändern. Ändert sich nur der Zustand, bleiben sie stehen.
   Beim eigenen Preis und beim Preis mit Note fragt die App in beiden Fällen „Gilt dein Preis von … noch?“; bis zur Antwort bleibt er stehen,
   auch das Verkaufsblatt sagt es dazu, und zurück beim alten Stand gilt wieder der alte Preis. Dasselbe gilt für den eigenen Preis einer Münze.
5. **Echtheit offen:** Fällt auf dem Foto etwas auf, gibt es keinen Preisvorschlag, keinen Verkaufsrat und kein Grading-Urteil. Inserat, Paket und
   Summe nennen es. Die App bestätigt nichts und schließt nichts aus, sondern sagt, wer es prüfen kann. Die Warnung steht vor dem Preis, der Hauptknopf führt zur Prüfung, Verkaufen bleibt leise darunter.
   Trägt der Besitzer ein, wann er das Stück hat prüfen lassen, steht dort und im Inserat „Laut Besitzer geprüft am …“, nie „echt“; dann entfallen die Sperren.
6. **Nicht gefunden** steht nur da, wenn die Datenbank geantwortet hat. Ohne Verbindung sagt die App das und fragt beim nächsten Öffnen wieder.
   „Mehrere Ausgaben“ (Yu-Gi-Oh!) steht nur da, wenn die Datenbank wirklich mehrere kennt.

Ist keine Auswertung eingerichtet, sagt die App das. Ein Beispiel-Ergebnis gibt es nur für automatische Bildschirmfotos in Testfassungen.

Eine Schätzung der KI erscheint nie als Betrag und zählt nie mit. Sie löst höchstens den Satz aus, dass sich ein Blick auf echte
Verkäufe lohnt. Nennt ein freier Satz der KI einen Betrag, wird er nicht gezeigt (`Valuation.remark`). Summen nennen immer, wie viele
Stücke einen Preis haben, sobald einer fehlt. Auf dem Start steht unter der Summe genau eine Zeile; antippen zeigt alles Weitere. Fremde Währungen werden nicht umgerechnet und nicht mitgezählt.

## Eigener Nutzen
- **Ausgabe klären:** Bei unsicherer Erkennung eine Frage nach einem sichtbaren Merkmal (Ja, Nein, Weiß nicht) oder eine Liste mit den
  aufgedruckten Nummern. Alles lässt sich von Hand ändern.
- **Karte unter der Lupe:** Ecken und Kanten des eigenen Fotos stark vergrößert, dazu der Befund in einem Satz und der Zustand, änderbar im Vergleich der eigenen Ecke mit je einem Beispielbild für die sieben Stufen; die Zentrierung misst der Nutzer mit vier Linien selbst
  (z. B. 56:44). Gemessen wird nur auf dem iPhone.
- **Ordner:** je Set nach Nummern, neun Taschen je Seite, Lücken sichtbar, Karten über der Set-Größe zählen als Sonderkarten extra, dasselbe Set in zwei Sprachen steckt in einem Ordner (erkannt am Kürzel), oder „Nur meine“ groß und ohne Lücken; dazu Liste mit Suche und ein Münztablett.
- **Wert:** die ganze Sammlung und wie sich die Marktpreise derselben Karten seit Beginn des Verlaufs entwickelt haben und welcher Betrag nicht darin steckt;
  darunter je eine Zeile zu Zuwachs seit dem Kauf (nur Stücke mit Preis und Kaufpreis), Verkaufsliste und Abzeichen.
- **Lohnt sich Grading?** Gerechnet aus dem Preis der Karte, dem selbst gefundenen Preis mit Note und den eigenen Kosten.
- **Verkaufen:** Inserat für eine Karte oder ein Paket; einen Preis setzt der Nutzer oder er kommt aus einem belegten Preis.
- **Tabelle** mit Herkunft, Datum und Beleg-Link je Stück, ohne Abo.

## Abstand zu den Schwester-Apps (Apple-Regel 4.3)
| App | Frage der App | Was nur dort steckt | Abgrenzung |
| --- | --- | --- | --- |
| **Kartenwert** | Welche Ausgabe ist diese Karte oder Münze, und was fehlt mir noch? | Set und Nummer, Ordnerseiten mit Lücken, Marktpreis je Ausgabe mit Link, Grading | keine Kleidung, keine Antiquitäten, kein Hausrat |
| Wiederwert | Wie verkaufe ich dieses gebrauchte Teil? | Kleidung und Schuhe, geprüftes Inserat je Plattform, Versand, Einnahmen | Kartenwert hat keinen Verkaufs-Fahrplan, keine Gebühren und keinen Versand |
| Fundwert | Was ist dieses alte Stück, und aus welcher Zeit? | Antiquitäten und Kunst, Datierung, Merkmale prüfen, Gutachter-Mappe, Wertspanne | Kartenwert zeigt eine Spanne nur, wenn die Preisquelle sie hergibt, datiert nichts und kennt nur Seriendrucke und Münzen |
| Habgut | Was gehört alles zu meinem Hausrat? | Räume, Neuwert, Belege, Versicherungssumme, Schadensliste | Kartenwert hat keine Räume, keinen Neuwert und keine Versicherung |

## Besonderheiten
- Keine Marken in Name, Symbol und Store-Bildern. Bildschirmfotos zeigen erfundene Karten mit eigenen Bildern (Fotokarte und Kartenecken mit KI erzeugt, den Spieler gibt es nicht); Beispielpreise tragen
  die Quelle „Beispiel-Datenbank“.
- Entfernen fragt nicht nach: Zehn Sekunden holt „Rückgängig“ das Stück samt Fotos und Preisen zurück (`RemovedPiece`).
- Je Karte höchstens eine Preisabfrage am Tag, mit kleiner Pause zwischen den Karten.
- „Alle Daten löschen“ entfernt Stücke, Fotos, Einstellungen, Abzeichen und die geteilte Tabelle. Die Erinnerung an das Ende der
  Testzeit bleibt bewusst stehen, sie schützt vor einer ungewollten Abbuchung. Eigene Mitteilungen verschickt die App nicht.

## Offene Punkte für Niels
- Datenschutz- und Hilfeseite (`docs/kartenwert/`): Name, Anschrift und E-Mail eintragen.
- Preise in App Store Connect anlegen, Altersfreigabe ausfüllen.
- Nutzung der Preisdaten in einer App mit Abo bei TCGdex und YGOPRODeck klären; Spielnamen in der Beschreibung prüfen lassen.
  Scryfall verlangt, dass die Preise ohne Bezahlung zugänglich sind. So ist es gebaut.
- Marke „Valtago“ prüfen lassen.

## Datenblatt (Messlatte 3.0, Punkt 4)

**Stand 30.12.2026:** „Deutsche Karte“ beim Nachsehen ohne Foto fragt zusätzlich das deutsche Verzeichnis von TCGdex, mit denselben Angaben (Name oder Kartenkennung). Kein neuer Datenweg.

**Stand 25.12.2026 (Aufbau, kein neuer Datenweg):** Die Bezahlseite sagt auch bei Gratis-Tagen, dass sich das Abo automatisch verlängert. Die Schrift wächst bis zur größten Stufe des iPhones.

**Stand 24.12.2026:** Angaben ändern oder eine andere Ausgabe wählen geschieht nur noch auf dem iPhone. Es wird nichts neu ausgewertet, das Feld `user_correction` wird nicht mehr gesendet. Kein neuer Datenweg.

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die folgenden Angaben übertragen. Stand: 2026-11-28, Code-Stand Zweig `claude/project-thread-e4wcma`. Am gebauten Stand geprüft (2026-11-30, CI-Lauf 46375143678, Commit 06948faa): `Tests/DataSheetTests.swift` fängt die Anfrage an den Vermittler und die Abfragen bei Scryfall, TCGdex und YGOPRODeck ab und vergleicht sie Feld für Feld mit dieser Tabelle (damals 6 von 6 grün; für den Stand 24.12.2026 angepasst, noch nicht gebaut). Nicht abgedeckt: Aufruf vor der Zustimmung und nach Ablehnung (prüft der Kern).

| Angabe | Wann | An wen | Wofür |
| --- | --- | --- | --- |
| Fotos (1 bis 3, als JPEG neu gespeichert, ohne Ortsangaben) | bei „Auswerten“, erst nach der Zustimmung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) | Auswertung |
| Münzen: dieselben Fotos (Vorderseite, auf Wunsch Rückseite und Rand), Sprache, Land, optionaler Text; `goal` nur beim Ziel „Verkaufen“; App-Kennung `coins` | bei „Auswerten“ im Bereich Münze | Vermittler → KI-Dienst | Auswertung der Münze. Geprüft in `Tests/CoinAndEditionTests.swift` |
| Sprache und Land des iPhones (z. B. „de“, „DE“) | mit jeder Auswertung | Vermittler → KI-Dienst | Sprache der Antwort, Währung und Marktplätze |
| Optionaler Text des Nutzers zum Foto | nur wenn eingetippt | Vermittler → KI-Dienst | Auswertung |
| Gesammelte Spiele und Ziel aus den freiwilligen Fragen im Profil (`collects`, `goal`), nur wenn beantwortet | mit jeder Auswertung | Vermittler → KI-Dienst | Erkennung erleichtern. Färbt Zustand und Wert nicht |
| Kartenname, Set-Kürzel (nur Magic), Sammlernummer (nur Magic), Sprache der Karte (nur Pokémon, als Teil der Adresse; beim Nachsehen ohne Foto die Sprache, in der der Name gesucht wird: die der App und Englisch, mit „Deutsche Karte“ auch Deutsch). Beim Nachsehen nur mit der Nummer: Magic Set-Kürzel und Nummer, Yu-Gi-Oh! der Kartencode als englischer Code, Pokémon nur Set- und Kartenkennungen aus dem englischen Verzeichnis, mit „Deutsche Karte“ dieselbe Kennung auch im deutschen | nach dem Ergebnis und beim Auffrischen (nur Pokémon, Magic, Yu-Gi-Oh! und Euro) oder bei „Preis ohne Foto nachsehen“ | Scryfall, TCGdex oder YGOPRODeck, direkt vom iPhone, nie mit Foto | Marktpreis abrufen. Die Dienste sehen wie bei jedem Abruf die IP-Adresse |
| Gemeinsamer App-Schlüssel, App-Kennung und eine zufällige Gerätekennung (`X-Device-Id`, Kern `DeviceID`) | mit jeder Auswertung | Vermittler | Zugang, Wahl des Rezepts, Missbrauchsgrenze. Laut Kern-Strang: zufällig, ohne Personenbezug, vom Vermittler nicht gespeichert; nur Schlüssel der Cloudflare-Begrenzung (Zähler ca. 1 Minute) |

Nicht übertragen: Name, Konto, gespeicherte Stücke und Inserate, eigene Preise, Kaufpreise, Standort.

