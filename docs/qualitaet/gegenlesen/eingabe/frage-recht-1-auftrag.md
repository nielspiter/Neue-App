# Gutachten-Auftrag: zweite Vorauswahl für offene Entscheidungen (Rechtstexte ohne Anwalt, Stand 4.12.2026)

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

Zusatz zur Ausgangslage: Der Inhaber hat am 4.12. gesagt, er will keine Anwälte als Standard und nicht „1.000 €
verblasen“; Standard-Rechtstexte und ein Abo für Rechtstexte findet er gut; mit dem starten, was keine teure Prüfung
braucht. Du gibst keine Rechtsberatung, sondern eine geschäftliche Einschätzung von Kosten, Nutzen und Restrisiko.

### Karte abnehmen-ohne-pruefung

**Frage:** Soll das Ziel „Abnehmen“ im Kalorienzähler wählbar sein, ohne dass vorher eine Kanzlei es geprüft hat?

**Hintergrund:** Abnehmen ist fertig gebaut und bisher ausgeschaltet (ein Schalter, jederzeit umkehrbar). Eingebaut sind: App nur ab 18, kein Abnehmen bei niedrigem BMI oder Essstörung in der Vorgeschichte, Start erst ab BMI 20, höchstens 0,5 kg je Woche, feste Kalorien-Untergrenze, Hinweis auf ärztlichen Rat, keine Belohnung fürs Unterschreiten. Ein interner, unabhängiger Prüfer (KI) hat Auflagen gemacht, die umgesetzt sind. Das Wort Abnehmen würde nirgends beworben: nicht im Store, nicht in Stichwörtern, Bildern, Bezahlseite, Begrüßung, Mitteilungen; keine Versprechen. Eine Kanzlei-Prüfung kostet nach Schätzung mehrere hundert bis über 1.000 € (Preise nur auf Anfrage) und dauert Wochen. Die großen Kalorienzähler am Markt bieten Abnehmen an. Restrisiko ohne Prüfung: Eine Aussage oder ein Hinweis könnte rechtlich angreifbar sein (Abmahnung, Nachbesserung auf Wunsch von Apple), und niemand vom Fach hat die Abgrenzung zum Medizinprodukt bestätigt.

1. Ja, wählbar, nicht beworben, ab 18, Schalter bleibt: Start im Januar mit allen Zielen, ohne Prüfkosten. Bei einem Einwand lässt es sich mit einem Schalter abstellen.
2. Abnehmen bleibt aus, bis eine Fachperson es angesehen hat: Kein Restrisiko beim Abnehmen, aber die App startet mit weniger Nutzen als die Konkurrenz.
3. Erst starten ohne Abnehmen und nach den ersten Einnahmen prüfen lassen: Prüfung wird aus Umsatz bezahlt, Abnehmen kommt Monate später.

Empfehlung A: Möglichkeit 1

### Karte rechtstexte

**Frage:** Woher kommen Datenschutzerklärung, Impressum und Nutzungsbedingungen für alle Apps?

**Hintergrund:** Jede App braucht eine Datenschutzerklärung und ein Impressum, dazu Nutzungsbedingungen. Apple stellt Standard-Nutzungsbedingungen für alle Apps kostenlos bereit. Texte anderer Apps zu kopieren ist keine gute Abkürzung: Sie sind urheberrechtlich geschützt und beschreiben fremde Datenflüsse, also oft falsch für die eigene App. Es gibt Generatoren (kostenlos) und Abos bei Anbietern, die Texte aktuell halten und teils bei Abmahnungen wegen ihrer Texte einstehen (nach Schätzung 10 bis 20 € im Monat für alle Apps zusammen, echte Preise noch nicht eingeholt). Die Apps speichern Nutzerdaten nur auf dem iPhone; Fotos gehen zur Auswertung an einen KI-Anbieter und werden nicht gespeichert. Der Inhaber sagte, ein Abo finde er gut.

1. Kostenlos: Apples Standard-Nutzungsbedingungen, Datenschutz und Impressum aus einem Generator, vom KI-Assistenten an die echten Datenflüsse je App angepasst: 0 €, aber niemand steht für die Texte ein und Pflege liegt bei uns.
2. Abo für Rechtstexte (etwa 10 bis 20 € im Monat): Der Assistent sucht zwei bis drei Angebote mit echten Preisen heraus, der Inhaber schließt selbst ab. Texte bleiben aktuell, je nach Anbieter mit Absicherung.
3. Kanzlei schreibt die Texte einmalig: Nach Schätzung mehrere hundert bis über 1.000 €, dafür auf die Apps zugeschnitten.

Empfehlung A: Möglichkeit 2

### Karte fahrtenbuch-steuer

**Frage:** Soll das Fahrtenbuch vor dem Start von einem Steuerberater angesehen werden?

**Hintergrund:** Die Fahrtenbuch-App (Arbeitsname Wegbuch) zeichnet Fahrten auf und erstellt eine Übersicht fürs Finanzamt. Ob ein Finanzamt ein elektronisches Fahrtenbuch anerkennt, hängt an Regeln (zeitnah, lückenlos, nachträgliche Änderungen sichtbar). Ein Steuerberater kostet nach Schätzung 200 bis 600 € für eine Durchsicht. Ohne Durchsicht dürfte die App nicht mit „vom Finanzamt anerkannt“ oder „finanzamtsicher“ werben, sondern nur mit vorsichtigen Aussagen wie „hilft dir, ein ordentliches Fahrtenbuch zu führen“. Restrisiko ohne Durchsicht: Eine Regel könnte fehlen, und Nutzer merken es erst bei einer Prüfung durch ihr Finanzamt; schwächere Werbeaussage als Konkurrenten.

1. Ohne bezahlte Durchsicht starten, vorsichtige Aussagen, Regeln aus den öffentlichen Vorgaben der Finanzverwaltung umsetzen: 0 €, schwächere Werbeaussage.
2. Durchsicht erst, wenn die App erste zahlende Nutzer hat: Prüfung aus Umsatz, danach stärkere Aussage möglich.
3. Durchsicht vor dem Start: 200 bis 600 €, stärkere Aussage von Anfang an.

Empfehlung A: Möglichkeit 2
