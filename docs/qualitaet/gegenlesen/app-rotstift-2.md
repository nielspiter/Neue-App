# Urteil Rotstift, Runde 2 (Claude statt Astra)

Stand 29.11.2026, 18:35 UTC. Geurteilt hat Claude Fable 5.2 nach demselben Muster wie Astra (Abschnitte A bis G in `qa/gegenlesen.py`).
Anlass: Entscheidung des Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“ (OpenAI-Guthaben leer). Kosten: keine.

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Den wichtigsten Fund der ersten Runde
(offene Lesung erschien als falsch) hatte Astra gemacht, nicht Claude. Vor einer Freigabe braucht Rotstift ein Urteil eines anderen Modells.
Das kostet Geld und ist Sache des Inhabers.

Grundlage: Zweig sdktc6 `ddd4edf0` (gebaut und grün, noch nicht ganz im Sammelzweig), `Apps/Rotstift/SOLL.md` mit Gegenprüfung (83,3),
Astra-Urteil 1 (`app-rotstift-1.md`), neun der 24 Bildschirmfotos dieses Stands. Treffgenauigkeit des Lesens ist getrennt zu sehen (Testmodell).

## A. Urteil in drei Sätzen

Der schwerste Mangel der ersten Runde ist behoben: Eine unsicher gelesene Antwort bleibt jetzt in allen Ansichten offen, bis ein Mensch
entscheidet, und das ist besser gelöst als bei GradeUp oder ZipGrade. Funktionen: fast. Bedienung: fast. Aussehen: fast, mit eigenem,
stimmigem Charakter (Rot, Serifenschrift, Heft-Anmutung). Ein Elternteil würde bleiben; eine Lehrkraft mit einem Klassensatz noch nicht, weil
eine als unlesbar markierte Aufgabe die ganze Arbeit ohne Note lässt und nichts auf viele Arbeiten am Stück ausgelegt ist.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **3–4** (Testmodell, getrennt zu lesen). Deutsche Kinderschrift bleibt die schwache Stelle. Der
   Umgang mit Unsicherheit ist dafür deutlich besser als in jedem Chat.
2. Schneller und einfacher, Drumherum: **2–3.** Mappe, Lernstand, Fehler-Sammlung, Übungsblatt, Kinderansicht, PDF. Die Stoppuhr fehlt.
3. Beste Vorlage: **2–3.** 88 % Abdeckung. Es fehlt der Stapel für viele Arbeiten (ZipGrade) und die Übersicht je Kind oder Klasse.
4. Schmal, aber Spitzenklasse: **3.** Für Eltern nah dran. Für Lehrkräfte nicht.
5. Aussehen: **2–3.** Eigenständig und ruhig. Abzüge: drei rote Aufforderungen auf „Heute“, doppelte gelbe Karten im Ergebnis, schwebende
   Knöpfe über Text.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** Die Begrüßung mit dem angestrichenen Beispiel zeigt sofort, worum es geht.

## C. Bildschirm für Bildschirm

- `Rotstift-1-begruessung.jpg`: gut, das stärkste Begrüßungsbild der drei Apps. Kein Änderungsbedarf.
- `Rotstift-3-heute.jpg`: „Neue Arbeit fotografieren“ oben ist richtig. Darunter folgen aber noch „Diese Woche üben“ in gleichem Rot und
  gleicher Größe, „Geübt“ und die Karte „Als Nächstes“. Das sind vier Aufforderungen. Vorschlag: nur der Foto-Knopf gefüllt rot, „Diese Woche
  üben“ als Umriss-Knopf, „Geübt“ als Text-Link. Das Zeichen oben rechts erklärt sich nicht.
- `Rotstift-4-ergebnis.jpg`: Die Karte „Erst diese Stelle prüfen“ ist sehr gut: Ausschnitt, „So gelesen: 124“, Grund, zwei klare Knöpfe.
  Direkt darunter steht eine zweite gelbe Karte „Erst 1 Aufgabe prüfen“, die dasselbe noch einmal allgemein sagt. Vorschlag: zweite Karte
  streichen, solange die erste zu sehen ist.
- `Rotstift-4i-unlesbar.jpg`: „Als unlesbar markiert. Die Aufgabe bleibt offen, deshalb gibt es keine Note.“ Das ist ehrlich, lässt die
  Lehrkraft aber stecken. Vorschlag: dritter Weg „Ohne diese Aufgabe werten (5 von 5)“ mit sichtbarem Vermerk „1 Aufgabe nicht gewertet“ in
  Ergebnis, Kinderansicht und PDF.
- `Rotstift-4b-aufgaben.jpg`: klar, „Richtig wäre 144“ hilft. Der Knopf „Schließen“ liegt über dem Text „Foto und Abschrift vergleichen“.
  Vorschlag: feste Kopfleiste mit deckendem Hintergrund.
- `Rotstift-4f-fuerskind.jpg` und `Rotstift-4g-entschieden-richtig.jpg`: Ton stimmt, offene Stelle bleibt offen, nach der Entscheidung stimmt
  der Satz. Die Sterne sind unklar: bei „4 von 6“ stehen fünf Sterne da, bei „5 von 6“ sechs, und der leere Stern steht vorn. Vorschlag: immer
  so viele Sterne wie Aufgaben, in Reihenfolge der Aufgaben, offene Aufgabe als grauer Stern mit Fragezeichen. Oder Sterne weglassen.
- `Rotstift-6-lernstand.jpg`: Das Lernziel steht hier wortgleich wie auf „Heute“. Das Diagramm mischt alle Fächer in einer Linie. Vorschlag:
  Lernziel nur auf „Heute“, hier stattdessen Auswahl nach Fach und nach Kind.
- `Rotstift-6c-uebungsblatt.jpg`: zu dünn. Drei Aufgaben, Aufgabe 1 ohne Fragezeichen, die Tipps stehen auf dem Blatt und verraten den Weg.
  Vorschlag: zehn Aufgaben, die ersten drei mit Tipp, danach ohne, Platz für den Namen, Lösungen auf einem eigenen Blatt.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: viele Arbeiten hintereinander fotografieren und später durchgehen (ZipGrade, GradeUp), Übersicht je Kind oder Klasse,
Lösungsschlüssel einmal hinterlegen und auf alle Arbeiten anwenden. Unnötig übernommen: nichts. Besser: offener Zustand durch alle Ansichten,
Kinderansicht mit freundlichem Ton, Übungsblatt aus den eigenen Fehlern, Schwärzen vor dem Senden, alles nur auf dem iPhone.

## E. Die zehn wichtigsten Änderungen

1. **Dritter Weg bei „unlesbar“**: „Ohne diese Aufgabe werten“, mit Vermerk in allen Ansichten und im PDF (Nr. 37 gilt auch dafür).
2. **Eine Hauptaktion auf „Heute“**: nur „Neue Arbeit fotografieren“ gefüllt, alles andere leiser.
3. **Doppelte gelbe Karte im Ergebnis** entfernen.
4. **Übungsblatt** auf zehn Aufgaben, Tipps nur bei den ersten drei, Namensfeld, einheitliche Schreibweise.
5. **Sterne** eindeutig machen oder weglassen.
6. **Mehrere Arbeiten am Stück**: nach „Speichern“ den Knopf „Nächste Arbeit fotografieren“ anbieten, und in der Mappe „offene Lesungen“ über
   alle Arbeiten gesammelt abarbeiten.
7. **Lernstand** nach Fach und Kind wählbar, Lernziel dort nicht doppeln.
8. **Kopfleiste** deckend, damit „Schließen“ nie über Text liegt.
9. **Sende-Beleg** (was genau das iPhone nach dem Schwärzen verlässt) als ansehbares Bild vor dem Senden. Der Beleg am Gerät steht noch aus.
10. **Zeichen oben rechts** auf „Heute“ beschriften oder entfernen.

## F. Nur am echten Gerät zu beurteilen

Lesen echter Kinderschrift bei Küchenlicht. Tipper und Sekunden vom Start bis zum gespeicherten Ergebnis. Schwärzen mit dem Finger auf kleinem
Display. Drucken des Übungsblatts und des Korrekturbogens. Was nach dem Schwärzen wirklich gesendet wird.

## G. Wo ich dem Prüfer widerspreche

1. Der Prüfer wertet A12 jetzt als verdient. Ich stimme zu, mit einer Einschränkung: „unlesbar“ ohne Ausweg ist für Lehrkräfte ein Abbruch
   der Hauptaufgabe und gehört unter Nr. 33 (nächster Schritt angebunden) als offen geführt.
2. Dass es keine Ausschnitte je Aufgabe gibt, sehe ich wie der Prüfer nicht als Mangel, solange die Positionen nicht verlässlich sind.

Für den Inhaber bleibt unverändert die Rechtsfrage: Arbeiten von Kindern gehen zur Auswertung an einen KI-Dienst in den USA.
