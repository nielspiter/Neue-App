# Paketlotse (Pakuno): Nachprüfung
**Lauf 1, 22.12.** · Zweig `claude/paket-leitbild` @ 09088d2fe · Pfade ab `Apps/Paketlotse/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50928072617: grün, Commit 40854eb47 (Prüf-Zweig), 18 Tests. App-Quelltext identisch mit dem Endstand (Unterschied nur `scripts/aktive_apps.txt`), danach keine Änderung.

Ergebnis: 5 bestanden, 1 durchgefallen, 2 offen (Inhaber).

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Erinnerungen | bestanden | erst fragen, dann planen `Sources/PaketlotseApp.swift:91-95`, gerufen in `Views/AddShipmentView.swift:159` und `Views/ReturnsView.swift:221`; jede Änderung `Views/RootView.swift:56`. Tests prüfen genau 1 `paket.ret.` und Änderung durch Termin, Name, Betrag, Code. Kurze Fristen siehe N3 |
| P2 Telefonnummern | bestanden | `Sources/Carriers.swift:121-132`, Scanner `AddShipmentView.swift:225-236`; in Python: „Tel. 0171 2345678“ → nicht sicher, nicht übernommen. Test wäre bei altem Verhalten rot |
| P3 Formate | offen (Inhaber) | Hermes H+19, Amazon DE+10, GLS 8 Zeichen als Rückfrage: `Carriers.swift:85-86,103-106`, Tests da. Abnahme verlangt je 1 echtes Etikett, keines vorhanden |
| P4 Webadressen | **durchgefallen** | 12 Adressen `Carriers.swift:29-64` unverändert ungeprüft, keine der 12 verlangten Bildschirmfotos. Neu nur: Nummer in der Zwischenablage `Views/ShipmentDetailView.swift:32`. Test prüft nur, dass die Nummer im Text der Adresse steht: bei toter Seite grün. Von hier nicht prüfbar (Netz sperrt die Seiten) |
| P5 automatische Abfrage | offen (Inhaber) | kein Netzaufruf, keine Stelle schreibt `source: .carrier` |
| P6 Bezahlseite | bestanden | `Sources/Recipe.swift` `freeValue: "✓"` bei Erinnerungen und Werbefreiheit, Test da |
| P7 Überfällig | bestanden | `Sources/Models.swift:236-247`, `Views/ShipmentsView.swift:31`. Neuer Fehler dadurch: N2 |
| P8 Kamera | bestanden | `AddShipmentView.swift:61-65,84-88,166-176`: Dialog, dann Scanner, bei Ablehnung Weg in die Einstellungen. Ohne Test, Dialog nur am iPhone sichtbar |

Sprachen: `check_strings.py` ohne Fehler, 8 Sprachen vollständig.

## Neue Aufgaben
- **Paketlotse-N1** Einfügen und Antippen verstümmeln Nummern mit Leerzeichen, wie sie auf Etiketten stehen. `Carriers.candidates` (`Carriers.swift:142-153`) verbindet nur Ziffernblöcke; `take` (`AddShipmentView.swift:145-151`) nimmt dann still den Rest. Nachgerechnet: „1Z 999 AA1 01 2345 6784“ → `AA10123456784`; „RR 123 456 785 DE“ → `RR123456785` (Land fehlt); „Lieferung am 21.12.2026 0034 0434 1612 3456 7890“ → Datum klebt an der Nummer. Änderung: zuerst bekannte Muster mit erlaubten Leerzeichen im ganzen Text suchen (UPS, Weltpost, 3S, JJD, 00340434), Datumsangaben vorher entfernen; ohne Muster den ganzen Text ins Feld statt eines Bruchstücks. Abnahme: Test mit diesen drei Texten → vollständige Nummer und richtiger Dienst.
- **Paketlotse-N2** „In Zustellung“ mit gestrigem Termin steht unter „Überfällig“. `Models.swift:240-245` prüft den Termin vor dem Stand; der Test `testYesterdayIsOverdueNotToday` schreibt das fest. Wer heute „In Zustellung“ einträgt, liest oben „heute nichts“. Änderung: `outForDelivery` mit Eintrag von heute vor der Terminprüfung → `.today`; älterer Eintrag bleibt überfällig. Abnahme: Test Termin gestern + heute „In Zustellung“ → `.today`; Eintrag von gestern → `.overdue`.
- **Paketlotse-N3** Bei kurzer Frist kommt gar keine Erinnerung, obwohl der Text sie zusagt (`pickup.footer` „Einen Tag vor der Frist erinnert dich die App“). Abholfrist morgen, nach 9 Uhr eingetragen, oder Rücksendefrist in 1–2 Tagen: Zeitpunkt vergangen (`PaketlotseApp.swift:130,139`), Kern verwirft still. Änderung: Ersatztermin: nächster sinnvoller Zeitpunkt bis zum Fristtag (z. B. Fristtag 9 Uhr) mit passendem Text; sonst Hinweis im Formular. Abnahme: Test Frist morgen, jetzt 15 Uhr → 1 Plan in der Zukunft.
- **Paketlotse-N4** Adressen wirklich prüfen (Rest von P4). Änderung: alle 12 im Simulator öffnen, Status und Foto festhalten; wo die Nummer nicht übernommen wird, Startseite der Verfolgung + Hinweis „Nummer liegt in der Zwischenablage“. Abnahme: Tabelle mit 12 Zeilen und Fotos. Echte Nummern vom Inhaber helfen.
- **Paketlotse-N5** Rücksendebetrag geht möglicherweise verloren. `ReturnsView.swift:159` nutzt ein Zahlenfeld mit `format:`; solche Felder übernehmen den Wert üblicherweise erst beim Verlassen, der Ziffernblock hat keine Eingabetaste, „Speichern“ liegt in der Leiste. Verdacht, nicht bewiesen. Änderung: Textfeld mit eigener Umwandlung wie in Preiswacht. Abnahme: Oberflächentest „49,95“ tippen und sofort Speichern → 49,95 € in der Summe.
- **Paketlotse-N6** Texte: `STORE.md` heißt in allen Sprachen noch „Paketlotse“ statt Pakuno; in der App kündigt `sheet.out.2` eine „Automatische Abfrage (kommt später …)“ an, die es nicht gibt. Änderung: Namen tauschen, Ankündigung streichen. Abnahme: kein „Paketlotse“ in Store-Texten, keine Zusage ohne Code.


---
# Design neu benotet (blind), Lauf 1

# Paketlotse (Pakuno) – Design-Blindprüfung
Gesehen: alle 11 Bilder.

| Note | Punkte | Bilddetail |
|---|---|---|
| leicht/modern | 7 | `2-sendungen`: weiß, feine Linien, aber fünf Blöcke übereinander (Heute, Abholen, Woche, Unterwegs, Leiste). `5-ich` und `10-hinzufuegen` fallen in Grau zurück |
| menschlich statt KI | 7 | „Zeigen, scannen, mitnehmen.“ in `3-abholen` klingt nach Mensch; „Heute 1, abholen 1.“ und „1 Sendungen warten auf dich“ klingen nach Maschine |
| eigenständig | 7 | Abholkarte mit abgetrenntem Fristfeld „6 Tage“ und das kräftige Pink bleiben hängen; der Rest ist eine normale Liste |
| Klarheit | 8 | Code 482 913 und Frist sind sofort da. Abzug: `4-ruecksendungen` hat keinen Titel, nur zwei Geldbeträge |
| Handwerk | 5 | `10-hinzufuegen`: Titel „Sendung hin…“ abgeschnitten; Woche zeigt „Lauf…“, „Buc…“, „Lade…“; „Packstation · Packstation 127“; „✓ —“ beim Hemd; Englisch mit „Dienstag, 22. Dezember“ und „Di Mi Do“ |

## Aufgaben nach Wirkung
**Paketlotse-D1 Markenzeichen „Abholschein“** (`3-abholen`)
- Stört: Der wichtigste Schirm wiederholt nur die kleine Karte der Startseite; darunter ist mehr als die Hälfte leer, der Code hat nur etwa 30 pt.
- Lösung: Ein Schein über 362 × 400 pt, Grund #FFFFFF, Rand 1 pt #D9DEE5, Ecken 24 pt. Oben Ort 17 pt, Mitte Code „482 913“ 72 pt halbfett #111318 (einzeilig, passt sich an). Darunter gelochte Abrisskante (Punkte 4 pt, Abstand 8 pt, links und rechts Halbkreis 20 pt) und der Abschnitt „Noch 6 Tage · bis Mo. 28. Dez.“ Knopf „Abgeholt“ 56 pt darunter: Der Abschnitt reißt ab und fällt aus dem Bild (0,5 s, mit Tastgefühl). Bildschirm wird beim Öffnen hell. Strichcode nur, wenn die Sendung wirklich einen hat.
- Abnahme: Code aus 1 m lesbar, Lochkante sichtbar, Schein füllt den Schirm bis zum Knopf.
**Paketlotse-D2 Wochenstreifen ohne Wortstümpfe** (`2-sendungen`, `7`, `8`)
- Stört: Drei von drei Einträgen abgeschnitten; vier leere Spalten; Inhalt steht direkt darunter noch einmal.
- Lösung: Streifen 64 pt hoch ohne Rahmen: Tag 13 pt, Datum 17 pt, darunter je Sendung ein Paketwürfel 12 pt (heute #C21F6E, später #F3A9CB). Tipp auf den Tag springt zur Zeile. Streifen direkt unter den Titel, die Liste wird „Heute“, „Abholen“, „Unterwegs“.
- Abnahme: Keine Auslassungspunkte, „Unterwegs“ mit beiden Sendungen ganz sichtbar.
**Paketlotse-D3 Sätze statt Zähler** (`2`, `3`, `8`)
- Lösung: Titel „Laufschuhe kommen heute.“, zweite Zeile 17 pt #4B5563 „Eine Jacke wartet noch 6 Tage.“ Ab zwei: „Heute kommen 2 Pakete.“ In `3` „Eine Sendung wartet auf dich“. „Packstation 127“ nur einmal. Datum und Wochentage folgen der App-Sprache.
- Abnahme: Nirgends „1 Sendungen“, kein deutscher Wochentag im englischen Bild.
**Paketlotse-D4 Hinzufügen** (`10-hinzufuegen`)
- Stört: Titel abgeschnitten, graue leere Fläche, Hinweis „Scannen geht auf diesem Gerät nicht“ als erstes Erlebnis.
- Lösung: Grund #FFFFFF; oben nur „Abbrechen“, Titel darunter groß „Neue Sendung“ 32 pt. Feld 64 pt mit Nummer 22 pt; darunter Knopf „Einfügen“ 56 pt #C21F6E, nach Eingabe „Speichern“. Scan-Hinweis entfällt, wenn keine Kamera da ist.
- Abnahme: Ganzer Titel, ein farbiger Hauptknopf, kein Grau.
**Paketlotse-D5 Retouren** (`4-ruecksendungen`, `9`)
- Stört: Kein Titel; je Ware drei Mini-Spalten 11 pt, die die Zeile darüber wiederholen; „✓ —“ ist sinnlos.
- Lösung: Titel „Retouren“ 32 pt. „34,95 € kommen noch“ 28 pt, „49,95 € noch zurückschicken“ 17 pt. Je Ware statt Spalten eine Linie mit drei Punkten 8 pt (zurück, unterwegs, Geld), nur der nächste Schritt ist beschriftet (15 pt). Unbekannte Daten weglassen.
- Abnahme: Kein Strich als Platzhalter, je Ware genau ein Datum.
**Paketlotse-D6 Bezahlseite** (`6`, `…-groesste-schrift`): Symbol ohne Verlauf und Leuchten, flach #C21F6E, 56 pt. Fuß höchstens 130 pt (heute 280): Kleingedrucktes rollt mit, drei Verweise in eine Zeile. Bei größter Schrift Unterzeile höchstens 28 pt. Abnahme: „Heute“ ist nicht angeschnitten, kein einzelner Punkt auf eigener Zeile.
