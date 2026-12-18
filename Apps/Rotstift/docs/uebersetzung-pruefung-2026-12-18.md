# Margino (Apps/Rotstift): Übersetzungsprüfung

Geprüft: `Localizable.strings` und `InfoPlist.strings` in de, en, fr, es, it, pt, nl und pl (je 437 Zeilen, alle Schlüssel vorhanden, keine fehlenden und keine zusätzlichen Schlüssel).
Platzhalter (%@, %d, %%): stimmen in allen Sprachen in Anzahl und Art mit de überein (automatisch geprüft). Keine Fehler.
InfoPlist.strings (Kameratext): in allen 7 Sprachen in Ordnung.
Länge: kein Button-Text ist so viel länger als im Deutschen, dass er auf dem Handy nicht mehr passt (automatisch geprüft, längere Texte sind Fließtext oder Titel).
Gleichlautende Texte (z. B. „Margino Premium“, „go → went“, nl „Vogel“/„Datum“/„Alle“, fr/pl „Profil“) sind korrekt und keine deutschen Reste.

Format: Sprache · Schlüssel · aktueller Text · Vorschlag · Grund

## en
- en · follow.understand.d · `%d tasks with mistakes: read the child's explanation together.` · `%d tasks with mistakes: read the explanation for the child together.` · Falscher Sinn: „child's explanation“ heißt, das Kind hat sie geschrieben (de: Erklärung fürs Kind).
- en · sheet.preview.title · `Correction sheet` · `Marking sheet` · Uneinheitlich: sheet.title/sheet.share sagen „Marking sheet“, de verwendet überall „Korrekturbogen“.
- en · sheet.title.draft · `Correction sheet (draft)` · `Marking sheet (draft)` · Gleicher Grund wie oben.
- en · badge.discussed.d · `Looked at a work together.` · `Looked at a piece of work together.` · Grammatik: „work“ ist im Englischen nicht zählbar.
- en · badge.followup.d · `Finished all four steps for a work.` · `Finished all four steps for a piece of work.` · Grammatik: „a work“ geht nicht.
- en · badge.perfect.d · `A work without mistakes.` · `A piece of work without mistakes.` · Grammatik: „a work“ geht nicht.
- en · paywall.b.pages · `Up to 4 pages per work` · `Up to 4 pages per assignment` · Grammatik, und das steht auf der Bezahlseite.
- en · q.finish · `Photograph first work` · `Photograph your first work` · Fehlender Artikel, klingt abgehackt (nur Vorschlag, nicht in der JSON-Datei).
- en · task.check.badge · `Please check yourself` · `Please check this yourself` · Doppeldeutig („überprüf dich selbst“).
- en · scan.button · `Correct work` · `Check work` · Doppeldeutig: kann auch als „richtige Arbeit“ gelesen werden (gering, nicht in der JSON-Datei, weil „correct“ überall in der App verwendet wird).

## fr
- fr · result.onlyOpen · `Seulement les points ouverts` · `Seulement à vérifier` · „points“ wird mit Bewertungspunkten verwechselt; gemeint sind offene Stellen (Schalter neben der Aufgabenliste).

## es
- es · practice.undo · `Al final no hecho` · `Marcar como no hecho` · Kein verständlicher Buttontext, grammatisch unvollständig.
- es · result.onlyOpen · `Solo puntos abiertos` · `Solo lo pendiente` · „puntos“ wird mit Bewertungspunkten verwechselt.

## it
- it · q.welcome.sub · `… Margino controlla, spiega ed esercita con voi. …` · `… Margino controlla, spiega e si esercita con voi. …` · Grammatik: „esercitare“ braucht hier das rückbezügliche „si“ (sonst fehlt das Objekt). Steht auf dem ersten Bildschirm.
- it · result.onlyOpen · `Solo punti aperti` · `Solo da controllare` · „punti“ wird mit Bewertungspunkten verwechselt.

## pt
- pt · result.onlyOpen · `Só pontos em aberto` · `Só os pendentes` · „pontos“ wird mit Bewertungspunkten verwechselt.

## nl
- nl · progress.pass.caption · `Gestreept: voldoendegrens (%@ %%)` · `Stippellijn: voldoendegrens (%@ %%)` · Falscher Sinn: „gestreept“ heißt gestreift, gemeint ist gestrichelt.
- nl · progress.errors.of · `%d van %d opgaven` · `%d van %d opdrachten` · Uneinheitlich: sonst heißt „Aufgabe“ in der ganzen App „opdracht“.
- nl · result.onlyOpen · `Alleen open punten` · `Alleen open plekken` · „punten“ wird mit Bewertungspunkten verwechselt; „plekken“ wird in open.title schon so verwendet.
- nl · subject.math · `Rekenen` · `Rekenen/wiskunde` · Schulbegriff: „rekenen“ ist nur Grundschule, ab Klasse 5–13 heißt das Fach „wiskunde“ (nicht in der JSON-Datei, vom Inhaber zu entscheiden).
- nl · state.open.read / sheet.open / home.open.task / folder.open · `Lezing open …` · z. B. `Nog te controleren`, `Opdracht %@ controleren` · „lezing“ heißt im Niederländischen meist „Vortrag“; unklar für Eltern (nicht in der JSON-Datei, betrifft 4 Schlüssel gemeinsam).

## pl
- pl · grade.de.5 · `mierny` · `niedostateczny` · Falscher Schulbegriff: „mierny“ war in Polen die niedrigste Note zum Bestehen; „mangelhaft“ heißt in Deutschland nicht bestanden.
- pl · grade.de.6 · `niedostateczny` · `całkowicie niedostateczny` · Muss sich vom neuen Text für Note 5 unterscheiden („ungenügend“ = noch schlechter).
- pl · grade.points · `%d punktów` · `%d pkt` · Grammatik: „punktów“ ist für 2–4 falsch (3 punkty) und für 1 auch (1 punkt); die Abkürzung passt für alle Zahlen von 0 bis 15.
- pl · follow.understand.d · `%d zadań z błędami: przeczytajcie razem wyjaśnienie dla dziecka.` · `Zadania z błędami: %d. Przeczytajcie razem wyjaśnienie dla dziecka.` · Grammatik: „zadań“ ist für 2–4 falsch („3 zadania“).
- pl · result.practice.title · `Czeka %d ćwiczeń` · `Ćwiczenia do zrobienia: %d` · Grammatik: für 2–4 müsste es „Czekają 3 ćwiczenia“ heißen.
- pl · progress.trend.up · `%@ punktów procentowych więcej` · `Więcej o %@ pkt proc.` · Grammatik: Falsche Mehrzahlform bei 2–4 und bei Dezimalzahlen.
- pl · progress.trend.down · `%@ punktów procentowych mniej` · `Mniej o %@ pkt proc.` · Gleicher Grund wie oben.
- pl · ask.placeholder · `np. Dlaczego zadanie 3 jest źle?` · `np. Dlaczego zadanie 3 jest źle rozwiązane?` · Grammatik: „jest źle“ ohne Partizip ist umgangssprachlich falsch.
- pl · ask.suggest.why · `Dlaczego zadanie %@ jest źle?` · `Dlaczego zadanie %@ jest źle rozwiązane?` · Gleicher Grund wie oben.
- pl · task.excluded.body · `Nie wliczone: ocena wynika …` · `Niewliczone: ocena wynika …` · Rechtschreibung: „nie“ wird vor Partizipien zusammengeschrieben.
- pl · excluded.one · `1 zadanie nie wliczone` · `1 zadanie niewliczone` · Gleicher Grund wie oben.
- pl · excluded.many · `Zadania nie wliczone: %d` · `Zadania niewliczone: %d` · Gleicher Grund wie oben.
- pl · excluded.short · `nie wliczone` · `niewliczone` · Gleicher Grund wie oben.

## Anzahl je Sprache
| Sprache | Befunde | davon in JSON |
|---|---|---|
| en | 10 | 8 |
| fr | 1 | 1 |
| es | 2 | 2 |
| it | 2 | 2 |
| pt | 1 | 1 |
| nl | 5 (davon einer für 4 Schlüssel) | 3 |
| pl | 13 | 13 |
| **Summe** | **34** | **30** |

Platzhalter-Fehler: 0. Fehlende Schlüssel: 0. Deutsche Reste: 0. Zu lange Button-Texte: 0.
