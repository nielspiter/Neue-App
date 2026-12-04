# Gutachten-Auftrag: zweite Vorauswahl für offene Entscheidungen (Plan-Punkte und Entwürfe für Durchlauf 7, Stand 4.12.2026)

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

### Karte film-buendel

**Frage:** Wie sollen die Konkurrenz-Apps gefilmt werden (Fundwert, Fangbuch, Zutatenklar, Wiederwert)?

**Hintergrund:** des Inhabers Zeit ist der Engpass; ca. 2,6 Std je App. Begründung zu Empfehlung A: Ein Block spart Rüstzeit und Testabos; öffentliche Quellen decken laut Prüfung vom 3.12. Funktionen fast ganz, Bildschirme nur etwa zur Hälfte ab.

1. Ein Film-Block für alle Apps zusammen (ca. 30 Min, 12.12.)
2. Einzeln je App am jeweiligen Tag
3. Nicht filmen: Claude wertet nur öffentliche Quellen und Videos aus

Empfehlung A: Möglichkeit 1

### Karte geraetetest-ohne-niels

**Frage:** Sollen die iPhone-Tests vor dem Einreichen von der Inhaber gemacht werden oder nur maschinell?

**Hintergrund:** Jeder Tag Verzug: GainPlate ca. 110 €, Fangbuch ca. 40 €, Wiederwert ca. 14 € Gewinn (Schätzung). Begründung zu Empfehlung A: Kauf, Kamera und Teilen lassen sich im Simulator nicht sicher prüfen; Bündeln spart Wege, kostet höchstens 1–3 Tage bei einer App.

1. der Inhaber testet am geplanten Tag (ca. 20–40 Min je App)
2. der Inhaber testet gebündelt für zwei Apps an einem Tag
3. Ohne der Inhaber: nur Simulator und automatische Tests

Empfehlung A: Möglichkeit 2

### Karte zk-lexikon

**Frage:** Wer liest das Zutaten-Lexikon von Zutatenklar (Halal) gegen?

**Hintergrund:** App zeigt, ob Zutaten halal sind; Lexikon von Claude erstellt. Begründung zu Empfehlung A: Fehler bei religiösen Speiseregeln schaden dem Vertrauen stark; ein Gegenleser kostet wenig im Vergleich zum Risiko schlechter Bewertungen.

1. der Inhaber fragt eine kundige Person im Bekanntenkreis
2. Bezahlter Gegenleser (Kosten vorher genannt)
3. Ohne Gegenleser starten, deutlicher Hinweis in der App

Empfehlung A: Möglichkeit 2

### Karte ust-form

**Frage:** Wie meldet sich der Inhaber beim Finanzamt an (nach dem Gewerbe)?

**Hintergrund:** Geld und Recht: der Inhaber entscheidet selbst. Begründung zu Empfehlung A: Apple führt Umsatzsteuer in der EU selbst ab; ob Kleinunternehmer lohnt, hängt an erwarteten Einnahmen und Vorsteuer. Erst mit Zahlen entscheiden.

1. Kleinunternehmer (keine Umsatzsteuer, Grenze 25.000 € im Vorjahr / 100.000 € im laufenden Jahr)
2. Normal mit Umsatzsteuer
3. Erst rechnen lassen, dann entscheiden

Empfehlung A: Möglichkeit 3

### Karte repo-privat

**Frage:** Wann wird das GitHub-Projekt privat geschaltet?

**Hintergrund:** Bau-Lauf bisher 40–55 Min; MacBook baut mit, sobald privat. Begründung zu Empfehlung A: Öffentlich gibt es kostenlose Mac-Bauserver; vor dem Start schützt privat Code und Ideen.

1. Jetzt
2. Kurz vor dem ersten Store-Start (dann bauen eigener Mac / Xcode Cloud)
3. Erst wenn kostenlose Bau-Minuten nicht mehr reichen

Empfehlung A: Möglichkeit 2

### Karte gp-modell

**Frage:** Welches KI-Modell nutzt GainPlate zum Start?

**Hintergrund:** Kosten je Nutzer gegen ca. 5 $ Umsatz. Begründung zu Empfehlung A: Messung G-15 zeigte zu hohe Werte bei kleinen Portionen; Entscheidung nach Gemini-Lauf mit Zahlen. Bis dahin das günstige Modell.

1. Bisheriges günstiges Modell (Terra)
2. Gemini, falls der Messlauf kleine Portionen besser trifft
3. Teureres Modell nur für schwierige Fotos

Empfehlung A: Möglichkeit 1

### Karte e-gewerbe-form

**Frage:** In welcher Form soll das Geschäft starten?

**Hintergrund:** Für den Store-Verkauf in der EU braucht Apple einen Nachweis über das Gewerbe. Ein Einzelgewerbe geht schnell und billig, eine UG schützt dein Privatvermögen, braucht aber Notar, Handelsregister und Bilanz. Per Post statt online: EU-Verkauf ca. 13 Tage früher, Gewinn nach Kosten ca. +880 € (Schätzung, halber Umsatz aus der EU). UG statt Einzelgewerbe: EU-Verkauf ca. 3 bis 5 Wochen später, dazu Gründungs- und Steuerberaterkosten. (Kosten und Dauern sind Schätzungen. Sitz in Deutschland. Der Inhaber möchte seine Wohnanschrift nach Möglichkeit nicht öffentlich zeigen.)

1. Einzelgewerbe jetzt per Post (ab 7.12.): Ca. 32 € Gebühr, ca. 3 Tage. EU-Verkauf etwa 2 Wochen früher als online ab 16./17.12. Du haftest persönlich. Später in eine UG umwandeln geht.
2. Einzelgewerbe online ab 16./17.12.: Gleiche Kosten, aber Apples Händlerprüfung fällt in die Feiertage. EU-Verkauf erst ca. Anfang Januar.
3. Gleich eine UG gründen: Geschätzt 300 bis 800 € Gründung (Notar, Handelsregister) plus laufend Buchführung mit Bilanz (Steuerberater geschätzt 1.000 bis 2.000 € im Jahr). Dauer geschätzt 2 bis 4 Wochen. EU-Verkauf eher Mitte bis Ende Januar.

Empfehlung A: Möglichkeit 1

### Karte e-anschrift

**Frage:** Welche Anschrift zeigen Apple und die Datenschutzseiten öffentlich?

**Hintergrund:** Apple zeigt in der EU Anschrift, Telefon und E-Mail auf der Store-Seite. Dieselbe Anschrift steht im Impressum und auf den Datenschutzseiten aller Apps. Kommt sie später als 17.12., verschieben sich Wiederwert und Zutatenklar; zusammen ca. 20 € Gewinn je Tag (Schätzung). (Kosten und Dauern sind Schätzungen. Sitz in Deutschland. Der Inhaber möchte seine Wohnanschrift nach Möglichkeit nicht öffentlich zeigen.)

1. Geschäftsadresse über einen Dienst mieten: Deine Wohnanschrift bleibt privat. Kosten geschätzt 10 bis 30 € im Monat; ich vergleiche 2 bis 3 Anbieter mit echten Preisen, bevor du buchst.
2. Meine Wohnanschrift: 0 €. Sie ist dann im App Store und auf den Webseiten für alle sichtbar.
3. Postfach: Günstig, aber ob Apple und das Impressum ein reines Postfach annehmen, ist nicht geprüft. Ich prüfe das zuerst.

Empfehlung A: Möglichkeit 1
