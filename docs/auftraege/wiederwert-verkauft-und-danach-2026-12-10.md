# Wiederwert: „Verkauft und danach“ (sechste Runde, 10.12.2026)

Stand a9fd08c34, alle Schalter an. Nur aus dem Code gelesen, kein Gerät; „(unsicher)“ heißt aus dem Code geschlossen.

## Wichtigste Befunde

**Ehrlich**
- E1: Ohne gespeichertes Ziel nimmt die Einnahmen-Seite 100 € an (`OtherViews.swift:34`). Folge: „Noch 100 € bis zu deinem Ziel“, obwohl der Nutzer „kein Ziel“ gewählt hat. Im Profil ist das Ziel nicht mehr änderbar.
- E2: „Verkauft auf“ ist still mit dem KI-Vorschlag bzw. Vinted vorbelegt und zählt danach als „Angabe von dir“.
- E3: Im Verkaufs-Blatt sind nur Vinted, Kleinanzeigen und eBay wählbar; „andere / nicht angeben“ fehlt.
- E4: Die Ladenhüter-Mitteilung wird bei Verkauf, Löschen und Zurückstufen nicht abgesagt.
- E5: Ihr Text sagt immer „seit 14 Tagen“, auch wenn es länger ist.
- E6: „Antworten an Käufer“ ist auch bei verkauften Sachen kopierbar („Ja, das Teil ist noch da“).
- E7: „dort löschen“ öffnet die Seite zum Einstellen statt „Meine Anzeigen“.
- E8: Unklar, ob der Verkaufsbetrag vor oder nach Gebühren gemeint ist. Das Blatt bittet um die Auszahlung, die Fußnoten sagen „Gebühren nicht abgezogen“.
- E9: Ein Betrag mit Cent wird beim Vorbelegen auf ganze Euro gerundet.
- E10: Die Löschbitte klingt bei nur „übergeben“ sicherer, als die App es weiß.
- E11: Der Satz „Mindestens so viel wie die Orientierung“ steht auch bei ausgeschalteter Orientierung.
- E12: 0 € heißt „verkauft“ statt „verschenkt“.

**Eine Quelle**
- Q1: Es gibt zwei verschiedene Durchschnitte auf einer Seite.
- Q2: Wird von mehreren Stück eines verkauft, geht die gewählte Börse verloren; in „Erlös je Börse“ steht dann „Börse nicht angegeben“.
- Q3: Die Start-Kachel „Verkauft“ blendet den Wert mit der Preis-Orientierung aus, die Einnahmen zeigen ihn immer. Die Rundung ist uneinheitlich.
- Q4: „Inseratspreise“ werden ohne Stückzahl gerechnet.
- Q5: „€“ steht fest im Code; Währungen werden gemischt (unsicher).

**Nächster Schritt**
- N1: Die Einnahmen-Seite ohne Verkauf hat keinen Knopf.
- N2: Die Kachel „Verkauft“ ist nicht antippbar, und es gibt keinen Schritt „Verkauf eintragen“.
- N3: Verkaufen geht erst nach „Ist online? Ja“.
- N4: Nach „Abgeschlossen“ geht es nicht weiter, und offene Löschbitten verschwinden.

**Randwege**
- R1: Der gesperrte Knopf nennt keinen Grund.
- R3: Bei Menge über 1 kann ein Doppeltipp möglicherweise zwei Stücke abspalten (unsicher).
- R4: Zurücknehmen geht ohne Rückfrage und ohne Ansage, nach „verschickt“ gar nicht. Alte Werte bleiben stehen; ein abgespaltenes Stück wird beim Zurücknehmen zur zweiten Sache.

**Große Schrift und Vorlesen**
- A1: Zurücknehmen wird nicht angesagt.
- A2: Der Ring liest „€“ einzeln vor.
- A3: Die Monats-Säulen bei großen Schriften außerhalb der Bedienhilfen-Größen (unsicher).
- A4: Das Verkaufs-Blatt startet halb hoch (unsicher).

## Soll D: zeigbar nur aus vorhandenen Daten, jeweils „aus deinen Angaben“

- Erlös und Anzahl je Monat und je Börse (je Börse belastbar erst nach Behebung von E2/Q2).
- Dauer von „online bestätigt“ bis „Verkauf eingetragen“, nur Sachen mit beiden Zeitpunkten, mit Anzahl.
- Verkauft gegen noch offen.
- Erlös gegenüber eigenem Inseratspreis.
- Gewinn nur mit Einkaufspreis.
- Meistverkaufte Art nur aus bestätigter Art und ab etwa 3 Verkäufen.

Nicht zeigen:
- „laut Börse“ ohne Schlüssel.
- Echte Verkaufsdauer (es ist nur die Zeit zwischen zwei Eingaben).
- Gebühren oder Porto je Verkauf.
- Gewinn ohne Einkaufspreis.
- Prognosen und Ziele.
- Marktwert des Schranks als feste Zahl.

## Vorschlag Bündel (hinter der Vorschau)

- **N „Verkauf ehrlich und vollständig“** (`PreviewFlag.after`):
  - N-1: Ladenhüter-Mitteilung absagen und neu planen, echte Tage im Text.
  - N-2: Verkaufs-Blatt mit Pflichtwahl der Börse samt „Andere / nicht angeben“, Cent, Grund am gesperrten Knopf, „verschenkt“; das abgespaltene Stück behält die Börse.
  - N-3: „Verkauf zurücknehmen“ mit Rückfrage und Ansage; alte Werte leeren.
  - N-4: Antworten nur bis „online“, Löschbitte mit „Falls die Anzeige dort steht“, „dort löschen“ ehrlich benennen.
- **O „Einnahmen: eine Zahl, ein Weg“** (`PreviewFlag.earnings`):
  - O-1: ein Durchschnitt, einheitliche Rundung und Währung, Stückzahl, Start-Kachel unabhängig von der Orientierung.
  - O-2: der Ring nur mit wirklich gespeichertem Ziel.
  - O-3: nächste Schritte (Verkauf eintragen, Kachel antippbar, Weiter nach „Abgeschlossen“).
  - O-4: Rechnung nach Soll D.

## Entscheidungen des Inhabers

1. Sparziel-Ring ganz ersetzen oder nur mit gewähltem Ziel; Startfrage „monthgoal“ behalten?
2. Verkaufsbetrag: Kaufpreis oder Auszahlung?
3. willhaben, ricardo und tutti als „Verkauft auf“ zulassen, CHF, gemischte Währungen?
4. Zurücknehmen auch nach „verschickt“?
5. Feste Adressen „Meine Anzeigen“ je Börse (vorher prüfen)?
6. Verkaufsdatum wählbar?
7. Rückmeldung der Börsen nur mit eBay-Schlüssel und Ja.
