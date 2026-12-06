# Urteil Habgut, Runde 1 (Claude statt Astra)

Stand 30.11.2026, 10:40 UTC. Geurteilt hat Claude Fable 5.2 nach dem Muster A bis G aus `qa/gegenlesen.py`. Anlass: Entscheidung des
Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“. Kosten: keine. Habgut ist Geschwister-App in Familie 1 (Champion Wiederwert).

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Vor einer Freigabe braucht die App
ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `1c8c472a`, `Apps/Habgut/SOLL.md` mit Vorlagen-Blatt (Home Contents, Retinelle, Under My Roof), Gegenprüfung 71,4
(älterer Stand), fünf der zwölf Bildschirmfotos. Kein Lauf mit echten Fotos.

## A. Urteil in drei Sätzen

Habgut ist im Umfang die vollständigste Geschwister-App und hat einen echten Vorsprung vor Home Contents: ein Foto vom Raum, mehrere
Vorschläge zum Abhaken, Wert sauber getrennt in „eigene Angabe“ und „KI-Schätzung“. Funktionen: ja, knapp. Bedienung: fast. Aussehen: fast,
sachlich und passend, aber ohne ein echtes Foto. Der Satz „Habgut sagt nicht, ob deine Summe reicht“ ist genau richtig; zwei Reste von
Scheingenauigkeit bleiben (Spannen auf den Euro, „60 × Bücher“).

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **nicht beurteilbar** (kein Lauf).
2. Schneller und einfacher, Drumherum: **1–2.** Raumfoto, Serienaufnahme, Belege, Garantie, Suche, PDF, Tabelle, Sicherung, Schadensliste.
3. Beste Vorlage: **2.** Fast alle Zeilen gebaut.
4. Schmal, aber Spitzenklasse: **2.**
5. Aussehen: **3.** Ordentlich, aber blaue Fläche mit Kreis statt Raumfoto, Zeichen statt Fotos der Gegenstände, Knöpfe über Listenzeilen,
   umbrechendes Etikett „KI-Schät-zung“.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** Der Plan („4 Räume, ein Foto pro Raum“) ist der beste Einstieg aller Geschwister.

## C. Bildschirm für Bildschirm

- `Habgut-2-plan.jpg`: sehr gut. Sagt, was am Ende herauskommt, und führt zum ersten Foto.
- `Habgut-3-raumliste.jpg`: das Herzstück. Vier Mängel: (1) „Raum: Küche“, die Vorschläge sind Sofa, Fernseher, Bücherregal; Beispieldaten
  richten. (2) „60 × Bücher“ ist eine aus dem Foto gezählte Zahl, die genau wirkt (Nr. 38). Vorschlag: „etwa 60 Bücher“, Zahl antippbar.
  (3) Alle Vorschläge sind vorab angehakt, auch die mit „recht sicher“. Nach dem Fund bei Wiederwert sollte nur „sicher erkannt“ vorab
  angehakt sein; der Rest wird einzeln bestätigt. (4) Der Knopf liegt über der fünften Zeile, das Bild ist ein Platzhalter.
- `Habgut-4-uebersicht.jpg`: Trennung „eigene Angabe / KI-Schätzung“ und „Kaufpreise erfasst, Belege: 2“ ist vorbildlich. Aber
  „4.719 € – 7.459 €“ wirkt auf den Euro gerechnet, obwohl der größte Teil geschätzt ist. Vorschlag: Summen mit Schätzanteil runden
  („etwa 4.700 bis 7.500 €“), genaue Zahl nur bei „eigene Angabe“. „Nächster Schritt: Sicherung außerhalb der Wohnung“ ist stark.
- `Habgut-5-raum.jpg`: Die Kopf-Karte heißt auch im Raum „Dein Hausrat“; richtig wäre „Wohnzimmer, heutiger Neuwert“. Vier Aufnahme-Wege
  untereinander sind viel; „Weiteres Foto von diesem Raum“ als Knopf, die drei anderen unter „Andere Wege“.
- `Habgut-6-versicherung.jpg`: „entspricht bis zu 17 % der Summe“ mit dem Satz darunter ist ehrlich; die frühere grüne Entwarnung ist weg.
  „Schadensfall: Liste erstellen“ ist der Moment, für den die App da ist, und verdient einen eigenen Beleg-Bildschirm.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: ZIP mit Originalfotos, Abgleich über die eigene iCloud, Raster-Ansicht mit Fotos. Unnötig übernommen: nichts. Besser:
mehrere Einträge aus einem Raumfoto, Herkunft je Wert, Schadensliste, ehrliche Aussage zur Versicherungssumme, Export immer frei.

## E. Die zehn wichtigsten Änderungen

1. **Summen mit Schätzanteil runden** und mit „etwa“ zeigen, in Übersicht, Raum, Versicherung, PDF, Tabelle; genaue Beträge nur für eigene
   Angaben und Belege. Mit Test (Nr. 38).
2. **Gezählte Mengen aus dem Foto** als „etwa“, antippbar zum Berichtigen; im PDF steht „geschätzt“, bis der Nutzer die Zahl bestätigt.
3. **Nur sichere Vorschläge vorab anhaken**; unsichere bleiben offen, bis sie einzeln bestätigt sind, und zählen bis dahin in keine Summe.
   Mit Test (Nr. 37), wie `testBulkConfirmNeverTakesUnsureFactsIntoListing` bei Wiederwert.
4. **Im Bericht für den Versicherer** je Zeile die Herkunft des Werts (Beleg, eigene Angabe, Schätzung) und nie „Wert“ ohne Zusatz.
5. **Echte Beispielfotos** (Raum und Gegenstände), Vorschaubild je Eintrag aus dem Raumfoto ausgeschnitten.
6. **Beispieldaten stimmig** (Raum passt zu den Vorschlägen), Etikett bricht nicht um.
7. **Raum-Seite**: Titel der Karte mit Raumnamen, ein Hauptknopf, übrige Wege eingeklappt.
8. **Nichts liegt über Inhalt** (Knopf über Listenzeile, „Raum erfassen“ über Export).
9. **Bildschirmfoto der Schadensliste** und des PDF ergänzen; das sind die Kaufgründe und sie sind nirgends zu sehen.
10. **ZIP mit Originalfotos** zur Sicherung (Lücke im Vorlagen-Blatt).

## F. Nur am echten Gerät oder mit KI-Lauf zu beurteilen

Was die KI in einem echten, vollen Raum erkennt und was sie übersieht; ob Marken nie geraten werden; Serienaufnahme; Sicherung auf einem
zweiten iPhone; Druckbild des PDF.

## G. Wo ich dem Prüfer widerspreche

Die Zahl 71,4 stammt aus dem Stand mit der grünen Entwarnung, die behoben ist. Ich schätze den Stand auf 80 bis 84 und bitte um neue
Prüfung nach Fassung 3.2. Für den Inhaber offen: Aussagen rund um Versicherung dürfen keine Versicherungsberatung sein; der jetzige Satz
erfüllt das nach meiner Lesart, sollte aber vor dem Einreichen fachkundig gelesen werden.
