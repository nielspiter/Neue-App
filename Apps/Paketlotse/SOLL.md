# Soll-Konzept: Paketlotse (Paket-Verfolgung, Rücksendungen, Abholen)

## Spitzenplan (30.12.2026)
**Hauptsache:** Pakuno sagt auf einen Blick, was heute kommt, was du abholen musst und welches Geld noch fehlt.
**Gewolltes Gefühl:** erleichtert, weil nichts mehr vergessen werden kann.
**Signaturmoment:** Beim Abholen reißt das Klebeband, das vorher die Tage bis zur Frist gezählt hat, und der Karton geht auf.

| Seite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Sendungen | was heute zählt | das Oberste erledigen | Zeile „Rückgängig“, nächstes Paket |
| Abholen | Code vorzeigen, Frist sehen | „Ich hab’s abgeholt“ | nächste Abholung |
| Retouren | zurückschicken, Geld prüfen | „Ich hab’s abgeschickt“ | auf das Geld warten |
| Neue Sendung | Nummer erfassen | Speichern | Sendungen |
| Ich | Erinnerungen, Plus, Daten | Erinnerungen einstellen | zurück |

**Verletzte A-Regeln**
- R1 Rückgängig statt Nachfrage: Löschen fragte nur nach. ✓ löscht sofort, zehn Sekunden umkehrbar
- S2 Berechtigung erst beim Auslöser: Mitteilungen wurden bei der ersten Sendung abgefragt, auch ohne Tag. ✓ erst mit dem ersten Tag
- K6 nichts geht verloren: Speichern scheiterte still, das Blatt ging trotzdem zu. ✓ Meldung, das Getippte bleibt
- K7 jede Taste tut, was sie sagt: „Erinnere mich“ stand auf an, obwohl iOS keine Mitteilung durchlässt. ✓ Hinweis mit Weg
- R3 Fehlertext mit Ausweg: Kauf zeigte den Systemtext, ohne Netz hieß es „Kein aktives Abo gefunden“. ✓
- D2 kleinste Schrift: Die linke Spalte durfte auf 10 Punkt schrumpfen. ✓ mindestens 11
- Übrige A-Regeln im Programmtext geprüft, keine weitere Verletzung gefunden. D4 und D18 brauchen noch das Gerät.

**Fehler behoben**
- Dieselbe Nummer ließ sich zweimal anlegen, jede Erinnerung kam dann doppelt. ✓ führt zur vorhandenen Sendung
- Zwei schnelle Änderungen: Die ältere Planung konnte eine Erinnerung für ein schon abgeholtes Paket zurücklassen. ✓ nacheinander
- Datum nach islamischem Kalender bei Region Saudi-Arabien, fremde Wochentage bei nicht unterstützter Sprache. ✓

**Mögliche Probleme und Vorbeugung**
- Dienst falsch erkannt: Bei Zweifel fragt die App (Tests der Muster).
- DHL zeigt manche Codes nur in der eigenen App: steht im Blatt „Angaben ändern“.
- Kamera abgelehnt: Einfügen und Tippen gehen weiter.
- Apple-Prüfung: Stand kommt vom Nutzer, keine Live-Verfolgung versprochen. KI-Ausfall entfällt, Pakuno nutzt keine KI.

**Am Gerät prüfen:** Löschen und zurückholen auf allen Seiten; Mitteilungen ablehnen, dann „Ich“ öffnen; Teilen aus Mail; die Seiten der 12 Dienste mit echten Nummern; VoiceOver beim Abholen.
**Nur Niels:** automatische Abfrage beim Paketdienst (Vertrag, Kosten); Beträge auch in anderen Währungen als Euro; Freigabe zum Einreichen.

Stand: 14.12.2026 · Leitbild: pkge (`LEITBILD.md`), Abgleich Parcel · Code-Stand: noch kein Code · Punktzahl: keine (prüft Zugang 1) ·
Vermerk: Vorsprung ungeprüft

## 1. Anspruch
Wer mehrere Bestellungen gleichzeitig unterwegs hat, sieht mit Paketlotse in einer Liste, was heute kommt, was abgeholt werden
muss und wo noch Geld aus einer Rücksendung aussteht, und trägt eine neue Sendung in höchstens drei Tipps ein (scannen oder
einfügen). Stärkste Alternativen: pkge (viele Dienste, aber Werbung, Status hängt, Abo-Ärger), Parcel (schlank, englisch),
die Apps der Paketdienste (je Dienst eine App).

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| Viel-Besteller (Mode, Technik, Marktplätze), Familien, Wiederverkäufer | Versandmail kommt; Abholschein im Briefkasten; Rücksendung abgeschickt | mehrmals pro Woche | pkge, Parcel, Hersteller-Apps, Mails durchsuchen | Abo Jahr/Monat, günstig | mittel (Kategorie DE 7.567 Bewertungen, Rangliste ohne Kapital) |

Zurückstellen, wenn nach 4 Wochen Test weniger als 30 % der Testnutzer mehr als eine Sendung pro Woche eintragen.

## 3. Freigabetest (keine Foto-KI)
- Paketdienst-Erkennung am Muster der Nummer auf dem Gerät; bei Zweifel fragt die App (Auswahl), nie still falsch.
- Status kommt nur vom Paketdienst (Abfrage, sobald der Schlüssel da ist) oder vom Nutzer (Fingertipp). Die App erfindet keinen
  Stand und keine Ankunftszeit; geschätzte Termine heißen „erwartet“ und stammen vom Nutzer oder vom Dienst.
- Sperrfehler: falscher Dienst ohne Rückfrage; Erinnerung an eine Frist kommt nicht.

## 4. Konkurrenz
| App oder Weg | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| pkge | 600+ Dienste, Erkennung, Mitteilungen | Status hängt, Werbung, Abo-Ärger | LEITBILD.md |
| Parcel | schlank, Widgets, Scanner | gratis nur 3 Sendungen, englisch | LEITBILD.md |
| Post & DHL, Hermes, DPD | Umleiten, Ablageort | je Dienst eine App | LEITBILD.md |

## 5. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| P1 | Menü: Sendungen · Abholen · [＋] · Rücksendungen · Ich (schwebende Leiste, Plus in der Mitte) | Bildschirmfoto Leiste |
| P2 | Sendung hinzufügen in höchstens 3 Tipps (Scannen oder Einfügen → Dienst erkannt → Speichern) | Zählung |
| P3 | Erkennung für DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Schweizer Post, weitere über Auswahl | Test der Muster |
| P4 | Detail mit Zeitleiste, „Beim Paketdienst ansehen“ (offizielle Seite), Stand per Fingertipp | Bildschirmfoto |
| P5 | Archiv (zugestellt), Wiederherstellen, Löschen | Test |
| P6 | Erinnerungen lokal: Liefertag, Abholfrist, Rücksendefrist, Erstattung | Test Erinnerungs-Planer |
| P7 | Ehrliche Bezahlseite, Jahr + Monat, kein Wochenabo, keine Werbung | Bildschirmfoto |
| P8 | Automatische Abfrage, sobald der Schlüssel da ist; im Datenblatt ausgewiesen | Test mit Testnummer |

## 6. Vorsprung
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | **Rücksende-Wächter**: Frist bis zur Rücksendung, abgeschickt am, Erstattung erwartet bis, Betrag; Summe „noch offen: 84,90 €“ | Bildschirmfoto Rücksendungen |
| V2 | **Abholen**: Abholcode groß zum Vorzeigen, Ort (Filiale, Packstation, Paketshop), Frist mit Erinnerung | Bildschirmfoto Abholen |
| V3 | Kein Konto, keine Werbung, Daten auf dem Handy; nur Nummer + Dienst gehen zur Abfrage | Datenblatt |

## 7. Vermeiden
Werbung; „Live-Verfolgung“ versprechen; Wochenabo; Konto-Pflicht; Postfach-Zugriff; erfundene Ankunftszeiten.

## 8. Datenblatt
Auf dem Handy: alle Sendungen, Namen, Beträge, Notizen, Abholcodes. Hinaus (nur für die Abfrage, sobald eingeschaltet):
Sendungsnummer und Paketdienst, an den Abfragedienst bzw. den Paketdienst; nichts wird dort gespeichert (Inhaber-Ja 14.12.2026).
„Beim Paketdienst ansehen“ öffnet die Seite des Dienstes erst auf Tippen. Kamera nur zum Scannen, Bild verlässt das Gerät nicht.

## 9. Preis (Preis-Regel Teil E)
Leitbild pkge: Premium ca. 9,99 $ (Laufzeit unklar), Umfeld DE 59,99 €/Jahr (Packages, PackPath), Parcel ca. 4,99 $/Jahr.
Vorschlag: **gratis bis 5 offene Sendungen** mit allen Grundfunktionen; **Plus 9,99 €/Jahr oder 1,99 €/Monat**, 7 Tage Test:
unbegrenzt viele Sendungen, Rücksende-Wächter mit Summe, später automatische Abfrage und Mitteilungen. Am iPhone nachprüfen;
der Inhaber kann widersprechen.

## 10. Aufbau-Variante (Vorschlag, `docs/VARIANTEN.md`)
floating · segments · tiles · links · straightToScan · timeline · calm · none · cards · outlined · block, gradient · grouped ·
default, heavy (unterscheidet sich in mind. 9 von 15 Einstellungen von jeder vergebenen Zeile; Rechnung 14.12.2026).

## Kein KI-Look (Inhaber 14.12.2026, SOLL.md Nachtrag 18:15 B, feste Anforderung)
- Keine weichen Schattenkarten, keine 2×2-Zahlenkacheln, kein Symbol im farbigen Kreis, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas,
  keine Emoji, keine zentrierten Leer-Zustände. Stattdessen: eigene Schriften (Young Serif / Rethink Sans), Zackenrand, Abholschein mit Abrisskante,
  Wochen-Ankunftsband, Stationen-Strich, Frist-Lineal, Sätze als Überschriften, Tabellenzeilen statt Karten.
- Prüfung: blinder Unter-Agent („Agentur“, alle 8 Bildschirme „klar andere App“ als pkge) und Astra (`entwuerfe/stil2/abstimmung.md`).
- Grundstil Platz 1: „Briefmarke“ (`entwuerfe/stil2/`); die übrigen Stile und alle früheren Entwürfe bleiben erhalten, Farben nur in `Palette`.


## Nachtrag 14.12.2026 (Konto 1, aus Astra Runde 1 Punkt 4): Produktrisiko Abholcodes
DHL zeigt für Packstationen teils dynamische Codes nur in der eigenen App (Post & DHL). Paketlotse speichert den Code, den der Nutzer einträgt; bei dynamischen Codes hilft nur der Weg „Beim Paketdienst ansehen“. Vor dem Einreichen prüfen und im Hilfetext erwähnen.

## Nachtrag 22.12.2026 (Funktionsprüfung)
- Erinnerungen werden nach der Erlaubnis und nach jeder Änderung, die sie betrifft, neu geplant. Sie sind gratis; die Bezahlseite sagt das jetzt.
- Reine Ziffernfolgen gelten nie als sicher erkannt (Telefonnummern). Neu: Hermes H+19, Amazon DE+10, GLS 8-stellig als Rückfrage.
- Verstrichene Termine stehen unter „Überfällig – Stand prüfen“. Beim Öffnen der Paketdienst-Seite liegt die Nummer in der Zwischenablage.
- Offen: Adressen der 12 Dienste mit echten Nummern prüfen; automatische Abfrage (Vertrag, Kosten: Inhaber).
