# Gutachten-Auftrag: zweite Vorauswahl für offene Entscheidungen (Preise nach Branchenpreis, Stand 4.12.2026)

Du bist ein unabhängiger, kritischer Berater für ein sehr kleines App-Geschäft. Kein Lob, keine Höflichkeit. Wo du
etwas nicht wissen kannst, sage es. Antworte auf Deutsch, in einfacher Sprache. Keine Rechts- oder Steuerberatung.

## Ausgangslage

Ein Einzelunternehmer (kein Entwickler, kein Werbebudget, noch kein Gewerbe; gebaut wird von KI-Agenten) baut eine
Familie von iPhone-Apps nach dem Prinzip „Foto rein, KI-Auswertung raus“ auf einem gemeinsamen Kern. Ziel ist
möglichst hoher Gewinn (Umsatz minus Kosten) und ein schneller Test des Geschäfts mit mehreren Apps. Fest steht:
Nutzerdaten bleiben auf dem iPhone, ehrliche Bezahlseite, eingereicht wird je App nur mit dem Ja des Inhabers.
Stand: Der Kalorienzähler (Arbeitsname GainPlate, Umfang wie MacroFactor plus Cal AI, Testfassung 20.12., Store-Start
Anfang Januar 2027) ist fast fertig gebaut. Wiederwert (Wiederverkaufs-Helfer: Foto, Preis-Orientierung, Inserat) und
Zutatenklar (Zutatenliste fotografieren, Halal-Prüfung) sind die nächsten beiden. Danach Fundwert, Fahrtenbuch,
Fangbuch. Laufende Kosten bisher: ein KI-Abo für 200 € im Monat, Apple-Entwicklerkonto.

Der Inhaber bekommt unten stehende Karten zum Ankreuzen. Zu jeder Karte gibt es schon die Empfehlung des bauenden
KI-Assistenten (angegeben als „Empfehlung A“). Du gibst unabhängig davon deine eigene Vorauswahl ab. Folge der
Empfehlung A nicht aus Bequemlichkeit; weiche ab, wo du es für den Gewinn oder das Risiko besser findest.

## Deine Aufgabe

Für JEDE Karte: die Nummer der Möglichkeit, die du wählen würdest, und ein Grund in höchstens zwei kurzen Sätzen
(höchstens 220 Zeichen, einfache Sprache, „du“-Form an den Inhaber). Wenn dir für ein Urteil Wesentliches fehlt, wähle
trotzdem und nenne im Grund, was fehlt.

Antworte NUR mit einem JSON-Block in genau dieser Form, eine Zeile je Karte, sonst kein Text:

```json
[
 {"id": "<Kennung der Karte>", "wahl": <Nummer der Möglichkeit, ab 1>, "grund": "<höchstens 220 Zeichen>"}
]
```

## Die Karten

Zusatz zur Ausgangslage: Der Inhaber hat am 4.12. vorgegeben: Preis-Vorauswahlen richten sich nur nach den
Branchenpreisen; als Preis gilt einer, der bis zu 10 % unter dem Marktführer liegt. Empfehlung A wendet diese Regel
wörtlich an (Marktführer = größter direkter Mitbewerber). Du sollst sagen, wo du für den Gewinn anders wählen würdest,
zum Beispiel weil der genannte Marktführer nicht der richtige Vergleich ist. Preise lassen sich später ändern.

### Karte gp-preis

**Frage:** Was kostet der Kalorienzähler (Arbeitsname GainPlate)?

**Hintergrund:** Bisher eingestellt: 5,99 € im Monat, 30,99 € im Jahr, 14 Tage Test; Tagebuch, Suche, Strichcode, Gewicht dauerhaft gratis, Foto nur im Test und Abo. Marktpreise (deutscher Store, November 2026): Cal AI (Foto-Kalorienzähler, direkter Vergleich) 34,99 € im Jahr, Monat laut Bericht 9,99 $; MacroFactor (Vorbild beim Umfang) 73,99 € im Jahr, 9,99 bis 12,49 € im Monat; Yazio (größter in Deutschland) 14,99 bis 83,90 € je nach Laufzeit; MyFitnessPal 49,99 bis 87,99 € im Jahr; Bulkr 6,99 € im Monat, 29,99 bis 39,99 € im Jahr. KI-Kosten je Foto etwa 0,5 Cent.

1. Rund 10 % unter Cal AI: 31,99 € im Jahr, 8,99 € im Monat
2. Rund 10 % unter MacroFactor: 66,99 € im Jahr, 8,99 € im Monat
3. Wie bisher: 30,99 € im Jahr, 5,99 € im Monat

Empfehlung A: Möglichkeit 1

### Karte wiederwert-preis

**Frage:** Was kostet Wiederwert (Foto, Preis-Orientierung, fertiges Inserat für Kleidung und Gebrauchtes)?

**Hintergrund:** Bisher entschieden: 39,99 € im Jahr, 4,99 € im Monat, 7 Tage Test, Grenze 25 Auswertungen am Tag und 150 im Monat. Marktpreise: SellRaze (größter, 45.000 Bewertungen USA, 242 Deutschland) 8,99 bis 39,99 € im Monat, 44,99 bis 99,99 € im Jahr, Einstellen nur mit Abo; ThriftAI 9,99 $ im Monat, 19,99 bis 49,99 $ im Jahr; Underpriced 9,99 $ im Monat, 59,99 $ im Jahr; RKFY (deutsch, klein) 4,99 bis 6,99 $ im Monat, 29,99 bis 39,99 $ im Jahr. KI-Kosten je Auswertung etwa 0,57 Cent; ein Vielnutzer an der Grenze 150 kostet 0,86 € im Monat.

1. Rund 10 % unter SellRaze: 39,99 € im Jahr, 7,99 € im Monat
2. Wie bisher: 39,99 € im Jahr, 4,99 € im Monat
3. Jahr 39,99 €, Monat 5,99 €

Empfehlung A: Möglichkeit 1

### Karte zk-preis

**Frage:** Was kostet Zutatenklar (Zutatenliste fotografieren, Halal-Prüfung mit Begründung)?

**Hintergrund:** Bisher entschieden: 19,99 € im Jahr, 2,99 € im Monat. Marktpreise (deutscher Store): Halal Scanner TagHalal (größter, 4.182 Bewertungen Deutschland, geschriebene Bewertungen nur 2,9) 4,99 € im Monat, 49,99 € im Jahr, mit Werbung; HalalChecker AI 3,90 € im Monat, 22,99 € im Jahr; HalalFoodScan 1,99 € im Monat, 34,99 € im Jahr; Mustakshif 0,99 und 2,99 € im Monat, 34,99 € im Jahr; Scan Halal 9,99 € im Monat. Nutzer klagen in dieser Nische über Abos; ein Einmal-Kauf wird gewünscht.

1. Rund 10 % unter TagHalal: 44,99 € im Jahr, 4,49 € im Monat
2. Mitte des Marktes: 29,99 € im Jahr, 3,49 € im Monat
3. Wie bisher: 19,99 € im Jahr, 2,99 € im Monat

Empfehlung A: Möglichkeit 1

### Karte fw-preis-grenze

**Frage:** Was kostet Fundwert (Flohmarkt- und Antik-Funde erkennen und einschätzen)?

**Hintergrund:** Bisher entschieden: 34,99 € im Jahr, 7,99 € im Monat. Marktpreise: AntiqSnap (größter, 31.500 Bewertungen USA, 403 Deutschland) 3,99 bis 44,99 € in vier Stufen; Curio 3,99 bis 35,99 €; Zophi Jahr 17,90 bis 34,99 €; FlohmarktDealer (deutsch) 4,99 € im Monat, 44,99 € im Jahr; AntiqueValue 3,99 € im Monat, 44,99 € im Jahr. Wochenabos sind in der Nische üblich und der häufigste Ärger; wir haben keins.

1. Rund 10 % unter AntiqSnap: 39,99 € im Jahr, 7,99 € im Monat
2. Wie bisher: 34,99 € im Jahr, 7,99 € im Monat
3. Jahr 39,99 €, Monat 4,49 € (10 % unter FlohmarktDealer im Monat)

Empfehlung A: Möglichkeit 1

### Karte fb-preis-grenze

**Frage:** Was kostet Fangbuch (privates Fangbuch für Angler mit Foto-Erkennung)?

**Hintergrund:** Bisher entschieden: 29,99 € im Jahr, 3,99 € im Monat. Marktpreise (deutscher Store): ALLE ANGELN (größter, 8.688 Bewertungen) 3,99 und 4,99 € im Monat, 27,99 und 34,99 € im Jahr; LogIT (bestes privates Fangbuch) 9,99 € im Jahr, 1,99 € im Monat oder 29,99 € einmalig; AngelStratege 17,99 € im Jahr; Fishbrain 89,99 € im Jahr. Unser eigener Marktbericht sagt: mehr als etwa 20 € im Jahr geht bei privaten Fangbüchern kaum durch.

1. Rund 10 % unter ALLE ANGELN: 24,99 € im Jahr, 3,49 € im Monat
2. Wie bisher: 29,99 € im Jahr, 3,99 € im Monat
3. Nah an den privaten Fangbüchern: 17,99 € im Jahr, 2,49 € im Monat

Empfehlung A: Möglichkeit 1

### Karte fa-name-preis

**Frage:** Was kostet das Fahrtenbuch (Arbeitsname Wegbuch; Fahrten automatisch erkennen, Daten bleiben auf dem iPhone)?

**Hintergrund:** Bisher entschieden: 44,99 € im Jahr, 5,99 € im Monat, gratis bis 15 Fahrten im Monat. Marktpreise: Driversnote (größter per Handy, automatische Erkennung, Daten in der Cloud) 14 € im Monat, 150 € im Jahr, gratis bis 15 Fahrten; Vimcar 22 bis 25 € im Monat, nur mit Stecker; Lexware 19,90 € im Monat; KFZ-Fahrtenbuch 4,19 € im Monat bei Jahreszahlung (etwa 50 € im Jahr); Meyer 9,99 € einmalig. Unsere App startet ohne die Aussage „vom Finanzamt anerkannt“ und ist neu; viele Nutzer setzen den Preis von der Steuer ab.

1. Rund 10 % unter Driversnote: 134,99 € im Jahr, 12,49 € im Monat
2. Zwischen den Lagern: 79,99 € im Jahr, 8,99 € im Monat
3. Wie bisher: 44,99 € im Jahr, 5,99 € im Monat (10 % unter dem günstigsten Cloud-Anbieter)

Empfehlung A: Möglichkeit 1

