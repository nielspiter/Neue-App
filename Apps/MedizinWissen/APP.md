# Medizin-Wissen (Arbeitsname „Lernvisite“)

Foto rein: eigenes Lernmaterial (Skript, Folie, Lehrbuchseite). KI-Auswertung raus: Karteikarten und Prüfungsfragen mit Erklärung und Quelle.
Lernen mit Wiederholung im Abstand und Prüfungs-Fahrplan. Keine Diagnose. Zielgruppe: Medizin- und Pflege-Studierende, Azubis in Gesundheitsberufen.
Leitbild AMBOSS (LEITBILD.md), Soll SOLL.md. Zweig claude/medizinwissen-leitbild. Projekt-id medizinwissen.

## Gestaltung und Aufbau (Meisterbau, 25.12.2026)
Idee: Das eigene Skript fragt ab. Auf dem Foto der Seite liegt über jeder Antwort ein grüner Klebestreifen; abziehen deckt auf, darunter bleibt der Textmarker.
Palette.swift: kühles Papier, Tinte für alle Handlungen. Jede Auszeichnung hat auf allen Seiten genau eine Bedeutung (26.12.2026): sattes Grün = verdeckt,
hochstehendes Ende = jetzt gefragt; Grau = verdeckt, noch nicht gefragt; heller Marker = gewusst oder aufgedeckt; rotes Kreuz = falsch; durchgestrichen und blass = ausgeschlossen. Rot sonst nur „bitte prüfen“.
- ScriptPage.swift: Seite, Streifen, Ausschnitt in voller Deckung aus ganzen Zeilen (`PageWindow`, kein Schleier), Belegzeile unter Fallfragen (`SourceLine`),
  Dunkelmodus (bis die Seite umgerechnet ist, steht das Foto vorläufig getönt da, nie eine leere Fläche; das Blatt wird umgekehrt, der Tisch ringsum nur gedämpft). Ganze Seiten bleiben Fotos mit Tisch und Licht (`SheetView`,
  klein `PageTile`/`PageRow`), Ausschnitte sind ohne Tisch und mit aufgehelltem Papier (`PagePhoto.evened`). Eine Runde endet mit den aufgedeckten Antworten,
  aus dem Skript ausgeschnitten, und ihrem nächsten Tag (`FoundPiece`); eine Prüfung mit der falschen Frage direkt unter dem Ergebnis. Lernplan: eine durchgehende Zeitleiste von heute (gefüllter Punkt) bis zur Prüfung, kleine Punkte sind Wochen. Beim Lernen ist nur die gesuchte Stelle grün, andere heute oder in der Runde noch offene sind grau verdeckt (neue Gestaltung: stille Lücken in Papierfarbe mit feiner Linie, `PageMark.Look.blank`). Knopfbereiche unten sind deckend.
- Places.swift: sucht auf dem iPhone die Wörter der Antwort in der zitierten Zeile (`SourceFinder.place`). Kein gemeinsames Wort = ganze Zeile, Zeile nicht gefunden = keine
  Stelle, die Frage steht dann allein. Geraten wird nie. Karten und Fallfragen unter denselben Wörtern teilen einen Streifen; gezählt werden überall Fragen, nicht Stellen.
  Ältere Skripte holen die Suche beim ersten Öffnen nach. Nach einer geänderten Frage oder Antwort sucht die App die Stelle neu.
- Evidence.swift: vergleicht auf dem iPhone Zitat und Zahlen der Antwort mit der erkannten Zeile. Fehlt sie oder weicht eine Zahl ab: „bitte prüfen“, auch in der Anki-Ausgabe; ein nicht gefundenes Zitat wird nie als Fundstelle gezeigt.
- PatientFields.swift: Stichwörter der Schwärzung. Ein Feld zählt nur mit Doppelpunkt, folgender Zahl oder am Zeilenanfang vor Vor- und Nachname; steht es allein, wird der Eintrag daneben oder darunter mit überdeckt. Grenzen: Name und Datum ganz ohne Feldwort werden nicht erkannt; „Patient: 65 J.“ in einer Fallgeschichte wird schwarz.
- LearnRound.swift: Was in der Runde noch kommt, bleibt auf der Seite und im Quellenblatt verdeckt. Unfinished.swift: laufende Prüfung und ungespeichertes Ergebnis überstehen einen Neustart.
- Menü: Lernen · Üben · Foto · Skripte · Ich (Leiste `.quiet`). Eigene Begrüßung (WelcomePage), danach eigener Fragebogen (PlanQuestions: der Lernplan als Seite,
  jede Frage eine verdeckte Stelle; grün = gefragt, grau = kommt noch, Marker = beantwortet, antippbar) und Lernplan. Der Kern übernimmt ab dem Lernplan.
- Neue Gestaltung (`LookVariant.bold`): Der Start ist schon die erste offene Frage (BoldQuestion.swift, `TodayQueue`, `PageRows`): Frage, Ausschnitt, „Aufdecken“ (danach rückt die Frage nach oben, wenn die Antwort sonst nicht ins Bild passt). Aufdecken,
  Antippen oder Abziehen öffnet ohne Übergang LearnView, dort wird wie immer bewertet und gezählt. Minuten, Prüfungstag, Skripte, „Gezielt üben“, „Zuletzt sicher gewusst“ und Woche stehen darunter. Der Ausschnitt zeigt auf jedem iPhone nur den Abschnitt der gefragten Zeile (`PageRows.block`), so groß, wie dessen längste Zeile es zulässt, als Blatt mit klaren Kanten, dessen Zeilen genau unter der Frage beginnen (`QuestionWindow`). Freie Höhe verteilt sich über die Seite (`FreeSpace`, `FoldStack.spread`); der Hinweis „keine Diagnose“ steht unter dem Ausschnitt, und nur wenn er dort nicht sicher ins erste Bild passt, über dem Knopf. Stille Lücken nehmen die Farbe des Papiers aus dem Foto (`PaperTone`). Nach dem Aufdecken haben Seite, Antwort und Fundstelle zusammen Platz. „Deine Skripte“ stehen auf hohen iPhones unter einer Linie mit im ersten Bild: zwei je Reihe mit kleinem Bild, Name und Termin (`deckShelf`, `DeckThumb`: naher Ausschnitt um die erste gefragte Zeile; ohne Bilder wirkte die Liste im Gerätevergleich wie nackter Text), so viele Reihen, wie ganz hineinpassen (`FoldStack.shelf`), sonst beginnen sie darunter. Auf dem SE steht die Frage allein, eine kurze dafür größer. Nichts mehr offen: „Für heute bist du fertig.“, wie viele Fragen heute beantwortet sind, und die zuletzt geübte Stelle mit ihrer Frage darüber („Heute geübt: …“), sonst die nächste („Als Nächstes dran: …“, `TodayQueue.finished`); die Skripte stehen mit im Bild, wenn sie ganz hineinpassen.
- Lernen (StartView): von der Seite mit der ältesten offenen Stelle nur die Zeilen um die nächste Frage; darunter die Skripte als kleine Seiten mit nächstem Termin (größte Schrift: Zeilen), am Knopf nicht angeschnitten (`FoldStack`). LearnView: Streifen ziehen oder „Aufdecken“, drei gleiche Knöpfe mit dem echten nächsten Termin;
  Fallfrage mit zweitem Versuch, ausgeschlossene Antworten sind durchgestrichen und blass (auch in der Prüfung auf Zeit). Nach der Antwort bleiben nur die eigene und die richtige stehen, darunter zieht sich an der Skriptstelle der Streifen ab (ohne Stelle bleiben alle Antworten). Unter den Antworten liegt die richtige als Buchstabe unter einem grünen Streifen (`SolutionStrip`): Er löst sich nach der letzten Wahl; wer ihn vorher abzieht oder antippt, hat die Frage nicht gewusst. In der Prüfung bleibt er bis zum Abgeben liegen.
  Nach der ersten falschen Antwort steht „Nicht ganz. Noch ein Versuch.“ sofort oben, die falsche Wahl ist ganz rot (Kreis, Text, Kreuz), und statt des Buchstabens liegt
  darunter „Hier steht es in deinem Skript“: der Ausschnitt mit der verdeckten Stelle. Was sonst im Wortlaut der richtigen Antwort auf der Seite steht, ist grau verdeckt (`ScriptHint`, PageSections.swift); ohne Stelle bleibt der Buchstabe unter dem Streifen.
- Ausschnitte auf der Startseite und nach einer falschen Antwort beginnen mit der Überschrift des Abschnitts (`SourceFinder.sections`: größerer Zeilenabstand); steht sie zu weit oben, wie bisher. Unter dem Ausschnitt der Startseite steht die Frage zum grünen Streifen; Antippen beginnt mit ihr.
- Neue Seite (ResultView): Streifen antippen prüft, Zeile antippen macht eine neue Karte; darunter alle Fragen als Liste.
- Lernen = für heute ausgesucht, Üben = frei gewählt oder auf Zeit. Üben: Umschalter „Frei / Auf Zeit“, bei „Frei“ die Skripte als Fotos (antippen wählt eines aus) und eine Zeile „Auswahl“ mit Fach, Skript, Lernstand und Art, unten ein Startknopf. Prüfungsergebnisse stehen als Reihe über die ganze Breite (Marker = richtig, Kreuz = nicht richtig). Auf Zeit: 90 s je Fallfrage, ab 5 Fragen. Skripte: Vorschau der Seiten, Suche, Skript ohne Foto, Anki-Ausgabe.
- Ich: Tage bis zur Prüfung, Fragen je Tag (heute grün verdeckt, später heller Marker), Unterseiten für Tagesziel, Erinnerung, „Was dir schwerfällt“, Abo/Datenschutz/Hilfe.
- Eigene Bezahlseite (TintaPaywall) über `\.paywallPage` im Kern. Gratis: 3 Auswertungen insgesamt und 1 Prüfung auf Zeit; Lernen und Üben immer gratis.
Wiederholung: Repetition.swift, Abstände 0/1/3/7/14/30/60 Tage, vor der Prüfung verkürzt. Der Lerntag wechselt um 4 Uhr; Termine sind Kalendertage und bleiben es auf Reisen.
Daten: Foto geht zur Auswertung an den Proxy (Rezept medizinwissen.ts, Patientenfelder werden vorher geschwärzt); Skripte, Fotos und Lernstand liegen auf dem Gerät (SwiftData).

## Beispielskripte (selbst geschrieben und gesetzt, immer als „Beispiel“ beschriftet)
DemoStudy(.EN).json und Sample-*.json (Text, Karten, Lage jedes Worts, Ecken des Blatts), dazu je Sprache ein Foto Sample-<name>-DE/EN.jpg.
Bilder und Lagen erzeugt `entwuerfe/skriptfotos` (seiten.js, dann foto.py): Der gesetzte Text liegt perspektivisch und mit dem Licht des Papiers auf dem Foto
eines leeren Blatts. Foto des Blatts: Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026; Handschrift: Nothing You Could Do und Caveat (beide OFL).
Vier Sorten Blatt, damit man die Skripte sofort auseinanderhält: Diabetes gedruckt mit Serifen, Niere gedruckt ohne Serifen mit blauen Überschriften,
Antidiabetika blaue Tinte auf Linien, Pankreas dunkle Tinte auf Karos. Zeichnung auf der Bezahlseite (Sample-drawing.jpg): Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026. Wer Text ändert, muss beide Skripte neu
laufen lassen. Beispiele gibt es nur auf Deutsch und Englisch; in den anderen Sprachen steht das dabei. Fachangaben geprüft am 25.12.2026:
- Diabetes-Kriterien (Nüchtern-Plasmaglukose ab 126 mg/dl = 7,0 mmol/l, HbA1c ab 6,5 % = 48 mmol/mol, oGTT ab 200 mg/dl, zwei auffällige Ergebnisse ohne eindeutige
  Beschwerden, Typen): American Diabetes Association, Standards of Care 2026, Abschnitt 2 (PMC12690183).
- HbA1c spiegelt 8 bis 12 Wochen: WHO, Use of Glycated Haemoglobin, 2011 (NBK304271). Hormone der Inseln: StatPearls, Physiology, Pancreas (NBK459261).
- Antidiabetika: StatPearls, Oral Hypoglycemic Medications (NBK482386). Pankreas, Lage, Gang, Arterien: StatPearls, Pancreas (NBK532912).
- Niere: OpenStax, Anatomy and Physiology, 25.6; GFR etwa 120 ml/min und 180 Liter am Tag: StatPearls (NBK500032); Renin: StatPearls, Renal Blood Flow and Filtration.
- Abbildung auf der Nieren-Seite: selbst gezeichnetes Schema eines Nephrons (`entwuerfe/skriptfotos/seiten.js`), Lage der Teile in Rinde und Mark nach OpenStax 25.6.
Geänderte Aussagen (alt → neu):
- „Blutzucker nüchtern“ → „Nüchtern-Plasmaglukose“ (ADA). HbA1c „Mittel der letzten Monate, etwa 120 Tage“ → „8 bis 12 Wochen“ (WHO); gefragt wird jetzt der Wert 6,5 % (ADA).
- „Die Diagnose Diabetes ist gesichert“ → „Das Kriterium für Diabetes ist erfüllt“; 200 mg/dl gilt für oGTT und Zufallswerte mit Beschwerden (ADA).
- „Leber: Glykogenabbau“ nennt jetzt Glukagon als Auslöser (NBK459261).
- Nur im Entwurf, nie in der App: „Henle-Schleife konzentriert den Harn“ → „baut den Konzentrationsgradienten auf“, konzentriert wird im Sammelrohr (OpenStax 25.6).

## Offen
- Fotos vor dem Store: je ein echtes iPhone-Foto einer gedruckten A4-Skriptseite (DE und EN, eigenes Material) statt der gesetzten Beispielseite.
- Auf dem Gerät prüfen: Trefferquote der Wortsuche bei echten, schiefen und handschriftlichen Seiten; Abziehen mit dem Finger; Wegwischen von Antworten.
- App-Symbol zeigt noch das alte Zeichen (Aufnahme-Ecken mit Haken); der Streifen wäre passender.
