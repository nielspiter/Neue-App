# Boerse (Belego): Nachprüfung
**Lauf 1, 22.12.** · Zweig `claude/boerse-leitbild` @ bd773082c · Pfade ab `Apps/Boerse/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50960770748: grün, Commit 42dd24716 (Prüf-Zweig), 44 Tests. App-Quelltext identisch mit dem Endstand (Unterschied nur `scripts/aktive_apps.txt`), danach keine Änderung.

Ergebnis: 4 bestanden, 3 durchgefallen, 1 offen (Inhaber).

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 echte Belege | offen (Inhaber) | alle Lesetests mit erfundenen Mustern |
| P2 Bestand aus Buchungen | **durchgefallen** | Neurechnen, Löschen, Dublette gehen (`Sources/Models.swift:230-313`), die drei Abnahme-Tests prüfen echt. Aber: `Rechner.zeitlich` (`Sources/Rechner.swift:503-508`) sortiert nach Uhrzeit, obwohl der Kommentar „am selben Tag Kauf zuerst“ zusagt. Belege tragen 12:00 (`DokumentLeser.swift:452`), Handeingaben die aktuelle Uhrzeit (`Views/ErfassenView.swift:369`). Kauf 10 Stück von Hand um 18 Uhr + Verkauf 10 per Beleg am selben Tag → Bestand 10 statt 0 (nachgerechnet), ohne Warnung. Außerdem wirkt beim Korrigieren weder Name noch Art auf die Position (`Models.swift:293-302`), obwohl beide Felder angeboten werden |
| P3 Kosten ehrlich | bestanden | `Rechner.swift:137-140`, `Views/AuswertungView.swift:124-154` („unbekannt“/„mindestens“ statt 0,00 €), TER-Frage `ErfassenView.swift:94-108,319-328`, Land nur Aktie/Anleihe `Models.swift:319-324` |
| P4 Fremdwährung | **durchgefallen** | Kurs, Kurswert, Brutto, Quellensteuer werden umgerechnet. Gebühren (`DokumentLeser.swift:296-299`, Summe `:553-565`) und einbehaltene Steuern (`:301-303`) lesen die Zahl ohne Währung: „Provision USD 10,00“ wird zu 10,00 €, mit grünem Haken und ohne Rückfrage (`ErfassenView.swift:435-454` markiert nur den Betrag). Genau das ursprüngliche Problem; der Kommentar `:264-265` „nie ein Dollar-Betrag als Euro“ stimmt nicht. Kein Test mit USD-Gebühr |
| P5 Datum, Art, Auszug | bestanden | `ErfassenView.swift:438-439,687,729-743`; Auszug `DokumentLeser.swift:358-363`, `ErfassenView.swift:262-265`. Tests prüfen Sperre und Erkennung |
| P6 gemeinsam veranlagt | bestanden | Schalter `Views/ProfilView.swift:49-56` → `Rechner.swift:64-68` → Anzeige `Views/DepotView.swift:341-348`: 2.000 €. Wer schon vor dem Update umgeschaltet hatte, bleibt bei 1.000 € |
| P7 Export, Beispiel | bestanden | `Rechner.swift:569-586` (0,5873 bleibt), ohne Beispiele `ProfilView.swift:195`; Hinweis und Entfernen `DepotView.swift:31,95-109`, `DemoDaten.swift:67-71` |
| P8 Zusagen, Sperre | **durchgefallen** | Sperre über dem Vollbild ist gebaut und echt getestet (`Sources/AppSperre.swift:67-79`), Vorjahresmuster gebaut (`Views/AusschuettungenView.swift:19-52`). Nicht erfüllt ist „jede Zusage hat Datei:Zeile“: `STORE.md:37` „Jede Zahl zeigt, aus welchem Beleg sie stammt“ (8 Sprachen); die Herkunft wird nirgends je Zahl gezeigt, nur als Anzahl (`ProfilView.swift:224`). `STORE.md:27` „Depot in einem Satz“ und „ruhige Balken“ gibt es auch nicht mehr. Dazu widerlegt das neue Teilen eine Datenschutz-Zusage (N1) |

Nachgerechnet (Python): Verkauf vor Kauf erfasst → 6 Stück/600 €; 25 USD bei EUR/USD 1,25 → 20 €, Quellensteuer 3 €. Sprachen: `check_strings.py` ohne Fehler.

## Neue Aufgaben
- **Boerse-N1** Geteilte Belege bleiben vollständig auf dem iPhone liegen, durch den Umbau neu. `project.yml` meldet PDF/Bilder mit `LSSupportsOpeningDocumentsInPlace: false` an; iOS legt dafür eine Kopie im Eingangsordner der App ab, die die App selbst löschen muss. Im ganzen Quelltext gibt es kein `removeItem`. Die App sagt aber „Name, Adresse und IBAN werden nicht gespeichert“ (`capture.tip3`), und „Daten löschen“ (`ProfilView.swift:213-218`) räumt weder Kopien noch die Export-Datei weg. Änderung: Datei nach dem Lesen, bei Abbruch und ohne freien Zugang löschen; beim Start und bei „Daten löschen“ den Eingangsordner und `Belego.csv` leeren. Abnahme: Test: Datei in den Eingangsordner legen, lesen bzw. abbrechen → Ordner leer; Daten löschen → Ordner und Export leer.
- **Boerse-N2** (zu P2) Reihenfolge am selben Tag. Änderung: in `Rechner.zeitlich` nach Kalendertag sortieren, dann Kauf, Kapitalmaßnahme, Verkauf; Uhrzeit nur, wenn der Nutzer sie ausdrücklich gesetzt hat. Bleibt ein Verkauf größer als der Bestand, sichtbar warnen. Abnahme: Test Kauf 18:00 + Verkauf 12:00 am selben Tag → Bestand 0 und Verkauf mit Ergebnis; Verkauf 10 bei Bestand 4 → Hinweis.
- **Boerse-N3** (zu P4) Gebühren und Steuern in fremder Währung. Änderung: `summe` und die drei Steuerfelder über `Betrag` und `inHeim` führen; ohne Kurs leer lassen und als „bitte prüfen“ sperren. Steht „Ausmachender Betrag“ in Euro auf dem Beleg, Umrechnung dagegen prüfen (ein Druck „USD/EUR 1,0850“ ergibt sonst 27,13 € statt 23,04 €). Abnahme: Tests „Provision USD 10,00“ bei Kurs 1,25 → 8,00 €; ohne Kurs → leer, Speichern gesperrt; vertauschtes Paar → Rückfrage.
- **Boerse-N4** (zu P2) Falsch gelesener Name ist nicht korrigierbar. `rechneNeu` nimmt immer Name und Art der vorhandenen Position. Änderung: in `Verbuchung.aendere` geänderten Namen und geänderte Art in die Position übernehmen; Namensfeld in `PositionAngabenView`. Abnahme: Test: Name und Art einer Buchung ändern → Position zeigt beides.
- **Boerse-N5** (zu P8) Store-Texte angleichen: Zusage zur Herkunft jeder Zahl streichen oder „aus Beleg/von Hand“ je Buchung anzeigen; „in einem Satz“ und „Balken“ durch das heutige Aussehen ersetzen, 8 Sprachen und VORSTELLUNG.md. Abnahme: Liste jeder Zusage mit Datei:Zeile.
- **Boerse-N6** Jahressäulen mischen Brutto und Netto. Erhaltene Säulen sind netto (`AusschuettungenView.swift:45`), die gestrichelten Vorjahreswerte brutto (`Rechner.swift:348`): Bei 26 % Abzug wirkt dieselbe Zahlung rund 36 % höher. Zudem hat die Annahme keinen Betrag und ist für VoiceOver verborgen (`:231`). Änderung: Vorjahr ebenfalls netto; Beträge der möglichen Zahlungen als Zeile nennen. Abnahme: Test: gleiche Gutschrift in beiden Jahren → gleiche Säulenhöhe; VoiceOver liest die möglichen Monate.


---
# Design neu benotet (blind), Lauf 1

# Boerse (Belego) – Design-Blindprüfung
Gesehen: alle 14 Bilder. `3-depot-oesterreich` ist bytegleich mit `3-depot`, belegt also nichts Eigenes.

| Note | Punkte | Bilddetail |
|---|---|---|
| leicht/modern | 8 | `3-depot`: weißer Grund, dünne große Summe, ein einziger Farbbalken statt Kuchen. Abzug: `1-begruessung`, `8-bezahlseite` auf Grau #F2F2F7 wirken wie eine andere App |
| menschlich statt KI | 7 | `6-wissen` rechnet mit der eigenen Abrechnung („630,50 € + 1,50 € = 632,00 €“), das ist erdacht, nicht erzeugt. Abzug: `1-begruessung` ist Baukasten (Symbol mit Verlauf, drei Häkchen) |
| eigenständig | 7 | Markierte Zeile „Kurswert 2.960,50 €“ in `2-startplan` ist ein eigenes Bild, kommt danach aber nie wieder. Zahl + Balken + Liste ähnelt Handfest und Monatsrest |
| Klarheit | 8 | `2c-leer`: ein Satz, ein Knopf „Abrechnung erfassen“. Abzug: `4-erfassen` hat drei Wege, der Hauptknopf klebt 330 pt unter den anderen |
| Handwerk | 7 | `7-ich`: Titel links bei 20 pt, Inhalt bei 36 pt; „Freistellungs-/auftrag“ umbrochen. `3-depot-dunkel`: letzte zwei Balkenteile fast schwarz |

## Aufgaben nach Wirkung
**Boerse-D1 Markenzeichen „Belegzeile“** (`3-depot`, `5-ausschuettungen`, `6-wissen`)
- Stört: Die stärkste Idee, die markierte Zeile im Papier, endet nach dem Einstieg.
- Lösung: Tipp auf jede Euro-Zahl öffnet von unten den Ausschnitt der echten Abrechnung (Höhe 220 pt, Grund #FFFFFF, Rand 1 pt #D5E0E4); genau diese Zeile liegt in der Marke (Füllung #DDEFF6, Rand 1,5 pt #02596D, Ecken 8 pt), übrige Zeilen auf 35 % Deckkraft. Darunter eine Zeile „Kauf vom 17.11.2026“. Im Depot trägt die Summe als Hinweis dieselbe Marke als 3 pt starken Strich #9CCBDA darunter. Von Hand Erfasstes: „Von Ihnen eingetragen“, nie ein nachgemachter Beleg.
- Abnahme: Neues Bild `3b-belegzeile` zeigt Depotzahl und dieselbe Zahl markiert im Beleg.
**Boerse-D2 Einstieg zeigt das Produkt** (`1-begruessung`, `1-fragebogen-land`)
- Stört: Baukasten-Symbol mit Verlauf nach Weinrot (Farbe kommt sonst nicht vor), andere Schrift als im Rest, grauer Grund, halber Schirm leer.
- Lösung: Grund #FFFFFF, Titel in der Schrift von „Depot“, 32 pt. Symbol und drei Häkchen entfallen; dafür das Papier aus `2-startplan` (Breite 350 pt, Höhe 300 pt) mit der Marke „Kurswert“, darunter ein Satz 17 pt „Foto rein, Belego erklärt jede Zeile.“ Länder als Zeilen 56 pt mit Trennlinie #E3EAED statt weißer Pillen.
- Abnahme: Kein Weinrot, kein Grau, `1` und `2` nebeneinander sehen aus wie eine App.
**Boerse-D3 Bezahlseite öffnen** (`8-bezahlseite`, `…-groesste-schrift`)
- Stört: Fester Fuß füllt 260 von 670 pt und schneidet den Hinweis „Wenn du Mitteilungen erlaubst“ mitten durch; dort „du“, sonst überall „Sie“.
- Lösung: Fest bleiben nur Knopf (56 pt) und eine Preiszeile 13 pt. Kleingedrucktes rollt mit; Wiederherstellen · Bedingungen · Datenschutz in eine Zeile. „erinnern wir Sie“. Grund #FFFFFF. Bei größter Schrift Unterzeile höchstens 28 pt, damit der Jahrespreis ohne Rollen sichtbar ist.
- Abnahme: Fuß höchstens 130 pt, keine halbe Textzeile, kein „dich“.
**Boerse-D4 Erfassen als eine Fläche** (`4-erfassen`)
- Stört: Zwischen Zeile „Von Hand eingeben“ und Knopf liegt tote Fläche; kein Bild davon, was gesucht ist.
- Lösung: Oben Papierfläche 350 × 260 pt (#F0F6F9, Ecken 20 pt), ganz antippbar, „Abrechnung hierher“ 20 pt; direkt darunter Hauptknopf 56 pt, dann die zwei Zeilen. „Noch 3 kostenlos“ 13 pt unter den Knopf.
- Abnahme: Alle Wege in den oberen zwei Dritteln, Abstand zwischen ihnen höchstens 24 pt.
**Boerse-D5 „Ich“ ausrichten** (`7-ich`, `7-ich-franzoesisch`)
- Lösung: Alles auf linken Rand 20 pt; Hellgrau (etwa #9A9A9F) wird #5B6B73; die Beträge „1.000 €“ und „0 €“ einzeilig neben „Freistellungsauftrag“ (Symbole links entfallen, das gibt 40 pt Breite). „16 Belege“ und „16 Buchungen“: Buchungen weglassen.
- Abnahme: Titel, Überschriften und Zeilen an einer Kante, kein getrenntes Wort auf Deutsch.
**Boerse-D6 Balken im Dunkeln** (`3-depot-dunkel`): Teile 4 und 5 auf #7FA9B8 und #B9D3DC. Abnahme: alle fünf Teile und Punkte auf einen Blick unterscheidbar.
