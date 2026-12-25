# Alternio (Pendelplan): Meisterentwurf „Zwei Häuser“
Bilder `bilder/01…07`, `tafel.png`. Weitere Zustände `quelle/z1` Wechseltag, `z2` dunkel, `z3` Tausch, `z4` Kind (zusammen `quelle/z-zustaende.png`). Neu rechnen und messen: `node quelle/shot.js`. Alle Daten stehen einmal in `quelle/lib.js` (`D`). Inter steht für SF Pro.

## Satz und große Stelle je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Das Licht zeigt, wo die Kinder heute schlafen. | zwei gleich große Häuser |
| 02 | Heute bei dir, morgen zu Jana. | dieser und der nächste Aufenthalt |
| 03 | Ist 19:00 richtig gelesen? | 19:00 |
| 04 | Drei Termine, und bei wem die Kinder dann sind. | Termine stehen an Linien über den Häusern |
| 05 | Der März als fünf Straßen. | die Häuser im Kalender |
| 06 | Klassenfahrt 180 €, Jana gibt dir 72 €. | zwei Häuser, Breite = Anteil |
| 07 | wie 02 | Satz und Häuser |

## Zeichen (überall gleich)
- **Haus = ein ganzer Aufenthalt**, Breite = Nächte (06: Euro). Nie an einer Wochengrenze als neues Haus; im Monat läuft es über den Bildschirmrand weiter und kommt in der nächsten Zeile herein.
- **Fenster = eine Nacht.** Bei Geld keine Fenster. **Licht = heutige Nacht**, sonst ist nichts gelb. Der Ring für heute entfällt (heute = fett und Licht).
- **Schwarzer Kreis um die Zahl = Termin.** Kurzer Strich = Feiertag. Gestrichelt = noch nicht vereinbart. Schwarzer Knopf = die eine Handlung. Zahl am Reiter Plan = offene Anfragen.
- Satteldach Zinnober = du, Pultdach Blau = andere Person. Gleiche Traufe, Firsthöhe, Schornstein und Fenster für beide; niemand wirkt größer oder besser.

## Farben (hell / dunkel), neu zu `Style`
| | Wand oben → unten | Dachkante | Fensterrahmen | Glas oben → unten |
|---|---|---|---|---|
| du | FA6340→EE4A26 / F96542→E9512D | B93312 / A8341A | FFE4DB / FFD6CA | 8C2A12→B53A1B / 5E1B0B→8A2C15 |
| andere | 3D54DC→2B40BF / 5F74F5→4A5FE0 | 1E2E94 / 2F40AE | DCE2FB / D5DCFF | 17226F→2437A8 / 141D5C→26368F |

Licht FFE98F→FFCF3A, Vorhang FFF6D0. Gehweg C9CED9 (1,5) + DDE1E9→EEF0F4 / 3A3E4B + 2A2D38→1A1C24. Alles andere wie `Style`. Schrift auf Blau im Dunkeln wird weiß. `homeATint`/`homeBTint` entfallen im Kalender.

## Maße (pt)
- Rand 20, Titel 36/42 Semibold bei y 62, Kopfknopf Kreis 44, Hauptknopf 54, unterer Abstand 42 (ohne Leiste) oder 14 über der Leiste.
- **Haus:** Dachkante t senkrecht gemessen, 6 Überstand (01: 6), Schatten darunter 1,35 t schwarz 13 %, helle Oberkante 0,22 t weiß 22 %. Schornstein 1,35 t breit, bei du auf 76 %, bei der anderen Person auf 30 % der Breite. Sockel 0,7 t schwarz 12 %.
- **Fenster:** Breite 0,6 der Spalte, Rahmen 0,09 der Breite, Querholz auf 40 % Höhe, Bank 1,28 breit, Spiegelung weiß 10 %. Schein: Kreis 1,15 × Fensterhöhe, an der Hauswand begrenzt; Lichtfleck auf dem Gehweg.
- Lücke zwischen Häusern 12 (01: 18). Fenster gleichmäßig auf der Wand (Innenrand 5), die Tage stehen genau darunter.
| | Wand | Dach | t | Fensterhöhe | Name |
|---|---|---|---|---|---|
| 01 | 236 | 112 | 15 | 104 | 26 |
| 02 | 158 | 70 | 11 | 54 | 22 |
| 04 | 104 | 40, ab 3 Nächten 48 | 9 | 38 | 18 |
| 06 | 118 | 58 | 11 | – | Betrag 36 |
| 07 | 124 | 54 | 10 | 50 | 34 |
- **05:** Zeile 66 + 13 Abstand, Wand 42, Dach 20, Spalte 50,4, ohne Schornstein. Zahl 17; heute gelbes Fenster 30 × 32 mit Zahl. Tage des Nachbarmonats 22 %.
- **04:** Linien 1,8, Textzeilen im Abstand 78, frühester Termin oben; Linie endet mit Punkt 8 auf dem Dach.
- **03:** Fotoausschnitt 282 hoch, läuft oben und unten in Weiß aus; Rahmen 2,5 um die Stelle; Wert 128 Light.
- **07:** Titel 52, Text 40 (Obergrenze `Style.largestType`), Knopf 68/28 fest. Unter den Häusern nur „Heute“, Antippen öffnet die Tagesliste.

## Regeln
- **02 zeigt den laufenden und den nächsten Aufenthalt**, nicht Mo bis So. Sind es zusammen mehr als 14 Nächte (Fenster unter 14 breit): ab heute, höchstens 14, das Haus läuft am Rand weiter. Seitlich wischen blättert um zwei Aufenthalte. Sehr schmales Haus: Anfangsbuchstabe wie bisher.
- **04:** Straße von Beginn des Aufenthalts mit dem ersten Termin bis Ende des Aufenthalts mit dem letzten. Mehr als 3 Termine oder mehr als 14 Nächte: Häuser oben, Termine als Zeilen darunter. Liegt ein langer Titel rechts nicht mehr im Bild, steht er links der Linie. Antippen öffnet `DraftSheet`; dort neu „Nicht eintragen“ (ersetzt den Haken). Ungeprüfte Termine gestrichelte Linie, Hinweis `pendingNote` bleibt.
- **05:** Solange eine Anfrage offen ist, liegt sie mit „Antworten“ fest über der Leiste. Darunter rollen: „Plan ändern“ (2-2-5-5, 16:30), Ferien, Termine, Absprachen, Jahr, Kalenderdatei. Nichts entfällt.
- **06:** Betrag, Daten und Sätze aus StoreKit wie bisher; der Satz zur Erinnerung nur, wenn `Reminders.promise()` ihn erlaubt. Monatlich gewählt: Knopf und Abbuchungssatz mit Monatspreis. 2,50 € pro Monat entfällt bewusst.

## Bewegung
01: Licht wandert alle 0,9 s eine Nacht weiter, auch zu Jana, und kommt zurück. 02: Licht geht beim Öffnen in 0,4 s an. 04: Linien wachsen vom Dach nach oben (0,35 s, je 0,12 s versetzt), dann der Text; beim Übernehmen werden die Kreise schwarz, einmal `Haptics.success`. 06: Häuser schieben sich von 50/50 auf 60/40. „Bewegung reduzieren“: nur einblenden.

## Änderungen im Code
| Datei | Änderung |
|---|---|
| `Style.swift` | Farben oben; `StreetLook`-Werte |
| `Views/House.swift` | `HouseBody` mit Dachkante, Schatten, Sockel, Schornstein; `NightWindow` mit Rahmen, Bank, Vorhang; `GroundLine` wird Gehweg mit Lichtfleck; `WeekStreet` nach Aufenthalten; `LitNight.day` gibt immer `today` |
| `Views/TodayView.swift` | Datum, Ort und Anfrage-Zeile entfallen auf dem ersten Bild (Ort steht im Tagesblatt), Knopf fest über der Leiste, Termine rollen darunter |
| `Views/RootView.swift` | Zahl am Reiter Plan = `store.pendingSwaps.count` |
| `Views/PlanScreen.swift`, `MonthGrid` | Häuser je Woche statt zarter Kacheln und Keile; Anfrage fest unten |
| `Views/DocumentReviewView.swift` | `ValueQuestion` mit Fotoausschnitt, `overview` als 04. `smallPrint`: Fehlerhinweis bleibt sichtbar, Datenschutzsatz und „Neues Foto“ hinter Antippen des Fotos |
| `Views/PlusView.swift` | Seite 06, Tarife als Zeilen |
| `Views/WelcomeView.swift` | `SampleStreet` 2 + 2 Nächte, Text „Das Licht brennt dort, wo die Kinder heute schlafen.“ |
| `Resources/demo-scan.jpg` | ersetzen durch `quelle/brief.jpg` (Knick, verwischte 19), damit die Rückfrage zum Foto passt |

**Neu zu bauen:** Der Ausschnitt in 03 braucht die Stelle im Foto. Die Auswertung liefert sie nicht; sie wird auf dem iPhone mit `VNRecognizeTextRequest` gesucht (im Repo schon in `PhotoCore/Capture/Redaction.swift`). Nicht gefunden: ganzer Brief ohne Rahmen, darunter das Zitat wie heute.
**Neue Texte (8 Sprachen):** „Heute Abend zu %@.“ (vor 12 Uhr Übergabe: „Heute zu %@.“), „Bis %@ sind %@ bei dir.“, „Drei Termine aus dem Brief“ (Mehrzahl), „Vom Foto gelesen, Fehler sind möglich.“, „Zum Ändern antippen.“, „In den Plan übernehmen“, „Antworten“, „%@ möchte %@“, „Ab %@ gilt der Plan wie bisher.“, „%@ gibt dir“, „Dazu Fotos von Briefen …“, „mit %@ Gratis-Tagen“.

## Befunde aus `geraet4.md`
1. **Wechseltag:** Licht, fette Zahl und Titel meinen jetzt dieselbe Nacht (z1): Mittwoch, bei Jana. Wo die Kinder bis 16:30 sind, sagt der Satz darunter. Das geteilte Fenster entfällt, weil Licht nur noch eine Bedeutung hat.
2. **Kinder (z4):** Allergie groß, Haus als schmale Zeile, Kontakte zweizeilig, Knöpfe 14 über der Leiste.
3. **Tausch (z3):** Häuser des Aufenthalts, der 20. gestrichelt, Folge in einem Satz.
4. Legende „16 Nächte“ mit Einheit. Haus-Symbol in der Terminliste entfällt. `FooterPage` überall, nichts angeschnitten.
5. Beim Bau: französische Apostrophe vereinheitlichen (’), im Assistenten „Zurück“ als runder Pfeil statt „Namen“, Demo-Schild in `soft`/`ink` statt Orange.
