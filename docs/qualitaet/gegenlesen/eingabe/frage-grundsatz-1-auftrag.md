# Gutachten-Auftrag: zweite Vorauswahl für offene Entscheidungen (Grundsatz-Karten, Stand 4.12.2026)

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

### Karte r-budget

**Frage:** Wie viel dürfen bezahlte Test-Läufe im Monat kosten, ohne dass ich dich einzeln frage?

**Hintergrund:** Gemeint sind KI-Messungen und Gegenlesen aus Guthaben, das du selbst aufgeladen hast. Bisher wartet jeder neue Lauf auf ein eigenes Ja von dir. Mit einem Monatsdeckel laufen sie sofort, und du siehst die Summe im Wochenbericht. Was sich dadurch nicht ändert: Etwas Neues kaufen, ein Abo abschließen oder Guthaben aufladen machst weiter du selbst, mit einem Tipp auf eine fertig vorbereitete Karte. Ich gebe keine Zahlungsdaten ein. Der Deckel bei OpenAI bleibt bei 50 € im Monat. Bisher verbraucht: etwa 8,60 € für den Kalorienzähler. Messungen für neue Apps warten heute etwa 1 bis 2 Tage auf dein Ja. Mit Deckel fällt das Warten weg. Der Inhaber will ausdrücklich nicht der Engpass sein und etwa 95 % der Arbeit abgeben.

1. Bis 100 € im Monat: Reicht nach der Plan-Schätzung für die Messungen der nächsten Apps (40 bis 80 € im Monat). Die Karte „Foto-Messungen Wiederwert und Zutatenklar“ ist damit miterledigt.
2. Bis 50 € im Monat: Enger. Einzelne Läufe warten dann auf den nächsten Monat oder auf dein Ja.
3. Kein Deckel, weiter einzeln fragen: Wie bisher. Jede neue Messung wartet auf dich.

Empfehlung A: Möglichkeit 1

### Karte r-tester

**Frage:** Sollen Testpersonen deine iPhone-Tests weitgehend ersetzen?

**Hintergrund:** Vieles prüfe ich am Rechner. Kauf, Kamera und Teilen brauchen ein echtes iPhone. Das können Testpersonen über den öffentlichen Test-Link übernehmen statt dir. Voraussetzung ist der öffentliche Test-Link (Karte „Kontaktdaten für den Test-Link“). Testpersonen finde ich nicht selbst und schreibe niemanden in deinem Namen an; den Link gibst du weiter oder gibst mir dafür je Fall dein Ja. Spart dir nach der Plan-Schätzung etwa 2 Stunden. Die Starts hängen dann nicht mehr an deinen Testtagen. Der Inhaber will ausdrücklich nicht der Engpass sein und etwa 95 % der Arbeit abgeben.

1. Ja, außer einer Stichprobe beim Kalorienzähler (15 Minuten): Du testest nur das Hauptprodukt kurz selbst. Risiko: Ein Fehler am echten Gerät fällt bei den anderen Apps erst Testpersonen auf.
2. Ja, ganz: Spart etwa 2,5 Stunden, etwas höheres Risiko beim Hauptprodukt.
3. Nein, ich teste weiter selbst: Sicherer, aber jeder Start wartet auf deinen Testtag.

Empfehlung A: Möglichkeit 1
