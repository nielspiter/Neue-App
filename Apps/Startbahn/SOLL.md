# Soll-Konzept: Avinota (Arbeitsname Startbahn; Flug-Tracker mit Fluggastrechte-Prüfer)

## Spitzenplan (30.12.2026)

**Hauptzweck:** Avinota zeigt mir auf einen Blick, wann ich als Nächstes wo sein muss, und sagt mir ehrlich, ob mir bei Verspätung oder Ausfall Geld zusteht.

**Seiten**
| Seite | Zweck | Haupthandlung | Danach |
| --- | --- | --- | --- |
| Flüge | nächstes Ereignis mit Uhrzeit | leer: Bordkarte scannen; sonst Flug öffnen, Verspätung eintragen | Umstieg, Rechte |
| Neu | Flug eintragen | „Bordkarte scannen“, mit Nummer „Weiter“ | Strecke und Zeiten, dann Flüge |
| Rechte | was mir zusteht | die eine offene Frage beantworten | Schreiben kopieren, als gefordert markieren |
| Logbuch | meine geflogenen Kilometer | Flug öffnen, früheren Flug eintragen | Liste teilen |
| Ich | Einstellungen, Abo, Daten | ändern | zurück |

**Signaturmoment:** Das Flugzeug rollt auf der maßstäblichen Startbahn bis zum Abflug und hebt über der Schwelle ab.
**Gefühl:** Ruhe. Ich weiß, wie viel Zeit ich habe.

**Verstöße und Abhilfe**
- ✓ K6 Unterbrechung: Getipptes unter „Neu“ ging beim Wechsel des Reiters verloren, das ganze Blatt beim Beenden durch iOS. Beides liegt jetzt wieder da, auch die offenen Strecken einer Bordkarte.
- ✓ R1 Löschen: Rückfrage ersetzt durch „Rückgängig“ über der Leiste. Der Flug kommt mit allen Angaben und Verknüpfungen zurück.
- ✓ Abbrechen warf Getipptes ohne Frage weg. Es fragt jetzt, aber nur, wenn etwas getippt ist.
- ✓ Volles iPhone: Speichern scheiterte still. Jetzt bleibt das Blatt offen und die App sagt, was zu tun ist.
- ✓ Erinnerungen hingen an der Uhr des iPhones. Nach einem Flug in eine andere Zeitzone kamen sie um Stunden falsch. Jetzt zählt der Zeitpunkt.
- ✓ iPhones mit buddhistischem, islamischem oder japanischem Kalender: Flüge landeten im falschen Jahr.
- ✓ Dieselbe Bordkarte zweimal gescannt ergab zwei Flüge und belegte zwei Gratis-Plätze. Jetzt wird der Flug ergänzt.
- ✓ Das Logbuch zeigte nur 30 Flüge, ohne Weg zu den älteren. Jetzt gibt es „Mehr“.
- ✓ „Wiederherstellen“ sagte ohne Netz „kein Abo“. Jetzt sagt es, dass der App Store nicht erreichbar ist.

**Mögliche Probleme**
| Bereich | Problem | Vorbeugung | So prüfen |
| --- | --- | --- | --- |
| Technik | Zeitumstellung, Datumsgrenze | jede Uhrzeit gilt am Ort ihres Flughafens | Tests, Flug Tokio nach Los Angeles |
| Technik | neues Feld fehlt nach „Rückgängig“ | Test zählt die Felder | `Runde20Tests` |
| Bedienung | Nutzer erwartet Live-Daten | „von Hand“ steht dabei, nie „live“ | Seite Flug |
| Bedienung | Mitteilungen aus | Hinweis mit Weg in die Einstellungen | Mitteilungen verbieten, Start öffnen |
| Recht | falscher Betrag | Betrag nur in sicher abgedeckten Fällen, sonst „prüfen lassen“ | `FallTabelle` |
| Recht | neue EU-Regel | offen, siehe Nachtrag Runde 7 | Gesetzestext lesen |
| Apple | Abo unklar | Preis, Dauer und Probezeit stehen am Knopf | Bezahlseite in 8 Sprachen |
| Ausfall | kein Netz | Eintragen, Rechte und Logbuch gehen ohne Netz, die App nutzt keine KI | Flugmodus |
| Daten | Name und IBAN | nur im offenen Blatt, nie gespeichert | Schreiben schließen und öffnen |

**Am Gerät prüfen:** echte Bordkarten auf Papier und auf einem zweiten iPhone; App mitten in der Eingabe beenden und neu öffnen; Flug löschen und zurückholen, auch mit VoiceOver; Zeitzone des iPhones umstellen und Erinnerung abwarten; Abheben auf der Startbahn mit und ohne „Bewegung reduzieren“.

**Nur Niels entscheidet:** ob ein Anbieter für Live-Flugdaten bezahlt wird; ob ein Jurist die Rechte-Regeln prüft; ob das Logbuch das Jahr nach der Uhr am Abflugort zählt (heute: Uhr des iPhones, spürbar nur um Silvester).

Stand: 14.12.2026 · Leitbild: Flighty (`LEITBILD.md`) · Code-Stand: Gerüst mit Beispieldaten (ungeprüft kompiliert) · Punktzahl: keine · Vermerk: Vorsprung ungeprüft

## 1. Anspruch
Wer fliegt, sieht in Startbahn seine Flüge mit Zeiten, Gate und Zubringer-Flugzeug, bekommt Erinnerungen vor Abflug und weiß bei
Verspätung oder Ausfall sofort, ob und wie viel Entschädigung zusteht (EU 261), mit fertigem Schreiben. Auf Deutsch, ohne Konto.

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| Vielflieger, Urlaubsreisende, Abholer am Flughafen | Buchung kommt; Tag vor Abflug; am Flughafen; Verspätung | je Reise mehrmals | Flighty, Airline-App, Flightradar24, Fluggastrechte-Portale (nehmen 20–35 % Anteil) | Abo Jahr/Monat | Rangliste 4.12.: DE 20.368 Bewertungen, US 48,4 Mio. $ |

## 3. Freigabetest
- Zeiten und Status nur von der Flugdaten-Quelle oder vom Nutzer; Beispieldaten sind als „Beispiel“ gekennzeichnet.
- Entschädigungs-Rechner: Entfernung per Großkreis aus Flughafen-Koordinaten (auf dem Gerät), Stufen 250/400/600 €, Kürzung 50 %
  bei Ersatzbeförderung im Zeitfenster, Hinweis „außergewöhnliche Umstände“; Ergebnis heißt „voraussichtlich“, keine Rechtsberatung.
- Sperrfehler: falsche Stufe; Erinnerung kommt nicht; Beispieldaten sehen aus wie echte.

## 4. Konkurrenz
| App | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| Flighty | Design, Mitteilungen, Passport | 59,99 $/Jahr, Englisch, wichtig nur Pro | LEITBILD.md |
| Flugzeuge Live / Flightradar24 | Radar-Karte | keine eigene Reise, Werbung | Rangliste |
| Airline-Apps | Bordkarte | nur eine Airline | LEITBILD.md |
| Fluggastrechte-Portale | holen Geld | 20–35 % Anteil, Daten raus | allgemein bekannt |

## 5. Pflicht
| Nr. | Punkt | Test |
| --- | --- | --- |
| P1 | Menü: Flüge · Suche · Logbuch · Ich | Bildschirmfoto |
| P2 | Flug hinzufügen in ≤ 3 Tipps (Nummer + Datum → Treffer → Hinzufügen) | Zählung |
| P3 | Liste kommend/vergangen; Detail mit Abflug/Ankunft geplant/erwartet, Terminal, Gate, Band, Sitz, Flugzeug, Zubringer | Bildschirmfoto |
| P4 | Erinnerungen lokal: 24 h, 3 h vor Abflug, Check-in | Test Planer |
| P5 | Logbuch: Flüge, km, Stunden, Flughäfen, Länder, Airlines; Export CSV | Test |
| P6 | Ehrliche Bezahlseite, Jahr + Monat, kein Wochenabo | Bildschirmfoto |
| P7 | Flugdaten-Quelle austauschbar (Beispieldaten ↔ Schnittstelle) | Test |

## 6. Vorsprung
| Nr. | Punkt | Test |
| --- | --- | --- |
| V1 | **Fluggastrechte-Prüfer** (EU 261): Betrag, Begründung, Frist (DE: 3 Jahre zum Jahresende), Schreiben zum Kopieren | Rechner-Tests |
| V2 | **Umsteige-Zeitstreifen**: Puffer zwischen zwei Flügen, Ampel „knapp/gut“ | Bildschirmfoto |
| V3 | Deutsch + 7 Sprachen, ohne Konto, Daten auf dem Handy | Datenblatt |
| V4 | **Bordkarte scannen** auf dem Gerät (IATA-Strichcode, Kamera oder Bildschirmfoto), Name wird nie übernommen | `BoardingPassTests` |

## 7. Vermeiden
Werbung; Konto-Pflicht; Mail-Postfach-Zugriff; erfundene Zeiten; Rechtsberatung versprechen; Wochenabo.

## 8. Datenblatt
Auf dem Handy: Flüge, Sitz, Buchungscode, Notizen, Logbuch. Hinaus (Kernfunktion, sobald Schnittstelle da): Flugnummer + Datum an den
Flugdaten-Dienst, nichts gespeichert. Fassung 1: nichts verlässt das Handy.

## 9. Preis
Leitbild 59,99 $/Jahr, 9,99 $/Monat. Vorschlag: **gratis 3 kommende Flüge + Rechner**; **Plus 19,99 €/Jahr oder 2,99 €/Monat**,
7 Tage Test: unbegrenzt, Erinnerungen, Logbuch-Export, Live-Stand (sobald Schnittstelle). Lizenzkosten der Daten können den Preis heben (Hürde).

## 10. Aufbau-Variante
classic · counter · rows · links · planThenMain · comparison · checklist · none · stepper · outlined · block, solid · plain · default, bold
(Abstand zu vergebenen Zeilen wird beim Bau geprüft).

## Kein KI-Look (Inhaber 14.12.2026, SOLL.md Nachtrag 18:15 B, feste Anforderung)
- Keine weichen Schattenkarten, keine 2×2-Zahlenkacheln, kein Symbol im farbigen Kreis, keine Begrüßung, kein Fortschrittsring,
  keine Verläufe/Glas, keine Emoji, keine zentrierten Leer-Zustände.
- Eigene Markenzeichen (Runde 2): **große, leichte Abflugzeit** mit feiner Ziffernfuge und **helle Bordkarte** mit feiner Perforation
  (Schatten statt Rahmen); Stand 15.12.: Grundstil „Taktlinie“ (Onest/Outfit, Zweistrich-Doppelpunkt) ersetzt „Höhenluft“ (Astra: KI-Look),
  Prüfung blind durch Unter-Agent und Astra.

## Grundstil leicht und modern (Inhaber 14.12.2026, SOLL.md Nachträge 22:55 und 23:00, Sperrkriterium)
- Grundstil „Taktlinie“ (gemeinsamer Platz 1 mit Astra, 15.12.): Grund #F7F9FC, Karten weiß, ein Akzent Rollfeld-Grün #2F7A14 (15.12. nach drei Blindprüfungen: Himbeere und Orchidee lagen zu nah an Pulsbuch/Pakuno bzw. ManuLinea/Fonotinta), Verspätung und Geld neutral in Tinte mit Wort;
  Onest (Text) / Outfit (Zahlen, Titel); große leichte Zeiten mit Zweistrich-Doppelpunkt; Umstieg als maßstäbliche Zeitachse; feine Linien, dezente Schatten.
- Verboten: Beige/Creme/Papier, Serifen-Titel, Stempel, dunkle Bänder und Kästen, dicke Rahmen, Retro/Etiketten. Runde 1 „Bordkarte“ ist deshalb ersetzt (`entwuerfe/alt/`).
- Prüfung: `entwuerfe/gen2.py` prüft den Hintergrund automatisch gegen den Beige-Bereich; Blindfrage „leicht und modern? KI-/Claude-Look?“ an Unter-Agent und Astra.

## Marke und Gestaltung (SOLL.md Nachtrag 19:50)
- **Name:** Avinota („Aviation“ + „Nota“ = Notiz, Aufzeichnung: das persönliche Verzeichnis der eigenen Flüge, Astra), in allen 8 Sprachen gleich gesprochen, keine unangenehme Bedeutung bekannt.
  Gemeinsam mit Astra gewählt (15.12.); Paxly war vergeben; Ersatz JetFolio. Vorprüfung ohne Treffer, amtliche Recherche = Hürde (`marke/namen.md`).
- **Markenidee:** „Ihre Zeit im Blick – und Ihr Recht dazu.“ Zeit ist das Thema jeder Reise: große ruhige Zeiten, Puffer als Zeitachse,
  und wenn die Zeit schiefgeht, der Betrag, der zusteht.
- **Symbol:** Fallblatt-„A“ in Outfit Light mit feiner Fuge und zwei grünen Strichen (`marke/symbol-avinota.svg`, Astra-Idee).
- **Markenzeichen in der App:** Zweistrich-Doppelpunkt in allen Zeiten; Umstieg als maßstäbliche Zeitachse; Betrag im Rechte-Reiter groß und leicht.
- **Ton:** Sie-Form, ruhig, sachlich, „voraussichtlich“ statt Versprechen; nie „Live“, solange Beispieldaten laufen.

## Nachtrag 22.12.2026 (Funktions- und Design-Prüfung, Entscheidung „keine erfundenen Flüge“)
- Keine Suche in Beispieldaten mehr. Der Nutzer trägt Strecke und Zeiten selbst ein oder scannt die Bordkarte und ergänzt die Uhrzeiten; Anzeige „von Hand“.
- Beispiele nur auf „Beispiel ansehen“; sie zählen nicht auf Gratis-Plätze, Rechte, Logbuch, Erinnerungen und verschwinden mit dem ersten eigenen Flug.
- P2/P3/P7 (Suche, Live-Stand, Datenquelle) ruhen, bis der Inhaber einen Datenanbieter bestellt. „Planmäßig“, „wie geplant“ und Zubringer sind entfernt.
- Flughafen-Tabelle: rund 7.960 Flughäfen (`Resources/airports.tsv`, airportsdata, MIT). Unbekannte Airline: Frage nach dem Sitz statt „kein Anspruch“.

## Nachtrag 24.12.2026 (Runde 7)
- **Offen und ungeprüft, neues EU-Recht:** Nach einer Suche soll die Reform der Verordnung 261/2004 im Oktober 2026 veröffentlicht worden sein und ab 23.10.2027 gelten;
  drei Stunden und Beträge sollen bleiben. Der Gesetzestext wurde nicht gelesen, Fristen und Ausnahmen sind ungeprüft. Die App rechnet nach heute geltendem Recht.
  Vor dem Stichtag: Text lesen, Rechner prüfen, Stichtag am Flugdatum festmachen.
- **Offen, Fristen je Land:** Belegt ist nur Deutschland. Für andere Länder nennt die App keine Zahl, nur „je nach Land auch deutlich kürzer“.
- Verspätung trägt der Nutzer unter „Ändern“ ein („+15 min“, „+30 min“, „+1 h“ oder „Uhrzeit“); die erwartete Ankunft rückt mit, die geplanten Zeiten bleiben für die Rechte stehen.
- Satz „ab 3 Stunden gibt es Geld“, Bahn und Sprachausgabe lesen eine Regel (`Eu261.delayRule`): außerhalb der Verordnung und bei außergewöhnlichen Umständen steht nichts davon da.

## Nachtrag 24.12.2026 (Runde 8)
- **Wer fliegt, zählt:** Bei Abflug außerhalb und Ankunft in der EU gilt die Verordnung nur für eine *ausführende* Airline aus der EU, Norwegen, Island oder der Schweiz
  (Art. 2 Buchst. b, Art. 3 Abs. 1 Buchst. b der Verordnung 261/2004). Die Flugnummer sagt das nicht. Die App fragt darum immer „Wer hat den Flug durchgeführt?“ (neues, freiwilliges Feld
  `carrierRaw`); ohne Antwort weder Betrag noch „gilt nicht“. Entschieden wird an einer Stelle, `Eu261.applies`.
- **Vorverlegung:** Verlegt die Airline den Flug um mehr als eine Stunde vor, gilt er als annulliert: EuGH, Urteil vom 21.12.2021, verbundene Rechtssachen C-146/20, C-188/20, C-196/20 und C-270/20.
  Gelesen wurden am 24.12.2026 nur Zusammenfassungen (Suchtreffer: Pressemitteilung des Gerichtshofs curia.europa.eu/jcms/jcms/p1_3597323/de, lto.de, vzbv.de); der Volltext war aus der Arbeitsumgebung nicht erreichbar.
  Darum sagt die App nur „zählt wie eine Annullierung“ und nennt keinen Betrag. **Offen:** Volltext lesen, Kürzung nach Art. 7 Abs. 2 rechtlich klären, dann über einen Betrag entscheiden.
- Eine geschätzte Ankunft ist keine Antwort: In der Liste steht „Ankunft eintragen“, zur Summe zählt nur, was eingetragen ist.
- Ein nach Plan passender Umstieg bleibt immer stehen: „15 min zu kurz“, und wenn der Anschluss vor der Ankunft geht, „nicht mehr zu schaffen“.
- Ein neuer Abflug nimmt Losfahren und Boarding mit; was beim Eintragen schon vorbei ist, bleibt stehen.
- Rot (`Palette.danger`) nur für fehlende Umsteigezeit und Löschen, immer mit Wort.

## Nachtrag 24.12.2026 (Runde 9, Oberfläche nach Entwurf H2)
- **Richtwert statt Tatsache:** 65 min (45 Weg + 20 Gateschluss) sind eine Annahme der App und heißen überall „Richtwert“. Rot nur, wenn eine Verspätung den Umstieg unter den Richtwert drückt
  oder der Anschluss weg ist (`Plan.Buffer.isAlarm`); ein nach Plan kurzer Umstieg heißt „Knapp geplant“.
- **Großbritannien:** Ankunft dort von außerhalb der EU zeigt immer den Hinweis auf UK 261 mit der Bedingung „wenn eine britische oder EU-Airline flog“, nie „kein Anspruch“ und nie einen Betrag.
  Die Regel stammt aus einem Suchauszug der Tabelle der Behörde CAA, das Dokument selbst war gesperrt. **Offen:** nachlesen.
- **Eine Buchung:** Kam der erste Flug zu spät für den Anschluss, sagt sein Fall, dass bei einer Buchung die Ankunft am letzten Ziel zählt. Ob es eine Buchung war, weiß die App nicht und sagt das.
- **Fälle (Runde 11):** Jeder Flug steht in genau einem Fall, gebildet nur in `Sources/Faelle.swift` (`Trips`; die Regeln stehen dort oben). Hin- und Rückflug sind
  zwei Reisen, auch in einer Buchung; ist nicht klar, wo der Aufenthalt lag, fragt die App. Geprüft wird das mit `Tests/FallTabelle.swift` (über 1.100 Reisen).
- **Grundregel (Runde 12):** Einen Betrag oder „kein Anspruch“ nennt die App nur in den sicher abgedeckten Fällen; die Liste steht oben in `Sources/Faelle.swift`, die Schranke ist
  `Claim.checked`. Fehlt eine Angabe, fragt sie genau diese. Alles andere heißt „Hier kann ein Anspruch bestehen. Bitte prüfen lassen.“, ohne Betrag, Summe und Schreiben. Neue Regeln dort nur
  mit Nachweis durch Zufallsreisen gegen eine unabhängige Rechtsrechnung.
- **Antwortdatum** (`replyBy`, freiwillig): nur, wenn das Schreiben kopiert und danach markiert wurde; 14 Tage wie im Text. Ältere Einträge zeigen keines.
- **Name und IBAN** im Schreiben stehen nur im geöffneten Blatt (`ClaimLetter`), nie in SwiftData, UserDefaults, Protokoll oder Mitteilung. Zwischenablage nur auf diesem iPhone, 10 Minuten.
- **Bahn maßstäblich** ab dem ersten Halt; Verspätung als Winkel, annulliert als Kreuze. Keine Platzhalter-Uhrzeit mehr: „Eintragen“, bis eine getippt ist.
