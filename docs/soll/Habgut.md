# Soll-Konzept (Vorab-Fassung, Bauvorgabe): Habgut

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Habgut“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 28. Gruppe der Messlatte: B5.

**Was diese Datei ist:** die Vorgabe, nach der der App-Strang baut. Sobald der Code im Zweig liegt, wird sie nach
`Apps/Habgut/SOLL.md` übernommen und dort bewertet. Stand ist deshalb überall „offen (noch nicht bewertet)“.

**Datenlage:** gut belegt, was Versicherer verlangen (Stiftung Warentest, Verbraucherzentrale) und was an Sortly
ärgert. Lücke: Die vielen neuen KI-Inventar-Apps und die deutschen Inventar-Apps wurden nur als Suchtreffer
gesehen, keine geöffnet.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Habgut.md` (14 Apps, 17 Funktionen). Das Soll deckt 9 von 10
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Beliebte Inventar-Apps gibt es (Home Contents: DE 137 Bewertungen, einmalig 6,99 €),
  aber keine für den deutschen Versicherungsfall und keine, die mehrere Gegenstände aus einem Raumfoto erkennt.
  Schlimmste Klage im Feld: Datenverlust. Zweite: Grenzen und Monatsabo nach der Arbeit.
- **Ins Soll aufnehmen:** Kaufdaten aus dem Beleg-Foto vorschlagen (Vorbild Under My Roof); „erst aufnehmen, später
  ordnen“ ohne Pflichtfelder (Vorbild Home Contents); Feld Garantie-Ende; nach dem ersten Raum an die Sicherung erinnern.
- **Preis:** Einmal-Kauf oder Jahr statt Monatsabo (Entscheidung Niels).
- **Vorsprung laut Soll:** Raumfoto (P1), deutsches Versicherer-Blatt (V1), Abgleich mit der Versicherungssumme (V2),
  Schadensfall-Modus (V3), Export und Sicherung frei (P4, P6).
- **Weglassen:** Kisten mit QR-Code, Haus-Wartung, Cloud-Konto, Barcode.

## 1. Für wen und wofür (ein Satz)

Für Mieter und Eigentümer in Deutschland, die ihren Hausrat einmal ohne Abtippen erfassen wollen, damit sie im
Schadensfall in wenigen Minuten die Liste haben, die der Versicherer sehen will, und vorher wissen, ob ihre
Versicherungssumme reicht.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Sortly (4,7 bei 9.600 Bewertungen im App Store; Trustpilot 3,0 bei 165) | Schnelle Suche, Ordner, QR-Codes, eigene Felder | Für Firmen gebaut; Preissprünge, nachdem man viel eingepflegt hat; Bericht über verschwundene Einträge; Sperre per Code entfernt |
| Encircle (eigene Bewertung nicht gesehen, vorläufig) | Laut Vergleichsartikel kostenlos, unbegrenzt Fotos und Videos, auf Schadensfälle ausgerichtet | Kein Bezug zu deutschen Versicherern; mehr ist nicht belegt |
| Bevel (nur Web, keine App; aus einem Artikel belegt, vorläufig) | KI macht aus Fotos oder Video eine Liste mit Werten und Summen je Raum; als „größte Zeitersparnis“ gelobt | Schätzungen und Erkennung teils falsch; keine iPhone-App |

Dazu solide Handarbeits-Apps (Home Inventory von Binary Formations für einmalig 23,99 $, HouseBook gratis bis 200
Einträge). Größte Lücke laut Bericht: eine Privatkunden-App, die Raum für Raum per Foto erfasst **und** genau das
Blatt ausgibt, das ein deutscher Versicherer sehen will, mit ehrlich gekennzeichneten Schätzwerten.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Raum fotografieren, mehrere Gegenstände werden als Vorschläge erkannt; jeder Eintrag ist von Hand änderbar, löschbar, ergänzbar | Testfoto eines Zimmers: Liste mit mehreren Vorschlägen; Bestätigen, Ändern und „von Hand hinzufügen“ möglich | offen (noch nicht bewertet) |
| P2 | Felder je Gegenstand: Bezeichnung, Marke und Modell, Seriennummer, Kaufdatum, Kaufpreis, heutiger Neuwert, Foto, Belegfoto, Raum | Foto der Eintrags-Seite mit allen Feldern | offen (noch nicht bewertet) |
| P3 | Neuwert als Spanne mit Kennzeichnung „geschätzt von der KI“ oder „belegt durch Rechnung“ | Jeder Wert in Liste und PDF trägt eines der beiden Etiketten; ein eingetragener Kaufbeleg schaltet auf „belegt“ | offen (noch nicht bewertet) |
| P4 | PDF und Tabelle, nach Räumen sortiert, mit Summen; frei auch ohne Abo | Rundgang ohne Kauf: PDF und Tabelle über den Teilen-Knopf; Summen stimmen mit der App überein | offen (noch nicht bewertet) |
| P5 | Sperre per Face ID oder Code | Einstellung vorhanden; App verlangt beim Öffnen die Entsperrung | offen (noch nicht bewertet) |
| P6 | Sicherung nach außen: vollständige Sicherungsdatei über den Teilen-Knopf (z. B. in „Dateien“) und Wieder-Einlesen | Rundgang: Sicherung speichern, App-Daten löschen, Sicherung einlesen, alles ist wieder da | offen (noch nicht bewertet) |
| P7 | Grenzen sind von Anfang an sichtbar | Vor dem ersten Raum steht, was gratis ist; mitten in der Arbeit taucht keine neue Grenze auf; von Hand eintragen ist nie begrenzt | offen (noch nicht bewertet) |
| P8 | Erstes Raum-Ergebnis vor der Bezahlseite | Rundgang ohne Kauf bis zur ersten Liste | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Das Blatt für den deutschen Versicherer: je Gegenstand Beschreibung, Neuwert, Kaufpreis, Kaufdatum, Foto, Beleg; „geschätzt“ und „belegt“ getrennt ausgewiesen | PDF-Foto: alle sechs Angaben je Zeile, zwei getrennte Summen | offen (noch nicht bewertet) |
| V2 | Abgleich mit der Versicherungssumme: „Dein Hausrat liegt bei etwa X bis Y €, versichert sind Z €“, dazu Hinweis auf die Wertsachen-Grenze (oft 20 % der Summe) | Rundgang: Summe und Wohnfläche eingeben, Ergebnis rechnet das Gerät; Quelle und Stand der Faustwerte stehen dabei, mit „bitte im eigenen Vertrag prüfen“ | offen (noch nicht bewertet) |
| V3 | Schadensfall-Modus: betroffene Stücke antippen, fertige Schadensliste in Minuten, mit Hinweis auf sofortige Meldung und die Frist von etwa zwei Wochen | Rundgang: Stücke wählen, PDF entsteht; Frist-Hinweis mit Quelle sichtbar | offen (noch nicht bewertet) |
| V4 | Jährliche Erinnerung „Neues dazugekommen?“ und kein Wochenabo | Mitteilung geplant; Bezahlseite ohne Wochenpreis | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Export hinter der Bezahlschranke, nachdem alles erfasst ist | Rundgang ohne Abo und nach abgelaufenem Abo: PDF, Tabelle und Sicherung gehen | offen (noch nicht bewertet) |
| F2 | KI-Werte „Versicherungswert“, „Gutachten“ oder „Nachweis“ nennen | Textprüfung DE und EN; im PDF steht „Schätzung, kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum“ | offen (noch nicht bewertet) |
| F3 | Datenverlust bei Updates | Test: Daten mit alter Fassung anlegen, neue Fassung öffnen, alles ist da; eigener Test für das Speicherformat | offen (noch nicht bewertet) |
| F4 | Daten nach Abo-Ende einsperren | Nach Abo-Ende bleibt alles lesbar, änderbar und exportierbar; nur die Foto-Erkennung ist begrenzt | offen (noch nicht bewertet) |
| F5 | Menschen, Dokumente oder Bildschirme im Raumfoto auswerten | Testfoto mit Person und Brief auf dem Tisch: beides erscheint nicht in der Liste; Hinweis vor dem Foto „bitte ohne Personen und Unterlagen“ | offen (noch nicht bewertet) |
| F6 | Eine scheingenaue Gesamtsumme | Gesamtwert ist eine Spanne, solange geschätzte Werte darin sind | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** erste Raum-Liste gratis (P8).
- **A7 und B5.1 Spanne, Sicherheitsstufe, Quelle:** im Antwortformat (`proxy/src/recipes/inventory.ts`) je Gegenstand Neuwert unten und oben und eine Stufe für die Erkennung. Kein Feld für eine Einzelzahl. Bei teuren Stücken (Schmuck, Kunst, Antiquitäten) Hinweis auf Gutachter und Beleg.
- **A8 Begründung:** je Gegenstand kurz „woran erkannt“ und „warum dieser Neuwert“ (z. B. Geräteklasse).
- **A10 Schlechte Fotos:** zu dunkel, verwackelt, kein Raum: ablehnen mit Tipp, zählt nicht.
- **A11, B5.2, B5.3 Korrigieren:** alles von Hand änderbar; Marke und Modell eintragen und Wert neu schätzen lassen.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** Marke und Modell nur nennen, wenn sichtbar; sonst „Fernseher, etwa 55 Zoll, Marke nicht erkennbar“. Die Liste ist nie „vollständig“.
- **A13 Quelle und Stand:** „geschätzt“ gegen „belegt“ (P3); Faustwerte und Fristen mit Quelle (Stiftung Warentest, Verbraucherzentrale) und Stand-Datum.
- **A14 Nächster Schritt:** nach jedem Raum genau einer: „Beleg zu diesen drei teuersten Stücken fotografieren“, „nächster Raum: …“, „Sicherung speichern“.
- **A9 Gleiches Foto, gleiches Ergebnis:** bestätigte Einträge werden nie stillschweigend neu geschätzt.
- **A15 Verlauf und Erinnerung:** jährliche Erinnerung (V4); Datum der letzten Prüfung je Raum.
- **A16 Mehr als ChatGPT:** Summen, Abgleich mit der Versicherungssumme und PDF entstehen auf dem Gerät.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte. Wichtig hier: nicht „alles bleibt auf dem iPhone“ schreiben, denn das Raumfoto wird zur Auswertung kurz übertragen. Belegfotos werden nicht übertragen; das ausdrücklich sagen und einhalten. Export frei (B5.4).
- **A18 Fragebogen kurz:** Wohnfläche, Versicherungssumme (freiwillig), Räume. Mehr nicht.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **A20 ⛔ Eigenständig:** Ergebnis ist eine Raum-Liste zum Abhaken, kein Einzelbefund; sichtbar anders als Fundwert.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera und Foto-Ablauf (`ScanFlowView`), Profil, Menüleiste, Erinnerungen soweit vorhanden.
- Falls der Kern keine Sperre per Face ID bietet: als Wunsch an den Kern melden und bis dahin in der App lösen.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Daten sind sicher und nie eingesperrt:** Export und Sicherung immer frei, kein Verlust bei Updates, Sperre per Face ID (P4, P5, P6, F1, F3, F4). Das ist der größte Ärger bei Sortly, und ohne das vertraut niemand der App seinen Hausrat an.
2. **Das Versicherer-Blatt mit „geschätzt“ und „belegt“ getrennt** (V1, P3, F2). Das ist der Grund, die App zu nutzen.
3. **Raumfoto mit Vorschlägen, die man schnell bestätigt oder berichtigt** (P1). Die KI spart das Abtippen, der Mensch entscheidet.
4. **Abgleich mit der Versicherungssumme und Wertsachen-Grenze** (V2), auf dem Gerät gerechnet, mit Quelle.
5. **Schadensfall-Modus mit Frist-Hinweis** (V3).

## 9. Widersprüche und Hinweise zum Steckbrief

- **Foto-Erkennung mit KI ist kein Vorsprung mehr.** Der Bericht nennt Bevel, InventAI und rund ein Dutzend neue KI-Inventar-Apps als Suchtreffer. Vorschlag: Vorsprung ist nicht „KI erkennt“, sondern das deutsche Versicherer-Blatt mit ehrlicher Trennung von Schätzung und Beleg.
- **„PDF für Versicherung“ darf nicht nach Nachweis klingen.** Eine KI-Schätzung ist laut Bericht kein Nachweis. Vorschlag: Das PDF heißt „Inventarliste“ oder „Schadensliste“, und der Satz aus F2 steht darauf.
- **„Alles lokal“ stimmt so nicht und reicht auch nicht.** Erstens geht das Raumfoto zur Auswertung an den KI-Dienst (Satz nach A17). Zweitens nützt die Liste nichts, wenn das Handy mit verbrennt. Vorschlag: Die App speichert nichts auf eigenen Servern, bietet aber aktiv eine Sicherungsdatei an, die der Nutzer selbst ablegt (P6), und erinnert daran.
- **„Unterversicherungs-Check“ braucht Zahlen, die nicht für jeden Vertrag gelten.** Belegt sind nur Faustwerte (650 € je Quadratmeter „oft üblich“, Wertsachen „oft“ 20 %). Vorschlag: als Hinweis mit Quelle und „im eigenen Vertrag prüfen“, nie als Urteil „du bist unterversichert“.
- **Im Steckbrief fehlen:** Sperre per Face ID, Sicherung, Schadensfall-Modus, Seriennummer, Kaufdatum und Kaufpreis. Alle stehen oben als Pflicht oder Vorsprung.
- **Abo oder Einmalkauf?** Hausrat erfasst man einmal und pflegt selten. Die beliebten Handarbeits-Apps kosten einmalig. Ein Dauerabo für eine einmalige Arbeit ist ein bekannter Ärger (Bericht 00, Fehler 11). Vorschlag an den Inhaber-Strang: Einmalkauf oder Jahrespreis prüfen; das ist eine Geldfrage und hier nicht entschieden.
- **Vorläufig, wird nachrecherchiert:** die neuen KI-Inventar-Apps und die deutschen Inventar-Apps (Mein Inventar, InventarCheck und andere); Encircle und Bevel sind nur aus Vergleichsartikeln belegt.

## 10. Punktzahl

Noch keine. Wird vergeben, sobald die App gebaut ist und geprüft werden kann.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
