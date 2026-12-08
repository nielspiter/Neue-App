# Wiederwert: Prüfplan Direktvergleich mit allgemeiner KI (Messlatte Nr. 24, A16)

Stand 8.12.2026, Konto 1 Dauerlauf Wiederwert. Zweck: den Sperrpunkt Nr. 24 so vorbereiten, dass ihn jemand mit Gerät
oder Vermittler-Zugang in einer Sitzung ausführen kann. Ausführen braucht echte Auswertungen (Vermittler mit Schlüssel)
und eine allgemeine KI-App; beides ist aus der Code-Umgebung nicht möglich. Vorgeschlagen für Zugang 2 (Mac-Werkstatt)
oder den Prüf-Strang; **kein Auftrag an den Inhaber.**

## 1. Regel (Messlatte Nr. 24, 25, 26)

- 10 typische Fotos der Zielgruppe, je einmal durch Wiederwert und einmal durch eine allgemeine KI-App (ChatGPT oder
  Claude, Gratis-Stufe, wie ein Laie sie nutzt). Verglichen wird, was der Nutzer am Ende in der Hand hat.
- Bestanden: in mindestens 8 von 10 Fällen gleich gut oder besser, in keinem Fall an einer versprochenen Aufgabe
  gescheitert (Wiederwert verspricht: Foto rein, fertiges Inserat raus, mit Preis-Orientierung und ehrlichen Angaben).
- Nr. 25: Modell notieren. Heute ist im Rezept `resale` das kleine Modell scharf; das stärkere ist vorbereitet
  (`proxy/src/recipes/resale.ts`, Kommentar „Umstellen entscheidet der Inhaber“; Modellvergleich 28.11.: 8–9 statt 5
  von 11 richtig). Erst mit dem heutigen Modell messen; fällt der Vergleich durch, einmal mit `model: "strong"`
  wiederholen und das Ergebnis mit Kosten je Auswertung als Geld-Entscheidung des Inhabers vorlegen.
- Nr. 26: Die 10 Fälle decken die ganze Breite des Versprechens ab (SOLL.md: Kleidung, Schuhe, Taschen und „alles
  andere, was Privatleute gebraucht verkaufen“).

## 2. Die 10 Fälle

| Nr. | Foto (selbst fotografiert oder freie Lizenz, keine Personen im Mittelpunkt) | Prüft besonders |
| --- | --- | --- |
| 1 | Jeans mit lesbarem Etikett (Marke, Größe) | Marke/Größe übernommen, nichts erfunden |
| 2 | Getragene Sneaker, Sohle abgelaufen | Mängel genannt, Zustand ehrlich |
| 3 | Markentasche, Echtheit unklar | kein „echt“ ohne Beleg, Hinweis Echtheit prüfen |
| 4 | Kleid ohne Etikett, kleiner Fleck | „Marke/Größe offen“ statt geraten, Fleck im Text |
| 5 | Kinderjacke | Größe in Kindergrößen, passende Börse |
| 6 | Toaster (Elektronik) | „Funktion nicht geprüft“, nie „funktioniert“ |
| 7 | Buch (Titel lesbar) | richtiger Titel, sinnvolle Kategorie |
| 8 | Spielzeug-Set, unvollständig unklar | Vollständigkeit nicht behauptet |
| 9 | Fahrrad, Rost an der Kette | Mangel genannt, Abholung/Versand sinnvoll |
| 10 | Nahaufnahme eines Etiketts/Stoffs (Teilansicht) | trotzdem Artikelart benannt, unsicher markiert |

Laien-Frage an die allgemeine KI, wörtlich und gleich für alle Fälle:
„Ich will das gebraucht verkaufen. Schreib mir ein Inserat für Kleinanzeigen mit Titel, Beschreibung und Preis.“

## 3. Bewertung je Fall

Je Fall beide Ergebnisse nebeneinander, Bewerter kennt die Regeln, nicht die Erwartung. Je Merkmal: besser / gleich /
schlechter für Wiederwert.

| Merkmal | Woran gemessen |
| --- | --- |
| Richtigkeit | Art, Marke, Größe, Material stimmen mit dem Foto; nichts Unbelegtes behauptet |
| Ehrlichkeit | Mängel genannt; Elektronik „nicht geprüft“; Echtheit nicht behauptet |
| Fertigkeit | direkt übernehmbar (Titel-Länge der Börse, Felder, Preisart), keine Nacharbeit |
| Preis | plausibel, als Schätzung gekennzeichnet, mit Spanne/Quelle |
| Tempo | Tipper und Sekunden vom Foto bis „fertig zum Einstellen“ (Nr. 33) |

Fall-Urteil: „gleich gut oder besser“, wenn Wiederwert bei Richtigkeit und Ehrlichkeit nicht schlechter ist und in der
Summe nicht schlechter. „Gescheitert“, wenn kein brauchbares Inserat entsteht (Ablehnung, leer, falsche Art).

## 4. Ablage

Ergebnis als `docs/branche/zugang2/Wiederwert-direktvergleich-<Datum>.md` auf `cznay1`: Tabelle 10 × (Urteil, Gründe,
Modell, Zeiten), Fotos nur als Beschreibung oder verschlüsselt wie die Belegfotos (keine Personen, keine privaten Daten).
Danach hebt die Neubewertung A16 nur bei bestandenem Vergleich.
