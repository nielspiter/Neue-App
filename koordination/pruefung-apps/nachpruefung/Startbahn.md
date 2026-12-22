# Startbahn (Avinota): Nachprüfung
**Lauf 1, 22.12.** · Zweig `claude/flugtracker-leitbild` @ 0750d8787 · Pfade ab `Apps/Startbahn/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50965197709: grün, Commit 7f912958f (Prüf-Zweig), 33 Tests. App-Quelltext identisch mit dem Endstand (Unterschied nur `scripts/aktive_apps.txt`), danach keine Änderung.

Ergebnis: 5 bestanden, 0 durchgefallen, 2 offen (Inhaber). Die schweren Fehler liegen außerhalb der P-Liste (N1 bis N3).

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Beispiele | bestanden | kein automatisches Anlegen `Sources/Views/RootView.swift:74-81`; nicht mitgezählt in Gratis-Grenze `Sources/FlightData.swift:39-46`, Logbuch `:92`, CSV `:111`, Rechte `Views/RightsView.swift:15`, Erinnerungen `StartbahnApp.swift:107`; Entfernen `Views/ProfileView.swift:73`. Tests prüfen 3 frei/4. gesperrt und leere Werte echt (Rechte-Filter ohne Test) |
| P2 erfundene Flüge | bestanden | keine Suche mehr; `Sources/FlightDraft.swift:39-52` lässt Zeiten leer, `:89` sperrt Speichern; Bordkarte `Views/AddFlightView.swift:84-91`. Test prüft leere Felder |
| P3 echte Flugdaten | offen (Inhaber) | kein Netzaufruf; Texte sagen es offen (`sheet.out.1`, `STORE.md:39`) |
| P4 Erinnerungen | bestanden | Speichern → `RootView.swift:35,83-86` → `StartbahnApp.swift:84-95` fragt und plant; Ablehnung sichtbar `Views/FlightsView.swift:21,81-93`. Test würde fehlendes Fragen oder Planen bemerken. Inhalt kann veralten, siehe N5 |
| P5 Mehrstrecken | bestanden | `FlightDraft.swift:71-73`, `AddFlightView.swift:188-207`; Test VIE–FRA–JFK mit Ortszeiten. Die Blattfolge selbst ist ohne Test |
| P6 Tabellen | bestanden | 61 + 7.903 = 7.964 Flughäfen, keine Doppelten, alle Zeitzonen gültig (nachgezählt); 163 Airlines; `needsAirline` `Sources/Eu261.swift:98-133`. Suche versagt in 7 Sprachen (N2), Antwort zur Airline bleibt kleben (N4) |
| P7 Push | offen (Inhaber) | erst nach P3 |

Nachgerechnet (Python): PMI–VIE 1.458 km, VIE–LIS 2.305, FRA–JFK 6.189, HAM–PMI 1.659, CDG–RUN 9.369 km; Stufen 250/400/600 € und 3-Stunden-Grenze stimmen. Sprachen: `check_strings.py` ohne Fehler.

## Neue Aufgaben
- **Startbahn-N1** Anspruchsschreiben nennt den falschen Flugtag. `Views/RightsView.swift:233` nutzt `scheduledDeparture.shortDay`; `Sources/L10n.swift` rechnet das in der Zeitzone des iPhones und ohne Jahr. Beispiel: Abflug JFK 14.12. 18:40 ist in Wien 15.12. 00:40, das Schreiben sagt „Di., 15. Dez.“. Gleicher Fehler in Tafel, „Heute/Morgen“, Detail, Teilen-Text und Rechte-Liste (`FlightsView.swift:156,174,188`, `FlightDetailView.swift:21,147`, `RightsView.swift:73,112`): Uhrzeit in Ortszeit, Tag in iPhone-Zeit. Änderung: `shortDay(in:)` mit der Zeitzone des Abflughafens, im Schreiben mit Jahr. Abnahme: Test mit iPhone-Zone Wien und Abflug JFK 14.12.2026 18:40 → überall 14.12., Schreiben enthält 2026.
- **Startbahn-N2** Flughafensuche kennt nur deutsche Städtenamen. „Vienna“, „Munich“, „Lisbon“, „Prague“, „Geneva“, „Cologne“, „Tokyo“, „Singapore“, „Cape Town“ liefern 0 Treffer; „Rome“ zeigt Bila und Belmullet statt FCO (nachgerechnet mit `Airports.search`). Betrifft 7 von 8 Sprachen. Änderung: Tabelle um englischen und örtlichen Namen ergänzen, alle durchsuchen, Anzeige in App-Sprache oder englisch. Abnahme: Test mit 20 Städten je Sprache, richtiger Flughafen unter den ersten 3.
- **Startbahn-N3** Rechner verspricht Geld bei Annullierung mit kaum späterem Ersatzflug. `Eu261.swift:147-155` prüft nur „unter 14 Tage“. Nach Art. 5 Abs. 1 c entfällt der Anspruch bei 7–13 Tagen Vorlauf, wenn der Ersatz höchstens 2 h früher abfliegt und weniger als 4 h später ankommt, unter 7 Tagen bei höchstens 1 h früher und weniger als 2 h später. ZRH–VIE, 3 Tage vorher, 90 min später ergibt heute 125 €; der alte Test `Tests/StartbahnTests.swift:72-74` schreibt das sogar fest. Änderung: bei Ankunft unter der Grenze nach dem Abflug des Ersatzflugs fragen; bis dahin „hängt davon ab“. Abnahme: Tests 3 Tage/90 min/Abflug gleich → kein Anspruch; Abflug 2 h früher → 125 €; 10 Tage/3 h später → kein Anspruch.
- **Startbahn-N4** Antwort „Airline sitzt in der EU“ überstimmt die bekannte Airline. `Eu261.swift:101` nimmt `airlineInEU` vor der Tabelle, `FlightDraft.apply` (`:101-111`) setzt es beim Ändern der Flugnummer nicht zurück, und die Frage ist dann ausgeblendet (`RightsView.swift:130`). Q9 „Ja“, Nummer auf UA ändern, JFK–FRA 5 h später → 600 € statt kein Anspruch, nicht mehr korrigierbar. Änderung: Tabelle zuerst; bei neuer Airline `airlineInEU = nil`. Abnahme: Test mit genau diesem Ablauf → `.none`.
- **Startbahn-N5** Erinnerung zeigt alte Angaben. `RootView.swift:35` vergleicht nur Kennung, Abflug und Stand; wer Gate, Nummer oder Strecke ändert, bekommt den alten Text bis zum nächsten Start. Änderung: wie bei Paketlotse `ReminderPlanner.plans(...)` selbst vergleichen. Abnahme: Test: Gate „F 27“ eintragen → Vergleichswert ändert sich, Text enthält das Gate.
- **Startbahn-N6** Großbritannien: „Voraussichtlich kein Anspruch“ ist irreführend. Für Abflüge dort gilt eine eigene, fast gleiche Regelung (UK 261); LHR–JFK mit BA und LHR–VIE mit BA zeigen heute „kein Anspruch“. Änderung: bei Beteiligung von GB eigener Text „Nach EU-Recht nicht, britische Regelung prüfen“. Abnahme: Test LHR–JFK, 5 h später → eigener Hinweis statt „kein Anspruch“. Rechtstext vom Inhaber freigeben lassen.


---
# Design neu benotet (blind), Lauf 1

# Startbahn (sichtbarer Name: Avinota) – Design-Blindprüfung, 22.12.2026
Grundlage: 12 Einzelbilder, kein Sammelblatt. Maße in pt sind aus 414 px breiten Bildern abgelesen, also ungefähr. Keine älteren Berichte gelesen.

| Kriterium | Note | Bilddetail |
|---|---|---|
| leicht/modern | 8 | 2-fluege: kühler Grund, dünne große Uhrzeit, nur eine Karte, Listen mit Haarlinien. Abzug: oben fünf Blöcke bis zur Menüleiste ohne Atempause. |
| menschlich statt KI | 7 | Bordkarte mit Abriss (2-fluege, 3-neu) wirkt erdacht. 1-fragebogen (Verlaufs-Flugzeug, drei Haken) und 7-bezahlseite (Symbolkachel mit Verlauf und Schein) sind Baukasten. |
| eigenständig | 7 | Bordkarte und Umstiegsbalken hat keine andere App auf start-1/2. Große dünne Zahl plus Linienliste teilt sie aber mit Preiswacht, Restitu, Monatsrest. |
| Klarheit | 7 | 4-rechte: „500 € offen“ und „Jetzt fordern“ sitzen sofort. 2-fluege: „06=50“ liest sich als Gleichung, „45 min Luft“ bleibt ohne Erklärung. |
| Handwerk | 6 | 8/9: Menü „Rec…“, „Log…“, ungleich große Wörter; „Gate“ rund 25 pt eingerückt über „F 27“. 3-neu: „Weiter“ nur etwa 1,5:1 Kontrast. 7: „du“, sonst „Sie“. |

## Aufgaben nach Wirkung
**Startbahn-D1 – Markenzeichen „Die Startbahn“** (2-fluege, 10-dunkel, 2b-detail). Stört: Die Strichlinie mit Flugzeug steht auf beiden Bildern gleich links und sagt nichts; Restzeit steht nur klein als „in 1 Tag · Morgen · Wien“.
Lösung: Linie wird zur echten Startbahn der letzten 24 Stunden: volle Breite, 28 pt hoch, 12 Mittelstriche (je 2 Stunden, 3 pt stark). Vergangene Striche #142033, kommende #C3CBD8; Flugzeug 24 pt an der echten Stelle, am rechten Ende zwei kurze Schwellenbalken in #2A7D11. Direkt darunter links „noch 21 h 09 min“ (22 pt, halbfett, Beispielwert), rechts „Wien“ (15 pt). Über 24 Stunden steht das Flugzeug am Anfang und der Text lautet „morgen“ bzw. „in 3 Tagen“. In 2b entfällt die Linie zwischen den Zeiten. Dunkel: vergangen #F2F5FA, kommend #465267, grün #8EDB6B.
Abnahme: Zwei Bilder mit 20 und 3 Stunden Rest zeigen das Flugzeug an klar verschiedenen Stellen; „in 1 Tag · Morgen“ ist weg.

**Startbahn-D2 – Uhrzeit lesbar machen** (2-fluege, 2b, 8, 10). Stört: Zwei waagrechte grüne Striche zwischen 06 und 50 sind ein Gleichheitszeichen.
Lösung: Zwei runde Punkte, je 6 pt bei der 64-pt-Zahl (4 pt bei 40 pt), Mittenabstand 20 pt bzw. 13 pt, Farbe #2A7D11, dunkel #8EDB6B, senkrecht mittig zur Ziffernhöhe.
Abnahme: Alle großen Zeiten lesen sich als „06:50“, kein waagrechter Strich mehr.

**Startbahn-D3 – Große Schrift reparieren** (8, 9). Stört: Menüwörter abgeschnitten und verschieden groß; „von Hand“ drückt den Titel in zwei Zeilen; „VIE“ und „FRA“ kleben aneinander.
Lösung: Menüwörter immer 11 pt, alle gleich, keine Kürzung; lange Berührung zeigt sie groß. Bei Bedienungshilfe-Größen: „von Hand“ weg, „Gate“ linksbündig bei 19 pt, Bordkarte senkrecht: „VIE 06:50“, „FRA 08:15“, dann Abriss waagrecht, darunter Sitz und Terminal nebeneinander.
Abnahme: Fünf volle, gleich große Menüwörter; Gate und F 27 auf einer linken Kante; Flughafenkürzel mit mindestens 16 pt Abstand.

**Startbahn-D4 – Startseite entdoppeln** (2-fluege, 10). Stört: „von Hand“ viermal; der Flug 06:50 steht oben, in der Karte und nochmals in der Tafel; „45 min Luft“ ohne Bezug.
Lösung: „von Hand“ hier ganz streichen (Herkunft bleibt in 2b). Tafel heißt „Danach“, beginnt mit 10:05 New York, ohne Zähler. Umstieg: links „Umstieg Frankfurt“, rechts „1 h 50 min“, darunter „45 min Reserve nach 65 min Mindestumstieg“ (15 pt, Zahl #2A7D11); grüner Abschnitt rechtsbündig bis zum Abflug. 32 pt Abstand vor Umstieg und Tafel.
Abnahme: Kein „von Hand“, 06:50 nur einmal, Balken ohne Rückfrage verständlich.

**Startbahn-D5 – Einstieg und Bezahlseite in dieselbe Hand** (1, 7). Stört: Andere Schrift, reinweißer Grund und Knöpfe mit etwa 8 pt Ecken statt Pillenform; Verlaufs-Symbole; drei Textlinks mit je 55 pt Abstand; „du“ statt „Sie“.
Lösung: Titelschrift und Textschrift der Startseite, Grund #F8FAFD, Knopf 56 pt als Pille #2A7D11. In 1 statt Flugzeug und Hakenliste eine Muster-Bordkarte (350 × 118 pt, VIE–FRA, als „Beispiel“ bezeichnet), darunter drei Zeilen ohne Symbole. In 7 Symbolkachel weg, Titel linksbündig; „Wenn Sie Mitteilungen erlauben, erinnern wir Sie …“; Links in einer Zeile, 13 pt, Tippfläche 44 pt.
Abnahme: 1, 2 und 7 nebeneinander zeigen gleiche Schrift, Grund und Knopfform; kein Verlauf, kein „du“.

**Startbahn-D6 – Leere und Eingabe** (2c-leer, 3-neu). Stört: 2c ist unter „Beispiel ansehen“ rund 500 pt leer, vier Zeilen Text stehen vor dem Knopf und der Scan fehlt als Weg; „Weiter“ in 3 ist unlesbar.
Lösung: 2c zeigt eine leere Bordkarte (gestrichelter Rand #C3CBD8, „– – –“ statt Kürzel, 150 pt hoch) auf Bildmitte, ein Satz „Bordkarte scannen, der Rest füllt sich.“, Knopf „Bordkarte scannen“ 56 pt unten, darunter „Von Hand eintragen“. 3: gesperrter Knopf Fläche #E1E4ED, Schrift #56637A.
Abnahme: 2c hat Karte in der Mitte und Knopf in Daumennähe; gesperrtes „Weiter“ hat mindestens 4,5:1.
