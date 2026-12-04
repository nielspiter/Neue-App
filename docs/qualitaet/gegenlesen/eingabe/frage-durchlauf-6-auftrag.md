# Gutachten-Auftrag: zweite Vorauswahl für offene Entscheidungen (Durchlauf 6, Stand 4.12.2026)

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

### Karte tempo-schmal

**Frage:** Sollen neue Apps mit einem schmalen ersten Stand starten statt mit vollem Umfang?

**Hintergrund:** Du hast gestern Abend gesagt: viel mehr Apps, viel schneller, um das Geschäft zu testen. Der größte Hebel ist unsere eigene Regel. Bisher wird eine App erst eingereicht, wenn sie alles kann, was der Marktführer kann. Das kostet je App 3 bis 6 Wochen. Schmaler Stand heißt: Die Kernfunktion ist so gut wie beim Marktführer und wird streng geprüft, der Rest kommt alle zwei Wochen als Update. Nach dem Portfolio-Plan wären dann bis Ende Januar etwa 7 Apps im Store statt 3, bis Ende Februar 11 statt 6, bis Ende März 15 statt 10. Das sind Schätzungen. Risiken: schwächere erste Bewertungen, und Apple lehnt zu dünne oder zu ähnliche Apps ab (Regeln 4.2 und 4.3). Eingereicht wird in jedem Fall nur mit deinem Ja je App. Wiederwert und Zutatenklar bleiben die nächsten beiden. Danach kommen nach dem Branchenreport Fundwert, Fahrtenbuch, Fangbuch, später Jagd-Karte und Getrennte Eltern. Krafttraining ist gestrichen, weil der Bau zu groß wäre.

1. Ja, für alle Apps außer dem Kalorienzähler: Der Kalorienzähler bleibt bei deinem Beschluss vom 30.11. (erst einreichen, wenn alles fertig ist). Alle anderen starten schmal und wachsen per Update.
2. Nein, wie bisher mit vollem Umfang: Langsamer, aber jede App startet komplett. Etwa 3 Apps bis Ende Januar.
3. Ja, auch für den Kalorienzähler: Er ginge schon mit der Testfassung vom 20.12. zu Apple. Das hebt deinen Beschluss vom 30.11. auf.

Empfehlung A: Möglichkeit 1

### Karte kapazitaet-2

**Frage:** Wie viel Zusatznutzung beim Claude-Abo gibst du frei?

**Hintergrund:** Diese Frage ersetzt die Kapazitäts-Frage von gestern. Es ist Geld, darum gilt hier nie von selbst eine Empfehlung. Der Deckel ist eine Obergrenze: Bezahlt wird nur, was über das Abo hinaus verbraucht wird. Bisher gab es keinen einzigen Stopp wegen des Kontingents, mit mehr Apps ändert sich das. Für das bisherige Tempo (bis etwa 6 Agenten gleichzeitig) reichen 100 € im Monat. Für das maximale Tempo (bis etwa 14 Agenten) sind 300 € im Monat geschätzt. Meine Empfehlung hängt an der Frage davor: 300 €, wenn du den schmalen Stand wählst, sonst 100 €. Freischalten und bezahlen machst du selbst in den Einstellungen von claude.ai unter Nutzung.

1. Deckel 300 € im Monat, Dezember bis Februar: Zusammen höchstens 900 €. Passt zum maximalen Tempo. Ich melde dir jede Woche den Verbrauch.
2. Deckel 100 € im Monat, Dezember bis April: Zusammen höchstens 500 €. Reicht für das bisherige Tempo. Beim maximalen Tempo rutscht etwa jede zweite App um 2 bis 4 Wochen.
3. Zusätzlich ein zweites Abo: Etwa 200 € im Monat. Es wäre ein getrenntes Projekt am selben Code mit eigenem Gedächtnis und könnte nur ganze Apps bauen, die den gemeinsamen Kern nicht ändern.
4. Erst einmal nichts: Kein Geld. Beim ersten Stopp melde ich mich mit Zahlen.

Empfehlung A: Möglichkeit 1

### Karte mac-mini

**Frage:** Soll ein Mac mini als fester Bau-Rechner dazukommen?

**Hintergrund:** Geld, darum gilt nichts von selbst. Der Engpass sind die Mac-Rechner, auf denen die Apps gebaut werden. Die kostenlosen bei GitHub waren am 3.12. überlastet (3 von 7 Läufen abgebrochen), seit gestern Abend laufen sie wieder rund (5 bis 18 Minuten). Dein MacBook kann mitbauen, wenn es an ist (eigene Frage weiter unten). Ein Mac mini würde Tag und Nacht bauen. Wichtig wird er spätestens, wenn das Repo vor dem ersten Start privat wird: Dann sind die Mac-Rechner bei GitHub nicht mehr kostenlos. Preis laut Portfolio-Plan etwa 1.049 € einmalig (Stand 2.12., bitte beim Kauf prüfen). Kaufen und anschließen machst du, einrichten mache ich.

1. Ja, ich kaufe einen Mac mini: Einmalig etwa 1.049 €. Keine abgebrochenen Läufe mehr, auch nach dem Umstellen auf privat.
2. Erst das MacBook mitbauen lassen, im Januar neu entscheiden: 0 €. Reicht, solange GitHub rund läuft und dein MacBook oft an ist.
3. Nein: 0 €. Nach dem Umstellen auf privat entstehen dann Baukosten bei GitHub oder Apple, die ich dir vorher vorrechne.

Empfehlung A: Möglichkeit 1

### Karte filmwoche

**Frage:** Machst du vom 7. bis 13.12. eine Filmwoche für alle Apps?

**Hintergrund:** In einer Woche alles, was nur du kannst: Auftakt-Fragen, Testabos der Vorlage-Apps, gezieltes Filmen nach Drehliste und die einmaligen Dinge (KI-Konten, Kontaktdaten, Small Business). Zusammen etwa 13 Stunden, verteilt auf die Woche. Danach prüfst du jede Testfassung innerhalb von 48 Stunden statt an festen Tagen. Deinen Wunsch von gestern Abend habe ich gelesen: Günstige KIs sehen vorher alles Öffentliche an, sodass du nur noch die Lücken filmst. Das Gewerbe geht erst ab 16./17.12. und ist darum nicht Teil der Woche.

1. Ja, Filmwoche 7. bis 13.12.: Spart je App bis zu 2 Wochen Wartezeit. Die Liste mit Links steht im Portfolio-Plan.
2. Lieber feste Blocktage: Zwei volle Tage im Dezember, dann halbe Tage. Jede App wartet bis zu 2 Wochen länger.

Empfehlung A: Möglichkeit 1

### Karte videos-ki

**Frage:** Sollen günstige KIs öffentliche YouTube-Rundgänge der Konkurrenz-Apps ansehen dürfen?

**Hintergrund:** Geld, darum gilt nichts von selbst. Das Recherche-Programm erstellt Funktions- und Menükarten fremder Apps. Mit Text läuft es schon (etwa 7 Cent je App). Für Videos reicht die Ausgabengrenze des OpenRouter-Schlüssels nicht. Es gehen nur öffentliche Videos an die Anbieter, keine Aufnahmen von dir. Bis zu deiner Antwort läuft es ohne Videos.

1. Ja, Grenze bei OpenRouter um 10 $ anheben: Fester Deckel 10 € für 10 Apps mit je 3 Videos, geschätzt 8 €. Die Grenze hebst du selbst an, ich schicke die Klick-Anleitung.
2. Warten, bis der Google-Schlüssel da ist: Dann laufen die Videos direkt über Google. Start erst nach deinem Schlüssel.
3. Ohne Videos: Etwa 1 € für 10 Apps. Du filmst dafür etwas mehr selbst.

Empfehlung A: Möglichkeit 1

### Karte datendienst

**Frage:** Soll für einen Monat ein bezahlter App-Datendienst gebucht werden?

**Hintergrund:** Geld, darum gilt nichts von selbst. Solche Dienste schätzen Umsätze und Downloads fremder Apps. Astra hat die Methode des Branchenreports gegengelesen, der Bericht ist danach verschärft worden: Dollar-Prognosen zählen nicht mehr für die Auswahl, nur noch Ranglisten. Im Stresstest bleiben die ersten vier Kandidaten in allen fünf Rechenfällen dieselben. Darum bringt ein Datendienst im Moment keine andere Entscheidung.

1. Nein, nichts buchen: 0 €. Die Reihenfolge der Apps steht auch ohne.
2. Appfigures für einen Monat: Etwa 150 bis 600 $ je nach Paket. Genauere Zahlen, ändert die Reihenfolge voraussichtlich nicht.
3. AppTweak für einen Monat: Etwa 549 $. Am genauesten, für unsere Frage zu teuer.

Empfehlung A: Möglichkeit 1

### Karte usda-extras

**Frage:** Dürfen die Werte der Auffüll-Vorschläge im Kalorienzähler aus der amtlichen Datenbank kommen?

**Hintergrund:** Seit gestern stammen alle Grundlebensmittel und Gerichte aus der amtlichen US-Nährwertdatenbank (USDA), jede Zeile mit Quelle. Zwei kleine Listen stehen aber in einer Datei, für die deine Regel gilt: nie anfassen, weil sie zur Foto-Schätzung gehört. Es sind 28 Einträge (Auffüll-Vorschläge und Teller-Extras). 10 davon weichen um mehr als 10 % ab, zum Beispiel: Shake 35 g Eiweiß in der App, laut Datenbank knapp 22 g. Honig, 1 Teelöffel: 65 kcal in der App, laut Datenbank 21. Avocado: 160 statt 112 kcal. Die Ausnahme darfst nur du geben.

1. Ja: Werte aus der Datenbank lesen, Schätzlogik unberührt: Die 28 Werte werden richtig. Ein Test stellt sicher, dass die Foto-Schätzung genau gleich bleibt.
2. Nein, Datei bleibt unangetastet: Die 10 abweichenden Werte bleiben bis nach der Foto-Messung falsch. Ich würde die Vorschläge dann ohne Zahlen zeigen.

Empfehlung A: Möglichkeit 1

### Karte abgleich-lauf

**Frage:** Darf der kostenlose Abgleich der Nährwert-Tabellen laufen, auch wiederholt?

**Hintergrund:** Du hattest bis zu drei Läufe zum Herunterladen der amtlichen Daten freigegeben, die sind verbraucht. Der unabhängige Prüfer verlangt noch einen Abgleich: Die Tabellen werden neu erzeugt und Zeichen für Zeichen mit denen in der App verglichen. Das dauert etwa eine Minute auf einem kostenlosen Linux-Rechner bei GitHub, ohne KI und ohne Geld. Bis dahin bleiben die Grundlebensmittel in der App ausgeschaltet.

1. Ja, dieser Abgleich darf jederzeit laufen: Der Prüfer kann den Punkt Quellen schließen, die Grundlebensmittel gehen an. Bei späteren Änderungen an den Tabellen muss ich nicht neu fragen.
2. Ja, aber nur ein einziges Mal: Reicht für jetzt. Bei der nächsten Änderung frage ich wieder.
3. Nein: Die Grundlebensmittel bleiben ausgeschaltet.

Empfehlung A: Möglichkeit 1

### Karte zusatz

**Frage:** Welche Zusatz-Funktionen sollen bis zum Start noch dazu?

**Hintergrund:** Die Restliste hat 53 Punkte. Etwa 38 Arbeitstage davon baue ich ohne Rückfrage bis etwa 17.12. Neun weitere Punkte brauchen dein Ja. Ich habe dazu Astra gefragt. Astra rät streng: keinen davon vor dem Start, und Fasten-Uhr, verbrannte Kalorien, Blutdruck, Spiel und Körperfett-Bilder gar nicht (Fasten-Uhr wegen Essstörungen, verbrannte Kalorien, weil Bewegung sonst doppelt zählt). Ich folge Astra bei diesen fünf und empfehle drei, die Yazio und MyFitnessPal haben und kein Schutz-Risiko sind. Antwort bitte bis 8.12.

1. Meine Auswahl: drei ohne Risiko: Dazu kommen: Rezepte aus Internet-Links einlesen (mit Korrektur vor dem Speichern), automatische Sicherung in dein iCloud, Kalender-Ansicht der Einträge ohne Druck. Etwa 3,5 Tage mehr. Die anderen sechs bleiben weg.
2. Zusätzlich Fasten-Uhr und verbrannte Kalorien: Fünf Punkte, etwa 5,5 Tage mehr. Die Fasten-Uhr braucht eine eigene Schutz-Prüfung und gehört dann auch in die Rechtsprüfung.
3. Alle neun: Auch Blutdruck und Blutzucker, Spiel, Körperfett-Bilder, Halbjahres-Abo. Etwa 10 Tage mehr, der Puffer bis zum Start wird dünn.
4. Keine davon vor dem Start (Astras Rat): Der Start ist am sichersten, alles kommt später als Update oder gar nicht.

Empfehlung A: Möglichkeit 1

### Karte koerperumbau

**Frage:** Wie soll das Ziel „Körperumbau“ in die App kommen?

**Hintergrund:** Deine Idee ist logisch, und es gibt sie in der Branche als „Body Recomposition“. Nachgesehen: MacroFactor und Carbon bieten nur abnehmen, halten, zunehmen (Carbon dazu „Reverse Diet“), keiner nennt Recomposition als Ziel. Fitness-Ratgeber beschreiben es als Essen nahe am Erhaltungsbedarf mit viel Eiweiß und Krafttraining. Astras Einwand, den ich teile: Rechnerisch ist das „Gewicht halten“. Würde die App dabei heimlich ein Defizit setzen, wäre es Abnehmen unter anderem Namen. Die App kann auch nicht messen, ob Fett weg und Muskel dazu kam. Mein Vorschlag verbindet beides.

1. Als viertes Ziel sichtbar, gerechnet wie Halten: Im Einstieg steht „Körperumbau: Gewicht halten, Fokus auf Krafttraining und Eiweiß“ (englisch „Body recomposition“). Die App zeigt Eiweiß, Taillenumfang und Maße vorn statt der Waage. Kein Versprechen zu Fett oder Muskeln. Etwa ein Tag Bau.
2. Kein eigener Knopf, nur Schwerpunkt beim Halten: Astras Vorschlag: drei Ziele, beim Halten kann man „Fokus auf Krafttraining und Eiweiß“ einschalten. Am ehrlichsten, aber weniger sichtbar.
3. Viertes Ziel mit leichtem Defizit: Wie viele Ratgeber es beschreiben. Dann gelten alle Schutz-Regeln des Abnehmens, und es wird erst nach der Rechtsprüfung eingeschaltet.

Empfehlung A: Möglichkeit 1

### Karte mac-bauer

**Frage:** Darf dein MacBook automatisch mitbauen, wenn es an ist?

**Hintergrund:** Zu deiner Frage aus Durchlauf 5: Solange das Repo öffentlich ist, baut GitHub kostenlos und ganz ohne deinen Rechner. Ist dein MacBook aus oder ohne Netz, baut eben nur GitHub. Teuer wird nichts. Nur sind die kostenlosen Mac-Rechner bei GitHub gerade überlastet (heute 3 von 7 Läufen abgebrochen). Dein MacBook könnte zusätzlich mitbauen: Ein kleines Hintergrund-Programm holt nur unsere eigenen Arbeitsstände, baut sie in 2 bis 4 Minuten und meldet grün oder rot. Es läuft ohne Administrator-Rechte, nur solange der Mac wach ist, und lässt sich jederzeit wieder entfernen.

1. Ja, einrichten: Etwa 15 Minuten mit Klick-Anleitung: iOS-Simulator laden, einen eng begrenzten GitHub-Schlüssel anlegen und selbst einfügen, Ruhezustand am Netzteil ausschalten, Einrichtung einmal bestätigen.
2. Ja, aber ohne GitHub-Schlüssel: Weniger für dich zu tun. Der Mac baut mit, meldet das Ergebnis aber nur im Chat statt direkt bei GitHub. Etwas langsamer.
3. Nein, nur GitHub baut: Nichts zu tun für dich. Der Bau wartet öfter, der Zeitplan bis 20.12. wird enger.

Empfehlung A: Möglichkeit 1

### Karte test-kontakt

**Frage:** Wie kommen die Kontaktdaten für den öffentlichen Test-Link zu Apple?

**Hintergrund:** Für den Test-Link will Apple bis 14.12. eine Kontakt-E-Mail, Vor- und Nachname und eine Telefonnummer. Die E-Mail sehen die Tester, Name und Telefon sieht nur Apple. Bitte schreib diese Daten nicht hier hinein. Als E-Mail bietet sich die Adresse des neuen Google-Kontos an, das du ohnehin für die Foto-KI anlegst.

1. Ich trage sie selbst bei Apple ein: Du bekommst eine Klick-Anleitung im Chat, etwa fünf Minuten. Deine Daten gehen nur an Apple.
2. Doch kein öffentlicher Link: Dann lädst du Tester einzeln per E-Mail ein. Mehr Arbeit für dich, aber keine Kontakt-E-Mail nötig.

Empfehlung A: Möglichkeit 1

### Karte wiederwert-grenze

**Frage:** Wie viele Teile dürfen Wiederwert-Nutzer am Tag auswerten lassen?

**Hintergrund:** Du hast heute gefragt, ob schon an der zweiten App gearbeitet werden soll. Wiederwert wird am Schreibtisch vorbereitet, ohne GainPlate Bau-Zeit wegzunehmen. Eine Auswertung kostet uns etwa einen halben bis einen Cent. Vom Jahres-Abo (30,99 €) bleiben etwa 1,84 € im Monat. Heute gibt es keine Grenze: Wer jeden Tag mehr als etwa 11 Teile auswertet, kostet mehr, als er bringt.

1. Abo 25 am Tag und 150 im Monat, Test 10 am Tag: Wer an einem Nachmittag 20 Teile ausmistet, wird nicht gebremst. Ein Abo-Nutzer kostet höchstens etwa 0,86 bis 1,50 € im Monat. Im Test insgesamt 30.
2. Wie GainPlate: Abo 8 am Tag, Test 5: Am billigsten, bremst aber Leute, die an einem Nachmittag viel ausmisten.
3. 15 am Tag ohne Monatsgrenze: Mittelweg. Vielnutzer kosten bis etwa 2,50 € im Monat, das ist mehr, als das Jahres-Abo bringt.
4. Keine Grenze: Niemand wird gebremst. Dauer-Vielnutzer machen Verlust.

Empfehlung A: Möglichkeit 1

### Karte wiederwert-preis

**Frage:** Welche Preise soll Wiederwert haben?

**Hintergrund:** Vorgesehen ist: 7 Tage Test und ein Preis etwa 10 % unter dem wichtigsten Konkurrenten. Der ist FlohmarktDealer Pro (gleiche Zielgruppe, Deutschland, dieselben drei Plattformen) mit 4,99 € im Monat und 44,99 € im Jahr. SellRaze und SnapFlip kosten ebenfalls 44,99 € im Jahr. Ob die genauen Beträge als Preisstufe wählbar sind, zeigt sich erst bei Apple.

1. Jahr 39,99 € mit 7 Tagen Test, Monat 4,49 €: Etwa 10 % unter der Konkurrenz. Nach Steuer und Apple bleiben je Monat etwa 2,38 € (Jahr) oder 3,21 € (Monat), bei Vielnutzern am Tageslimit noch 0,88 bis 1,52 €.
2. Jahr 39,99 €, Monat 4,99 €: Der Monat ist so teuer wie beim Konkurrenten, das Jahr wirkt dadurch günstiger.
3. Jahr 34,99 €, Monat 4,49 €: Deutlicher unter der Konkurrenz, es bleibt weniger übrig.
4. Wie bisher angenommen: Jahr 30,99 €, Monat 4,99 €: Fast ein Drittel unter der Konkurrenz. Vom Jahr bleiben 1,84 € im Monat, bei Vielnutzern nur 0,34 bis 0,98 €.

Empfehlung A: Möglichkeit 1

### Karte zk-strichcode

**Frage:** Soll Zutatenklar auch Strichcodes prüfen können?

**Hintergrund:** Zutatenklar prüft Zutatenlisten gegen das eigene Profil, zum Beispiel halal. Der Marktführer TagHalal kann auch den Strichcode scannen. Dabei wird nur die Nummer an eine freie Produkt-Datenbank geschickt, keine KI.

1. Ja, als zweiter Weg neben dem Foto: Im Laden schneller und spart KI-Kosten. Ein paar Tage Bau.
2. Später als Update: Der Start ist schlanker, jede Prüfung kostet aber KI.
3. Nein, nur Foto: Am einfachsten, aber schwächer als der Marktführer.

Empfehlung A: Möglichkeit 1

### Karte zk-schulen

**Frage:** Sollen in Zutatenklar Rechtsschulen mit Namen wählbar sein?

**Hintergrund:** Bei manchen Zutaten sind sich die islamischen Rechtsschulen nicht einig (Alkohol als Trägerstoff, Insekten, Meeresfrüchte). Die App gibt kein religiöses Urteil ab.

1. Nein, einzelne Fragen zu den strittigen Punkten: Der Nutzer stellt selbst ein, wie er es hält. Neutral und ohne Risiko einer falschen Zuordnung.
2. Zusätzlich Schulen als Voreinstellung: Bequemer für Nutzer, aber mehr Aufwand und es braucht jemanden mit Fachwissen zum Gegenlesen.

Empfehlung A: Möglichkeit 1

### Karte zk-preis

**Frage:** Welchen Preis soll Zutatenklar haben?

**Hintergrund:** Die Zahl der Gratis-Prüfungen wird nach der Kostenrechnung je Nutzer festgelegt, wie beim Kalorienzähler.

1. 19,99 € im Jahr, 2,99 € im Monat, 7 Tage Test: Niedriger Preis für eine kleine, klare Aufgabe. Laufende Einnahmen.
2. Zusätzlich ein Einmalkauf statt Abo: Das wünschen sich viele in den Bewertungen ähnlicher Apps. Bringt aber weniger laufende Einnahmen, und der gemeinsame Kern muss den Einmalkauf erst lernen.

Empfehlung A: Möglichkeit 1

### Karte test-budget-2

**Frage:** Wie viel dürfen die Foto-Messungen für Wiederwert und Zutatenklar kosten?

**Hintergrund:** Für den Kalorienzähler gilt dein fester Rahmen von 15 € bis zur Marktreife, davon sind etwa 8,60 € verbraucht. Die zwei neuen Apps brauchen eigene Messungen, ob die KI zuverlässig liest. Zutatenklar rechnet mit 3 bis 5 €. Nach deiner Regel gibt es einen festen Gesamtbetrag mit Ende, keinen Betrag je Test.

1. Zusammen höchstens 10 € bis zur Marktreife beider Apps: Reicht nach heutiger Schätzung für beide. Ist der Betrag erreicht, halte ich an und zeige dir die Zahlen.
2. Zusammen höchstens 20 €: Mehr Luft für Wiederholungen, falls eine Messung nicht besteht.
3. Vorerst nichts: Beide Apps werden ohne Messung weitergebaut. Vor der Freigabe muss die Messung aber nachgeholt werden.

Empfehlung A: Möglichkeit 1
