# Urteil Briefklar, Runde 1 (Claude statt Astra)

Stand 30.11.2026, 12:40 UTC. Geurteilt hat Claude Fable 5.2 nach dem Muster A bis G aus `qa/gegenlesen.py`. Anlass: Entscheidung des
Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“. Kosten: keine. Briefklar ist Geschwister-App in Familie 2 (Champion Rotstift).

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Vor einer Freigabe braucht die App
ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `ca916fea`, `Apps/Briefklar/SOLL.md` mit Vorlagen-Blatt (Brief verstanden, Levamio, Amtwise, Postklar), Gegenprüfung
50,7 (alter Stand), fünf der elf Bildschirmfotos. Kein Lauf mit echten Briefen.

## A. Urteil in drei Sätzen

Briefklar hat den richtigen Kern: Frist mit wörtlicher Stelle und Rechenweg, auf dem iPhone gerechnet, dazu Ablage mit dem dringendsten
Brief oben und geprüfte Hilfe-Seiten. Funktionen: fast (drei Lücken, die bisher auf den Kern warteten und jetzt baubar sind). Bedienung:
fast. Aussehen: fast, sachlich und ruhig, aber ohne eigenen Charakter. Der schwerste Punkt ist die Frist selbst: Sie steht groß und grün
da, bevor der Ankunftstag bestätigt ist, und derselbe Beispielbrief trägt auf zwei Bildschirmen zwei verschiedene Fristen.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **nicht beurteilbar** (kein Lauf). Die Anlage ist besser als ein Chat: Zitat, Rechenweg,
   Feiertage, Ankunftstag.
2. Schneller und einfacher, Drumherum: **2.** Ablage, Schritte je Brief, Kalender, Antwort-Bausteine, Vorlesen, zehn Sprachen, Hilfe.
3. Beste Vorlage: **3.** 73 % Abdeckung; Rückfragen, Schwärzen und PDF-Import fehlen.
4. Schmal, aber Spitzenklasse: **3.** Erst mit belegter Frist.
5. Aussehen: **3.** Ordentlich, aber austauschbar (Standard-Blau, Standard-Schrift). Die Begrüßung ist eine Textliste.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** „Als Nächstes“ mit Frist und Schritt ist richtig.

## C. Bildschirm für Bildschirm

- `Briefklar-1-begruessung.jpg`: vier Haken mit Text, der letzte ein langer Datenschutz-Absatz. Vorschlag: `.showcase` mit einem echten
  Beispielbrief und der einen Zeile „Bis 28. Dezember 412 € zahlen oder Einspruch einlegen“.
- `Briefklar-3-start.jpg`: gut. Die drei Zähler sagen wenig; der Platz gehört dem zweiten Brief. Die Leiste mit großem Mittelknopf passt.
- `Briefklar-4-ergebnis.jpg`: (1) Laut Soll steht „das Wichtigste in einem Satz ganz oben“. Auf dem Foto steht oben die Frage nach dem
  Ankunftstag, der Satz („Bis dahin 412,00 € überweisen oder Einspruch einlegen“) kommt erst in der Frist-Karte. (2) Die Frist steht groß
  mit grünem „noch 29 Tage“, obwohl der Ankunftstag nur vorgeschlagen ist und darunter klein „Die Frist ist geschätzt“ steht. Nach Nr. 37
  muss das offen aussehen: „voraussichtlich 28. Dezember“, grau oder gelb, bis „Datum stimmt“ getippt ist. (3) Zahlungsfrist und
  Einspruchsfrist sind rechtlich zwei Fristen mit eigener Rechnung; sie in einen Satz zu legen ist riskant. (4) Im Rechenweg fehlt ein
  Punkt („28. Dez. 2026 Das Ende fiel …“), und der Satz ist falsch herum: das Ende fiel auf den 26., deshalb gilt der 28.
- `Briefklar-3-start.jpg` gegen `Briefklar-4-ergebnis.jpg`: derselbe Steuerbescheid hat im Start „8. Dez., noch 9 Tage“, im Ergebnis
  „28. Dezember, noch 29 Tage“. Bei einer App, deren Wert die verlässliche Frist ist, darf das nicht einmal in Beispieldaten vorkommen.
- `Briefklar-4-briefe.jpg`: klar und brauchbar. „0/4 erledigt“ wäre als Wort verständlicher („4 Schritte offen“).
- `Briefklar-5-hilfe.jpg`: gut, besonders „Was tun, wenn ich eine Frist verpasst habe?“. Stand und Quelle der Beratungsstellen zeigen.

## D. Vergleich mit den Vorlage-Apps

Fehlt: Rückfragen zum Brief (Postklar), Abdecken von Name und Nummern vor dem Senden mit Vorschau (Amtwise), PDF und Bildschirmfoto statt
Kamera (Brief verstanden). Der Kern hat Schwärzen (`Capture/Redaction.swift`, bei Rotstift im Einsatz) und Nachfragen (bei Haarbild)
inzwischen. Unnötig übernommen: nichts. Besser: Frist auf dem Gerät gerechnet, geprüfte Antwort-Bausteine statt frei erfundener Briefe.

## E. Die zehn wichtigsten Änderungen

1. **Frist bleibt offen, bis der Ankunftstag bestätigt ist**: „voraussichtlich“, neutrale Farbe, in Ergebnis, Start, Liste, Kalender und
   Mitteilung; grün und fest erst nach „Datum stimmt“. Mit Test (Nr. 37).
2. **Mehrere Fristen getrennt**: Zahlung und Einspruch (oder Widerspruch) je eigene Zeile mit eigenem Zitat und Rechenweg. Fehlt das Zitat
   im Brief, steht „Frist im Brief nicht gefunden“ statt einer gerechneten Zahl (Nr. 38).
3. **Der eine Satz ganz oben**, die Frage nach dem Ankunftstag direkt darunter als kleiner Schritt.
4. **Beispieldaten stimmig**: gleicher Brief, gleiche Frist auf allen Bildschirmen; Rechenweg sprachlich richtig.
5. **Schwärzen vor dem Senden** mit dem Kern-Baustein einbauen, samt Vorschau „Das verlässt dein iPhone“.
6. **Rückfragen zum Brief** mit dem Nachfrage-Baustein des Kerns, drei Vorschläge zum Antippen.
7. **Unleserliche Stellen**: Wenn ein Betrag, ein Datum oder die IBAN unsicher gelesen ist, als „bitte am Brief prüfen“ markieren und nicht
   zum Kopieren anbieten, bis bestätigt.
8. **Begrüßung mit echtem Beispiel**, Datenschutz in einem Satz.
9. **Eigener Charakter** im Aussehen (eigene Akzentfarbe und Schrift für die Frist-Karte, etwa Stempel- oder Aktenanmutung), damit die App
   nicht wie ein Muster wirkt.
10. **Nach der Frist der nächste Schritt**: „In den Kalender“ und „Antwort vorbereiten“ als die zwei Knöpfe unter der Frist; Start-Zähler
    durch den zweiten Brief ersetzen.

## F. Nur am echten Gerät oder mit KI-Lauf zu beurteilen

Lesen echter, geknickter, mehrseitiger Briefe; ob Frist-Zitate wörtlich stimmen und nie erfunden sind (Sperrfehler: eine zu späte Frist
kostet Geld oder Rechte); Betrugs-Hinweise ohne Fehlalarm; Vorlesen; Kalender-Eintrag.

## G. Wo ich dem Prüfer widerspreche

Die Zahl 50,7 stammt aus dem Stand mit der falschen Datenschutz-Aussage; die Begrüßung sagt heute richtig, dass das Foto übertragen wird.
Bitte neu prüfen nach Fassung 3.2, insbesondere ob „Alles bleibt auf deinem iPhone“ überall verschwunden ist. Für den Inhaber offen:
Briefklar erklärt Behördenpost; die Grenze zur Rechtsberatung muss vor dem Einreichen fachkundig geprüft werden.
