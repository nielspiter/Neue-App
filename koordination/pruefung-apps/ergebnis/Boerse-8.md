# Boerse (Belego): Ergebnis Runde 8

- Zweig `claude/boerse-leitbild`, letzter App-Stand `d6c20b4a1`. Der Commit danach (`4d0b4f6e2`, Zweigspitze) enthält nur Bilder.
- **Bau und Tests auf dem Endstand:** Lauf 51587940027, grün, 127 Tests, 0 Fehler, Prüfstand `44e19acbd`. Er weicht vom App-Stand nur in `scripts/aktive_apps.txt` und der Mac-Sorte ab (`macos-26-intel`). Kern-Tests liefen nicht, der Kern ist unverändert.
- **Fotos auf dem Endstand:** Lauf 51588143954, alle 57 (vorher 53), Stand `44e19acbd`. In `docs/screenshots/Boerse-*`.
- **Zwei Runden statt einer.** Runde 1 (CI 51556887665, grün, 127 Tests; Fotos 51558860111; Prüfstand `a710e7917`) zeigte noch Mängel, siehe unten. Davor habe ich zwei eigene, noch wartende Läufe (51555053328, 51555204376) wegen eines Nachtrags abgebrochen.

Pfade ab `Apps/Boerse/Sources/`, V = `Views/`. Tests in `Tests/WirkungTests.swift`, neu die Klasse `RundeAchtTests`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| C1 | umgesetzt | Der Leser gibt je Wert die Zeilennummern mit (`DokumentLeser.swift:48`, `fundstelle`); der Marker nutzt nur sie (V`ErfassenView.swift:817`). Bei Summen sind alle Zeilen markiert, Errechnetes hat keine. Bei PDFs mit eigenem Text gilt eine Stelle nur, wenn die Texterkennung der Seite denselben Wert nennt. Auch das Blatt zu gespeicherten Belegen folgt dem Leser (V`BelegBlatt.swift:66`). Tests: Briefdatum/Schlusstag/Valuta, Gebühren- und Steuersumme, gleicher Betrag in mehreren Zeilen, PDF. Fotos 4b-pruefen-datum, 4b-pruefen-summe | Nur mit gezeichneten Belegen und Mustertexten geprüft |
| C2 | umgesetzt | `docs/belego/privacy.html` (de, en), Löschfrage in der App (8 Sprachen), `STORE.md`: Der Zähler im Schlüsselbund bleibt auch nach dem Löschen der App | Belego legt keine Gerätekennung an (sie entsteht im Kern erst beim KI-Aufruf). So steht es auf der Seite, statt eine zu nennen |
| C3 | umgesetzt | Geldfelder mit zwei Stellen; unveränderter Text wird nicht neu gelesen; beim Antippen verschwinden die Tausenderzeichen. Schreiben App und Tastatur verschieden, fragt die App bei Stück und Kurs „Welche Zahl ist gemeint?“ und sperrt das Speichern (`Eingabe.swift:36`). Tests mit 11 App-Sprachen/Ländern × 5 Regionen | Die Nachfrage ist auf keinem Foto. TER-Felder fragen nicht nach |
| C4 | umgesetzt | Kennung der Buchung im Schritt, V`PositionView.swift:286`; Test mit zwei gleichen Käufen am selben Tag | – |
| C5 | umgesetzt | Ganze Zeile 44 hoch antippbar (V`PruefBlatt.swift:216`), Menüs 44 | Am Gerät nicht getippt |
| C6 | umgesetzt | iCloud-Sicherung, technischer Merker, Test-Erinnerung und alte Sicherungen genannt; „nur auf diesem iPhone“ ist weg. Die zwei Merker der Bewertungsfrage werden mitgelöscht | Der Kern hält den Zähler der Erfolgsmomente bis zum nächsten Start im Speicher |
| C7 | umgesetzt | `PrivacyInfo.xcprivacy` mit C617.1, Test liest die Datei aus der App; Abschnitt „App-Datenschutz“ in `STORE.md` | Foto und Device ID sind nicht eingetragen, weil in Belego beides das iPhone nicht verlässt. `STORE.md` sagt, wann sie dazugehören |
| C8 | umgesetzt | Leer = 0; Unlesbares farbig mit „Es gilt weiter …“ (V`ProfilView.swift:252`) | Kein Foto davon |
| C9 | umgesetzt | Geprüft und gebucht wird nur, was zur gewählten Art gehört; Quellensteuer eines Verkaufs ist sichtbar; alte Buchungen behalten jede Angabe | – |
| Datum | umgesetzt | Leer statt heute, beim Lesen und von Hand, sperrt das Speichern. Mehrere Tage ohne klare Beschriftung: Rückfrage | Ist bei Handeingabe Pflicht („wählen“) |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | Band in V`BelegAusschnitt.swift:77,110`; Fotos 4b-pruefen, -kurs, -summe, -dunkel, 9-en, 11-pruefen; Test auf Lücken. Rechenzeile auf 11-pruefen sichtbar | Kleines iPhone: Blätter 24 statt 32 schmaler, sonst bricht der Name dreizeilig um. Dunkel: auf dem weißen Papier bleibt der Marker hell. Kein Band zu Feldern unter „Weitere Angaben“. Bewegung nicht angesehen |
| D2 | umgesetzt | Foto 4c; „126,10 € übernehmen“ nur, wenn die Rechnung auf den Cent aufgeht. Datum und Kurs sind auf dem Testbeleg verwischt | „Stimmt so“ bleibt bei gelesenen, aber unsicheren Werten |
| D3 | umgesetzt | Foto 10-pruefen; Ausschnitt 112 hoch, Tippen zeigt den ganzen Beleg (in jeder Größe) | Ganzer Beleg nicht fotografiert. Bei breiten Belegen ist nur das Zeilenende mit dem Wert zu sehen |
| D4 | umgesetzt | Fotos 4d, 4d-von-hand-weitere | Kurswert steht zum Ändern unter „Weitere Angaben“ |
| D5 | umgesetzt | V`DepotView.swift:502`, Fotos 3-depot, dunkel, größte Schrift | Ab der sechsten Position ein gemeinsames Grau |
| Kleinigkeiten | umgesetzt | „+ 5 titres“; ebenso en und es, mit Einzahl | 30.12. ist richtig: Fototag ist der 23.12.; der 24.12. auf 4c war der echte Tag und ist weg |

## Beim Durchsehen der Bilder gefunden und behoben
- Vor der ersten Runde: „as of“, „au“, „stan na“ klein am Zeilenanfang; Schalter in „Ich“ 2 Punkte über der Linie; „1.000€“ bei größter Schrift zu eng; polnischer Satz in der Du-Form; Steuergutschrift ohne Beleg im Bild; Datumszeile konnte als Wertpapiername gelesen werden.
- Nach der ersten Runde: englisches „€   1.50“ mit Lücke; Name auf kleinem iPhone dreizeilig, dadurch Rechenzeile angeschnitten; Depotzeile auf kleinem iPhone und in der Schweiz zweizeilig; Betrag bei größter Schrift nicht unter dem Namen; ungleich hohe Zeilen in „Ich“.
- Bewusst gelassen: „Schließen“ und „Verwerfen“ beim Prüfen (Verwerfen führt zurück zum Erfassen); „Nächsten Beleg erfassen“ neben dem Mittelknopf (Vorgabe aus Runde 7); Inhalt, der am unteren Rand weiterrollt.

## Tests
106 vorher, 127 jetzt, kein Name entfallen. Wegen der neuen Vorgaben angepasst: `testUnreadableNumberBlocksSaving` (Datum ist Pflicht), `testCheckPageShowsFullAmounts…` (Reihenfolge bei Handeingabe, neuer Testbeleg), `testMissingDateMustBeConfirmed` (ergänzt), `testTaxCreditOnASaleIsRead` (Datum kann fehlen).

## Nicht geprüft
Echtes iPhone, Kamera, echte Belege, Tippen mit Region Schweiz, aufgeklappter Kalender, ganzer Beleg mit Zoom, die Rückfrage zur Zahl, VoiceOver, Bewegungen, Kauf, Mitteilung, Löschen samt Neustart. Neue Texte in es, it, pt, nl und die neuen Prüftexte in fr und pl stehen auf keinem Foto; kein Muttersprachler hat sie gelesen.

**Braucht den Inhaber:** Name, Anschrift und E-Mail auf den Webseiten; echte anonymisierte Abrechnungen.
