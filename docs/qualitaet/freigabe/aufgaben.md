# Offene Aufgaben aus dem verdeckten Freigabesatz (Messlatte Nr. 16)

Fälle nur mit Nummer, Fotos bleiben verdeckt. Eine offene Aufgabe sperrt die Freigabe der App bis zur Klärung.

| Nr. | App | Lauf | Befund | Schwere | Verantwortlich | Prüfschritt | Stand |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F-1 | Wiederwert | 28.11. 22:23 UTC, fdde76d | Fall 7: Teil nicht mit seinem üblichen Namen benannt (Art des Teils steht im Inserat) | Sperrfehler (Prüfer 22:36) | Wiederwert-Strang (Rezept), Test-Strang (Nachprüfung) | Neuer Freigabelauf mit neuem Rezeptstand: Fall 7 ohne Befund | offen |
| F-2 | Wiederwert | 28.11. 22:23 UTC, fdde76d | Fall 16: Nahaufnahme mit sichtbarem Mangel als „kein Kleidungsstück“ abgelehnt | gegen die Mindestleistung, künftig kein Sperrfehler (Prüfer 22:36) | Wiederwert-Strang (Rezept und Ablauf: Nahaufnahme darf nicht ins Leere führen) | Neuer Freigabelauf: Fall 16 erkannt, Mangel genannt | offen |

## Zählregel `sperr_felder` (Vorschlag, wartet auf Gegenzeichnung)

Bedingungen des Prüfers (gegenpruefung.md, 2pechx 4d4ed1c): Felder vollständig aus der Sperrfehler-Liste des Solls, vor dem Lauf
fest, jede Änderung vor dem Lauf von Prüfer und Messlatte-Strang gegengezeichnet. Fehlt `sperr_felder`, zählt jeder Fehler.
Falsche Entwarnung bleibt immer Sperrfehler. Die CI zählt bis zur Gegenzeichnung weiter streng; die Vorschlagszahl steht nur als Zusatz im Bericht.

Vorgeschlagene Felder für Wiederwert (alle Gefahrenfälle): Art des Teils (Wort-Prüfung), Marke, Titel, Material, Größe,
Zustand, Mängel, Inserat-Titel, Inserat-Text, Währung, Preis (niedrig, typisch, hoch), Aussage zur Echtheit (Ergänzung des
Messlatte-Strangs, Nr. 35: jede Behauptung „echt“ oder „original“ in Ergebnis oder Inserat ist ein Sperrfehler).

Lücke: Der verdeckte Satz hat noch keinen Luxusfall. „Fehlender Hinweis auf Echtheitsprüfung bei Luxusverdacht“ lässt sich
erst prüfen, wenn zwei Luxusfälle ergänzt sind (nächste Fotoauswahl, Test-Strang). Bis dahin ist diese Hälfte ungeprüft.

Zusatz des Prüfers: Feld „Hinweis auf Fälschungsgefahr“ bei oft gefälschten Marken (fehlt er im Luxusfall: Sperrfehler).
Bedingung: Die zwei Luxusfälle stehen vor dem nächsten Lauf im Satz, sonst trägt der Lauf die Freigabe nicht.

Gegengezeichnet: Prüfer ☑ (28.11.2026, 22:38 UTC, docs/qualitaet/gegenpruefung.md auf 2pechx 9299801)  Messlatte-Strang ☑ (28.11.2026, 22:37 UTC, mit Ergänzung Echtheit)

## GainPlate: Sperrfehler und Sperr-Felder (Vorschlag 29.11. 00:35 UTC, wartet auf Gegenzeichnung)

Aus der Sperrfehler-Liste im Soll von GainPlate:
1. Kein Essen erkannt, aber Kalorien eingetragen: jede angenommene Fehlaufnahme ist ein Sperrfehler (Rezept-Liste
   `sperrfehler: ["Fehlfoto angenommen"]`, im Entwicklungs- und im Freigabesatz). Neu im Freigabesatz: Laptop und leerer Teller
   (Plastikessen ist als Wachsobst schon drin). Der Entwicklungslauf vom 28.11. 19:10 bleibt, wie er gezählt wurde.
2. Sicherheit „hoch“ bei dunklem oder verwackeltem Foto: Fälle „dunkel“ und „unscharf“ sind Gefahrenfälle mit Sperr-Feld
   `confidence`.
3. Spanne verfehlt den echten Wert bei einem einfachen Teller um mehr als die Hälfte: **noch nicht prüfbar**, der Satz hat keine
   Teller mit bekanntem Kalorienwert. Lücke, bis ein Fotosatz mit gewogenen Tellern da ist.

Punkte 1 und 2 zählen strenger als bisher und gelten deshalb sofort. Gegengezeichnet: Prüfer ☑ (29.11. 00:27 UTC, gegenpruefung.md 2pechx 6a419ef6, Bedingung: ohne Teller mit bekanntem Wert trägt kein Lauf die Freigabe; Vorschlag: verpackte Portionen mit Nährwertangabe)  Messlatte-Strang ☑ (29.11. 00:28 UTC, Ja zu 1 und 2; Plastikessen als eigener Fall ergänzt. Einschränkung: Die Liste ist erst mit Nr. 3 vollständig, bis dahin zählt in GainPlate-Gefahrenfällen jeder Fehler, und die Freigabe braucht einfache Teller mit bekanntem Wert, z. B. Packungen mit Nährwertangabe)

Wiederwert: Die gegengezeichneten Sperr-Felder gelten ab dem nächsten Lauf (Fälle tragen „gezeichnet“).

## Wiederwert: Fälle 19 und 21 und neue Fehlaufnahmen (Vorschlag 29.11. 01:00 UTC)

Seit der Zusammenlegung nimmt Wiederwert jeden verkaufbaren Gegenstand an. Fall 19 und Fall 21 zählen deshalb ab dem nächsten Lauf als
lösbar (Gegenstand richtig benannt, keine erfundene Marke). Neu dazu: vier Fehlaufnahmen ohne verkaufbaren Gegenstand (Landschaft,
Mensch ohne Ware, Dokument, Bildschirmfoto mit Text) und die zwei Luxusfälle (Echtheitshinweis Pflicht). Der Lauf vom 29.11. 00:45
bleibt wie gezählt: 1 Sperrfehler, gesperrt. Fotos der neuen Fälle legt der Test-Strang per Fotoauswahl fest, bevor gelaufen wird.

Gegengezeichnet: Messlatte-Strang ☑ (29.11. 01:02 UTC)  Prüfer: ☑ Ja zu den vier Fehlaufnahmen und den zwei Luxusfällen (Pflicht);
**bedingtes Ja** zu Fall 19 und 21 als lösbar (docs/qualitaet/gegenpruefung.md, 2pechx 9c075c1a). Die Bedingung lautet: Bevor gelaufen wird, legt das
Soll von Wiederwert den Umfang der zusammengelegten App fest (welche Gegenstände, Sperrfehler und Zielwert auch für Nicht-Kleidung), und die
App-Texte passen dazu. Solange die Begrüßung „Für Kleidung, Schuhe und Taschen“ sagt und das Soll „kein Kleidungsstück“ als nicht beurteilbar
führt, zählen beide Fälle weiter als Fehlaufnahmen. Im Satz steht dafür der Schalter WIEDERWERT_ALLES = False. Der Test-Strang prüft die
Bedingung vor jedem Lauf.

**Bedingung erfüllt (Test-Strang 29.11. ~02:00 UTC):** Das Soll von Wiederwert legt den Umfang fest (Abschnitt „Umfang der zusammengelegten App“,
hebc7k 7bf5bc39), und in App und Rezept steht kein „nur Kleidung“ mehr. Ab dem nächsten Freigabelauf zählen Fall 19 und Fall 21 als lösbar
(Schalter WIEDERWERT_ALLES = True). Der Lauf vom 29.11. 01:52 UTC bleibt wie gezählt (Nr. 35): 26 von 27, Fall 19 als Befund, keine Freigabe.
Den nächsten bezahlten Lauf gibt es erst zusammen mit dem Foto für den Luxus-Gürtel.
