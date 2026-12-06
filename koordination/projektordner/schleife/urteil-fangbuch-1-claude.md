# Urteil Fangbuch, Runde 1 (Claude statt Astra)

Stand 30.11.2026, 02:45 UTC. Geurteilt hat Claude Fable 5.2 nach dem Muster A bis G aus `qa/gegenlesen.py`. Anlass: Entscheidung des
Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“. Kosten: keine. Fangbuch ist der Champion der Familie 8 (Fund bestimmen und sammeln).

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Vor einer Freigabe braucht die App
ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `8b572457`, `Apps/Fangbuch/SOLL.md` mit Vorlagen-Blatt (LogIT, AngelStratege, Fangzeit, FishVerify), Gegenprüfung 80,7
(älterer Stand), sechs der vierzehn Bildschirmfotos. Kein Lauf mit echten Fotos.

## A. Urteil in drei Sätzen

Fangbuch hat die klarste eigene Idee im Bestand: Foto, Art und Regel in einem Schritt, und Grün gibt es nur mit bestätigter Art und selbst
gemessener Länge. Funktionen: ja, knapp. Bedienung: fast. Aussehen: fast, ruhig, aber ohne ein einziges Fischfoto auf den gezeigten
Bildschirmen. Ein Angler mit LogIT würde wegen der Ampel wechseln, wenn sein Bundesland geprüft ist; das gilt erst für fünf von sechzehn.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **nicht beurteilbar** (kein Lauf). Die Anlage ist besser als ein Chat: Merkmale, an denen die
   Art erkannt wurde, „Art stimmt“ oder „Andere Art wählen“, Regel aus fester Tabelle statt aus der KI.
2. Schneller und einfacher, Drumherum: **2.** Gewässer und Köder vorgewählt, Eintrag ohne Foto, Fangbuch, Rekorde, Beißzeiten, Jahresliste.
3. Beste Vorlage: **2.** Fast alle Zeilen gebaut; die Lücke sind elf Bundesländer.
4. Schmal, aber Spitzenklasse: **2–3.** Für Bayern ja, für Sachsen nein.
5. Aussehen: **3.** Sauber, aber blass: Fangkarte mit grüner Fläche und Kreis statt Fisch, Fangbuch und Rekorde ohne Vorschaubild, die
   Begrüßung eine Textliste. Der schwebende Knopf verdeckt auf vier Bildschirmen Inhalt.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** „Fang fotografieren“ ist überall da; auf „Am Wasser“ ist aber „Ohne Foto eintragen“ der
   größere Knopf.

## C. Bildschirm für Bildschirm

- `Fangbuch-1-begruessung.jpg`: drei Haken mit Text, der dritte ist ein langer Datenschutz-Absatz. Vorschlag: Kern-Baustein `.showcase` mit
  einem echten Beispiel (Hechtfoto, „Hecht, 78 cm, Schonmaß 50 cm, darf mit“), Datenschutz in einem Satz.
- `Fangbuch-2-plan.jpg`: Die erste Karte ist eine Warnung in Orange („Für Anderes Land haben wir die Regeln noch nicht geprüft“). Für das
  Vorzeige-Foto ist das der schlechteste Fall, und „Für Anderes Land“ ist kein Deutsch. Vorschlag: Beispieldaten auf Bayern, dann steht dort
  „Regeln für Bayern geprüft, Stand …“. Im Text bricht „fotogra-fieren“ um.
- `Fangbuch-3-am-wasser.jpg`: guter Aufbau. Zwei Dinge: Der große Knopf in der Karte heißt „Ohne Foto eintragen“, der Hauptweg „Fang
  fotografieren“ schwebt unten rechts über „Saisonziele“. Vorschlag: in der Karte beide Knöpfe, Foto gefüllt, ohne Foto als Umriss; kein
  schwebender Knopf auf diesem Reiter. „Gummifisch“ hat als einziger Köder kein Zeichen.
- `Fangbuch-4-fangkarte.jpg`: inhaltlich der beste Bildschirm. „Bitte nachmessen. Grün gibt es nur mit selbst gemessener Länge“ ist genau
  richtig, die Länge heißt „Geschätzte Länge“ und ist eine Spanne (Nr. 38 erfüllt, solange die Breite der Spanne begründet ist). Aber statt
  des Fischfotos steht eine grüne Fläche mit Kreis, obwohl das Soll gemeinfreie Beispielfotos nennt. Die rote Marke „Schonmaß 50 cm“ wird vom
  Knopf abgeschnitten. Und: Der Hauptknopf heißt „Ins Fangbuch eintragen“, die eigentliche Frage am Wasser („Darf er mit?“) ist erst nach dem
  Rollen zu sehen. Vorschlag: Ampel-Zeile ganz oben („Noch offen: bitte nachmessen“ / „Darf mit“ / „Zurücksetzen“), darunter gleich das Feld
  „Gemessen: __ cm“.
- `Fangbuch-5-fangbuch.jpg`: aufgeräumt. Es fehlt das Foto je Fang; das Siegel-Zeichen vor jedem Namen erklärt sich nicht (Art bestätigt?
  Länge gemessen?). Alle Beispiel-Fänge haben die Uhrzeit 10:55. „78 % zurückgesetzt“ ist gerechnet, in Ordnung.
- `Fangbuch-6-rekorde.jpg`: Vor manchen Längen steht ein kleines Maßband, vor anderen nicht. Vermutlich „selbst gemessen“. Dann mischen
  Rekord und „Schnitt“ gemessene und geschätzte Längen. Nach Nr. 38 dürfen Rekorde und Schnitt nur gemessene Längen zählen, geschätzte
  stehen daneben als „etwa“, ohne Rekord.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: alle Bundesländer (Fangzeit), Karte der Fangstellen (LogIT; bewusst nur lokal möglich), Gewicht. Unnötig übernommen:
nichts. Besser: Ampel mit ehrlichem „bitte nachmessen“, Ablaufdatum der Tabelle, Vereinsregel zählt strenger, alles privat, Fangbuch frei.

## E. Die zehn wichtigsten Änderungen

1. **Rekorde und Schnitt nur aus gemessenen Längen**; geschätzte als „etwa“ ohne Rekord; Zeichen mit Wort erklären. Mit Test (Nr. 38).
2. **Ampel-Zeile oben auf der Fangkarte**, direkt darunter das Feld für die gemessene Länge; Schonmaß-Marke nie verdeckt.
3. **Echtes Fischfoto** auf Fangkarte, im Fangbuch (Vorschaubild je Fang) und in den Rekorden (größter Fang mit Foto).
4. **Unsichere Art bleibt offen** (Nr. 37): Ohne „Art stimmt“ steht im Fangbuch, in Rekorden, Jahresliste und Teilen „Art nicht
   bestätigt“, und der Fang zählt in keiner Art-Statistik. Prüfen und mit Test belegen.
5. **„Am Wasser“**: Foto als gefüllter Hauptknopf in der Karte, „Ohne Foto“ als zweiter; kein schwebender Knopf über Inhalt.
6. **Begrüßung mit echtem Beispiel** (`.showcase`), Datenschutz in einem Satz.
7. **Beispieldaten**: Bayern statt „Anderes Land“, verschiedene Uhrzeiten, keine Silbentrennung in Wörtern.
8. **Weitere Bundesländer** in der Reihenfolge der Anglerzahl; je Land Quelle und Prüfdatum. Bis dahin beim Start ehrlich sagen, was die
   App in einem ungeprüften Land trotzdem kann (Fangbuch, Rekorde, eigene Vereinsregel als Ersatz).
9. **Nach dem Eintragen** der nächste Schritt: „Nächsten Fang fotografieren“ und „Fangkarte teilen“ (Bild mit Foto, Art, Länge, ohne Ort).
10. **Verwechslungsarten** nennen, wo die Regel davon abhängt (zum Beispiel Bachforelle und Regenbogenforelle): „Könnte auch … sein“, und
    dann gilt bis zur Bestätigung die strengere Regel.

## F. Nur am echten Gerät oder mit KI-Lauf zu beurteilen

Arten-Erkennung an nassen, zappelnden Fischen im Kescher und bei Dämmerung; ob geschützte Arten nie als „darf mit“ durchgehen (Sperrfehler);
Bedienung mit nassen Händen; Wetter-Abruf; Erinnerungen.

## G. Wo ich dem Prüfer widerspreche

Kein Widerspruch zu 80,7. Den verdeckenden Knopf führt der Prüfer als Sache des Kerns; ich sehe ihn auch bei der App, weil sie auf drei
Reitern einen schwebenden Knopf zeigt, der dort nicht nötig ist. Für den Inhaber offen: Aussagen zu Schonzeit und Schonmaß sind
Rechtsauskünfte auf Zeit; der Hinweis „maßgeblich ist der Erlaubnisschein“ muss am Ergebnis sichtbar bleiben.
