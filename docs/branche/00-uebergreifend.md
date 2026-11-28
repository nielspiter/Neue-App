# Branche, übergreifend: Was Foto-KI-Abo-Apps erfolgreich macht und wie man sie vorher testet

Stand: 28.11.2026. Sprache: bewusst einfach.

## Wichtig vorab: Wie belastbar ist dieses Dokument?

Während der Recherche war das gemeinsame Kontingent zum Öffnen von Webseiten aufgebraucht (100 Abrufe pro Stunde, geteilt mit allen anderen Recherche-Läufen). Ich konnte deshalb nur 8 Seiten wirklich öffnen und lesen. Die Suche selbst lief weiter (rund 35 Suchen), sie liefert aber nur Titel und Adressen, keine Inhalte.

Darum ist jede Aussage markiert:

| Zeichen | Bedeutung |
|---|---|
| **[G]** | Seite geöffnet und gelesen. Zahlen stammen von dort. |
| **[T]** | Nur der Titel des Suchtreffers gesehen. Die Seite wurde nicht geöffnet. Aussage ist ein Hinweis, kein Beleg. |
| **[V]** | Vorwissen oder Schätzung, nicht auf einer geöffneten Seite geprüft. Vor einer Entscheidung nachprüfen. |

Geöffnet und gelesen wurden: MacRumors zu Cal AI (Q1), Superwall-Fallstudie Cal AI (Q2), ScreensDesign zu Cal AI (Q3), RevenueCat-Kennzahlen 2026 (Q4), Adapty-Kennzahlen 2026 (Q5), Deceptive-Patterns-Eintrag zu PictureThis (Q6), Apples Prüfrichtlinien (Q7, nur bis Abschnitt 5.1; 5.2 bis 5.6 fehlten), ein Thread im Apple-Entwicklerforum zu 4.3 (Q8).

Später kamen noch vier Seiten dazu: GitHub-Abrechnung (Q55), PickFu (Q44), Appetize (Q59), Lyssna (Q45). Insgesamt also 12 geöffnete Seiten.

Nicht geprüft werden konnten vor allem: **die meisten Preise in Teil B** (belegt sind nur PickFu, Lyssna, Appetize, GitHub), die Regeln der einzelnen Subreddits, die App-Store-Bewertungen von Rock Identifier, CoinSnap und Picture Insect, sowie die deutschen Rechtsquellen im Wortlaut. Dort steht jeweils die Adresse zum Nachsehen.

---

# Teil A: Was macht eine Foto-KI-Abo-App erfolgreich, was hassen Nutzer?

## 1. Cal AI als Maßstab

### Fragebogen am Anfang (Onboarding)

ScreensDesign zeigt den Ablauf als Video mit 28 Kapiteln. Die ersten 19 Kapitel (von der Begrüßung bis zur Bezahlseite) sind der Einstieg. Die ganze App wird dort mit 147 Bildschirmen angegeben. Eine genaue Zahl der Fragebogen-Seiten steht dort nicht. [G, Q3]

Gefragt wird laut den Bildbeschreibungen: [G, Q3]

- Geschlecht, Trainings pro Woche
- Woher man die App kennt, ob man schon andere Kalorien-Apps probiert hat
- Größe, Gewicht, Geburtsdatum
- Ob man mit einem Trainer oder Ernährungsberater arbeitet
- Ziel (z. B. abnehmen), Wunschgewicht, Tempo
- Was einen bisher aufhält, Ernährungsform, weiteres Gesundheitsziel
- Verbindung zu Apple Health, Zusatz-Einstellungen
- Empfehlungscode, Name, Profilbild

Muster dahinter: Viele kurze Fragen mit je einem Tipp, dazwischen Seiten, die das Ergebnis "für dich" zeigen. Erst danach kommt die Bezahlseite. [G für die Reihenfolge, Q3; die Deutung ist meine]

### Bezahlseite und Preise

- Probezeit: 3 Tage gratis. Zwei Karten: Monat und Jahr, eine ist vorausgewählt. [G, Q3]
- Konkrete Preise: **nicht gefunden** (auf den geöffneten Seiten standen keine). Eine Preisübersicht gibt es laut Suchtreffer bei eesel.ai (Q20), nicht geöffnet.
- 87 % der neuen Nutzer sehen eine Bezahlseite. 57 % davon starten einen Kauf, 63 % der gestarteten Käufe werden abgeschlossen. [G, Q2; Angaben des Dienstleisters Superwall, also Eigenwerbung]
- Cal AI hat in 10 Monaten 123 Versuche (A/B-Tests) gefahren, 61 davon an der Bezahlseite im Fragebogen. Getestet wurden u. a. ein Glücksrad mit "Rabatt", Video-Bezahlseiten, Wochen-, Monats-, Quartals-, Jahres- und Lebenszeit-Preise, und Bezahlung über das Web statt über Apple. [G, Q2]
- Bezahlseiten erscheinen an vielen Stellen: im Fragebogen, beim Abbruch eines Kaufs, an gesperrten Funktionen, bei abgelaufener Probezeit. [G, Q2]
- Größenordnung laut Superwall: über 15 Mio. Downloads und rund 40 Mio. USD Jahresumsatz innerhalb von 18 Monaten. [G, Q2, Herstellerangabe]

### Ärger mit Apple (April 2026)

Apple hat Cal AI im April 2026 kurz aus dem App Store genommen. Gründe laut Apple gegenüber TechCrunch, berichtet von MacRumors: [G, Q1]

1. Der **Wochenpreis** ("nur x pro Woche") war größer dargestellt als der Betrag, der wirklich abgebucht wird.
2. Der **Schalter für die Gratis-Probezeit** machte nicht klar, dass sich das Abo automatisch verlängert.
3. Wer das erste Angebot ablehnte, bekam sofort ein **zweites, anderes Abo** vorgelegt.
4. Die Bezahlung außerhalb von Apple (Stripe) wurde gezeigt, **ohne** daneben den Apple-Kauf anzubieten.

Cal AI hat nachgebessert und kam zurück (danach Platz 4 bei Gesundheit und Fitness). [G, Q1] Laut Suchtreffer gehört Cal AI inzwischen zu MyFitnessPal. [T, Q21]

**Lehre:** Genau die Tricks, die in der Branche als "normal" gelten (kleiner Jahrespreis, großer Wochenpreis; Probezeit-Schalter; zweites Angebot nach dem Nein), sind das, wofür Apple 2026 sogar einen der größten Anbieter entfernt hat. Für eine Einzelperson mit 30 Apps auf einem Konto wäre das existenzgefährdend.

### Genauigkeit und Kritik

- Eine Untersuchung der US-Gesundheitsbehörde NIH hat 2026 vier Foto-Kalorien-Apps getestet. Titel der Berichte: Die Apps unterschätzen Kalorien um rund ein Drittel ("underestimate them by 33"). [T, Q22, Q23] Ob Cal AI eine der vier war: **nicht geprüft**.
- Sammelseiten mit Nutzerbewertungen und Reddit-Stimmen zu Cal AI existieren (Q24, Q25), wurden aber nicht geöffnet. Typische Kritikpunkte konnte ich daher **nicht belegen**. Nach Vorwissen sind es: ungenaue Portionen, Abbuchung nach der Probezeit, Kündigung schwer zu finden, Bezahlseite ohne erkennbaren Schließen-Knopf. [V]

### Was ist auf andere Nischen übertragbar?

| Übertragbar | Nicht übertragbar oder gefährlich |
|---|---|
| Fragebogen, der am Ende ein persönliches Ergebnis zeigt, bevor die Bezahlseite kommt | Wochenpreis groß, echten Betrag klein (Apple-Verstoß, Q1) |
| Bezahlseite direkt am ersten Tag (dort fallen fast alle Entscheidungen, siehe Punkt 3) | Zweites Angebot direkt nach dem Nein (Q1) |
| Wenige, klare Preis-Karten (Monat/Jahr) | Glücksrad-Rabatte (täuschungsnah; widerspricht unserer Regel "ehrliche Bezahlseite") |
| Viele kleine Versuche an der Bezahlseite statt einer großen Idee (Q2, Q5) | Bezahlen außerhalb von Apple ohne Apple-Kauf daneben (Q1) |
| Ehrliche Angabe, wie genau die KI ist | Genauigkeit versprechen, die Fotos nicht hergeben (Q22) |

Der lange Fragebogen passt nur zu Nischen, in denen die Antworten das Ergebnis wirklich ändern (Körper, Ernährung, Ziele). Bei "Was ist dieser Stein wert?" wirkt er aufgesetzt. Dort sind 3 bis 5 Fragen genug. [meine Einschätzung]

## 2. Die großen Erkennungs-Apps (PictureThis, Rock Identifier, CoinSnap, Picture Insect)

**Ehrlicher Stand:** Belegen konnte ich nur einen Eintrag zu PictureThis. Die App-Store-Seiten und Bewertungs-Auswertungen der anderen (Q26, Q27) ließen sich nicht öffnen.

### Belegt

PictureThis steht in der "Hall of Shame" von Deceptive Patterns (Nutzerbericht vom 6.6.2023, nicht unabhängig geprüft): [G, Q6]

- Die ersten zwei Werbeseiten lassen sich nicht überspringen.
- Auf der dritten Seite ist der einzige Ausweg ein "sehr kleines, blasses x" oben links.
- Ein versehentlicher Tipp auf "Weiter" startet eine 7-Tage-Probezeit, am 8. Tag wird abgebucht.
- In der App kein Hinweis, wie man kündigt.
- Preis dort genannt: rund 29 bis 49 USD pro Jahr.

Dass solche Abo-Fallen seit Jahren ein Dauerthema sind, zeigen Titel wie "Sneaky subscriptions are plaguing the App Store" (TechCrunch 2018) und "iPhone fleeceware" (Sophos). [T, Q28, Q29]

### Nach Vorwissen, nicht geprüft [V]

| Was sie gut machen | Wofür sie kritisiert werden |
|---|---|
| Kamera öffnet sofort, Ergebnis in wenigen Sekunden | Bezahlseite direkt beim ersten Start, Schließen-Knopf klein oder verzögert |
| Ergebnis-Seite wie ein Steckbrief: Name, Treffer-Sicherheit, Vergleichsbilder, Kerndaten, bei Münzen/Steinen ein Wertbereich | Wochenabo oder Probezeit, die in ein teures Jahresabo übergeht |
| "Meine Sammlung": jedes Foto wird gespeichert, bei Münzen mit Gesamtwert | Wertangaben wirken genauer, als sie sind |
| Viele Apps derselben Firmengruppe nach einem Muster | Vorwurf vieler sehr ähnlicher Apps und unglaubwürdig guter Bewertungen |

Für unser Projekt ist der letzte Punkt entscheidend: Diese Firmengruppe zeigt, dass "viele Apps aus einem Baukasten" im Store bestehen können, wenn jede App **einen eigenen Gegenstand, eigene Daten und eine eigene Ergebnis-Seite** hat. Ob das Apple heute bei einem neuen, kleinen Konto genauso durchgehen lässt, ist offen (siehe Punkt 4).

## 3. Zahlen zu Abo-Apps 2025/2026

Quellen: RevenueCat "State of Subscription Apps 2026" (über 115.000 Apps, über 16 Mrd. USD Umsatz) in der Blog-Zusammenfassung [G, Q4] und Adapty "State of in-app subscriptions 2026" in der Blog-Zusammenfassung [G, Q5]. Die vollständigen Berichte (Q30, Q31) ließen sich nicht öffnen.

### Harte gegen weiche Bezahlschranke

"Hart" heißt: ohne Abo oder Probezeit geht nichts. "Weich" (Freemium) heißt: ein Teil ist gratis.

| Kennzahl | Hart | Weich | Quelle |
|---|---|---|---|
| Anteil der Downloads, die bis Tag 35 zahlen (Mittelwert/Median) | 10,7 % | 2,1 % | [G, Q4] |
| Umsatz pro Installation bis Tag 60 | 3,09 USD | 0,38 USD | [G, Q4] |
| Jahresabonnenten, die nach 1 Jahr noch da sind | 27 % | 28 % | [G, Q4] |

Lesart: Die harte Schranke bringt etwa fünfmal so viele Zahler und hält sie nicht schlechter. Der Preis dafür sind Ärger und 1-Stern-Bewertungen bei allen, die nichts ausprobieren durften (Punkt 2). Ein Mittelweg, der zu unserem "Entdecken-Moment" passt: **ein echtes Ergebnis gratis, dann Schranke.** [meine Empfehlung, nicht aus den Berichten]

### Probezeit

- 89,4 % aller Probezeit-Starts passieren am Tag der Installation. Tage 1 bis 3: nur 2,0 %. [G, Q5] Was am ersten Tag nicht überzeugt, überzeugt fast nie mehr.
- Bei 3-Tage-Probezeiten fallen 55,4 % aller Kündigungen schon am Tag 0, 84 % bis Tag 1. [G, Q4] Viele kündigen sofort "zur Sicherheit". Das ist kein Fehler der App, sondern normal.
- Längere Probezeit wandelt besser um: 17 bis 32 Tage: 42,5 % zahlen danach. Unter 4 Tagen: 25,5 %. Trotzdem nutzen 46,5 % der Apps Probezeiten von höchstens 4 Tagen. [G, Q4]
- Gesundheit und Fitness hat die beste Umwandlung von Probezeit zu Bezahlung (35 %), aber die schlechteste erste Verlängerung (30,3 %). [G, Q5]
- Probezeiten erhöhen den Wert pro Kunde bei Dienstprogrammen (+85,1 %), Gesundheit (+63,6 %), Bildung (+50,4 %). Bei Lifestyle (-21,2 %) und Produktivität (-13,7 %) senken sie ihn. [G, Q5]

### Wochen-, Monats-, Jahresabo

- Wochenabos machen inzwischen 55,5 % des Abo-Umsatzes aus (zwei Jahre vorher 43,3 %). Jahresabos 22,5 %, Monatsabos 11,7 %. [G, Q5]
- Wochenabo mit Probezeit: Wert pro Kunde steigt von 7,40 USD am Tag 0 auf 54,50 USD nach 380 Tagen. Jahresabo mit Probezeit: von 42,08 auf 49,92 USD. [G, Q5; im selben Artikel steht in einer Tabelle abweichend 7,79 auf 49,27 USD]
- Erste Verlängerung beim Wochenabo: 59,2 % mit Probezeit, 37,0 % ohne. [G, Q5]
- Jahresabos: 35 % aller Kündigungen fallen im ersten Monat. Rund 72 % der Jahresabonnenten haben im ersten Jahr gekündigt (Vorjahr rund 56 %). [G, Q4]
- Apple verlangt mindestens 7 Tage Abo-Laufzeit. [G, Q7, 3.1.2(a)]

Lesart: Das Wochenabo verdient branchenweit am meisten, ist aber genau das, was Nutzer als Abzocke empfinden und was Apple bei Cal AI gerügt hat, sobald der Preis irreführend dargestellt war. Wenn Wochenabo, dann mit dem echten Betrag als größter Zahl.

### Bindung und KI-Apps

- KI-Apps bringen im ersten Jahr mehr Geld pro Zahler (30,16 gegen 21,37 USD, +41 %), verlieren Zahler aber rund 36 % schneller. [G, Q4; ein anderer Suchtreffer nennt im Titel 30 %, T, Q32]
- Nach 12 Monaten zahlten 2025 nur noch 9,2 % der Monatszahler im App Store. [G, Q4]
- Bindung der *Nutzer* nach 30 Tagen (nicht der Zahler): **nicht gefunden.**

### Wie hart ist der Markt?

- 57,7 % der neuen Abo-Apps bleiben unter 1.000 USD, nur 7,9 % kommen über 100.000 USD. Der mittlere Monatsumsatz fiel von 627 auf 492 USD. [G, Q5]
- Die oberen 10 % der Apps nehmen 94,5 % des Abo-Umsatzes ein. [G, Q5]
- iOS macht 84,75 % des Abo-Umsatzes aus. [G, Q5] Nur iOS zu bauen ist also vertretbar.
- Apps, die Versuche an der Bezahlseite fahren, verdienen fast 40-mal so viel wie Apps ohne Versuche. Am meisten bringt: Übersetzung in weitere Sprachen (62,3 % Zuwachs), Probezeit-Aufbau (59,6 %), Abo-Laufzeit (58,7 %), Anzahl der Pläne (57,1 %). Reine Preisänderungen bringen weniger (45,5 %). [G, Q5]
- Europäische Apps verlangen 29 bis 39 % mehr als nordamerikanische (Monat: 15,25 gegen 10,95 USD). [G, Q5]

### Länge des Fragebogens

Adapty hat einen eigenen Bericht "State of Onboarding 2026". Der Titel der Seite lautet "9 von 10 Nutzern schließen Ihr Onboarding ab". [T, Q33] Mehr (beste Seitenzahl, Abbruch je Seite) konnte ich **nicht öffnen**. Der Titel stützt aber die Praxis von Cal AI: Ein längerer Fragebogen schreckt weniger ab, als man denkt.

## 4. Häufigste 1-Stern-Gründe und Apple-Ablehnungen

### 1-Stern-Gründe bei KI-Foto-Apps

Belegt sind nur die Punkte mit Quelle. Der Rest ist Vorwissen. Eine eigene Auswertung echter Bewertungen steht noch aus.

| Grund | Beleg |
|---|---|
| Schließen-Knopf der Bezahlseite versteckt oder winzig | [G, Q6] |
| Versehentlich Probezeit gestartet, dann abgebucht | [G, Q6] |
| Kündigen in der App nicht erklärt | [G, Q6] |
| Wochenpreis groß, echter Betrag klein | [G, Q1] |
| Zweites Angebot nach dem Nein | [G, Q1; laut MacRumors gab es dazu mehrere negative Bewertungen] |
| Ergebnis ungenau (Kalorien im Schnitt ein Drittel zu niedrig) | [T, Q22] |
| "Gratis" im Store, aber ohne Abo geht nichts | [V] |
| Ergebnis ist allgemeines Geschwätz ohne Bezug zum Foto | [V] |
| App stürzt ab oder lädt endlos, wenn die KI langsam ist | [V] |

### Apple-Richtlinien, die uns treffen können

Wortlaut aus Apples Richtlinien, selbst gelesen. [G, Q7]

| Regel | Was sie sagt (sinngemäß) | Risiko bei 30 Baukasten-Apps |
|---|---|---|
| **4.3(a) Spam** | "Erstelle nicht mehrere Bundle-IDs derselben App." | **Größtes Risiko.** Gleicher Aufbau, gleiche Bildschirme, nur anderes Thema kann als "dieselbe App mehrfach" gelten. |
| **4.3(b)** | Keine Apps, die von dem, was es schon reichlich gibt, nicht zu unterscheiden sind. | Trifft Nischen, die schon voll sind (Pflanzen, Kalorien). |
| **4.2 Mindestfunktion** | Wenn die App nicht besonders nützlich, einzigartig oder "app-artig" ist, gehört sie nicht in den Store. | Eine reine "Foto an KI, Text zurück"-Hülle ist angreifbar. Sammlung, Verlauf, Fahrplan helfen. |
| **4.1 Nachahmer** | Eigene Ideen; fremde Namen und Symbole nicht nutzen. | Namen und Symbole nicht an Marktführer anlehnen. |
| **3.1.2(a) Abos** | Dauerhafter Nutzen, Laufzeit mindestens 7 Tage. | Eine App, die man einmal braucht (ein Brief, ein Verkauf), rechtfertigt kaum ein Abo. Dort eher Einmalkauf prüfen. |
| **3.1.2(c)** | Vor dem Abo klar sagen, was man für den Preis bekommt. | Siehe Cal AI. |
| **5.1.1(i)** | Datenschutzerklärung im Store **und** leicht erreichbar in der App. | Je App eine eigene, passende Erklärung. |
| **5.1.1(iii), (iv)** | Nur nötige Daten; niemanden zur Einwilligung drängen. | Kamera-Erlaubnis erst fragen, wenn sie gebraucht wird. |
| **5.1.2(i)** | Klar offenlegen, wenn persönliche Daten an Dritte gehen, **ausdrücklich auch an fremde KI**, und vorher ausdrückliche Erlaubnis holen. | **Trifft uns direkt:** Das Foto geht über unseren Vermittler an OpenAI oder Anthropic. Dafür braucht jede App vor dem ersten Foto eine klare Zustimmung mit Namen des KI-Anbieters. |
| **1.4.1 Gesundheit** | Apps, die falsche Gesundheitsdaten liefern oder zur Diagnose dienen könnten, werden strenger geprüft. Genauigkeit muss belegbar sein, sonst Ablehnung. Hinweis "Arzt fragen" nötig. | Alles mit Körper, Haut, Essen, Tiergesundheit. Nie "Diagnose" sagen, nie Genauigkeit in Prozent versprechen. |
| **2.3.1(a)** | Neue Funktionen müssen in den Notizen für die Prüfer genau beschrieben sein. | Je App eigene, genaue Prüf-Notiz. |
| **2.3.2** | Beschreibung und Bilder müssen zeigen, was extra kostet. | Auf Store-Bildern nichts zeigen, was nur im Abo geht, ohne es zu sagen. |
| **2.3.7** | Keine fremden App-Namen, Marken oder Preise in Titel und Stichwörtern. | Kein "wie Cal AI" in den Stichwörtern. |
| **Bewertungen** | Bezahlte, belohnte, gefilterte oder falsche Bewertungen können zum Ausschluss aus dem Entwicklerprogramm führen. | Testern nie etwas für eine Bewertung geben. |

Abschnitt 5.6 (Verhaltensregeln für Entwickler) konnte ich nicht lesen. [nicht geprüft]

Größenordnung: Apple meldet für 2025 über 2,2 Mrd. USD verhinderte betrügerische Zahlungen und laut einem Bericht über 2 Mio. blockierte Apps. [T, Q34, Q35] Die genaue Aufteilung nach Gründen: **nicht geöffnet.**

### Was Betroffene bei 4.3 raten

Ein Entwickler berichtet im Apple-Forum von vier neuen Apps in Folge, die alle mit 4.3 abgelehnt wurden. Die Apps hatten verschiedene Funktionen, aber gemeinsame Technik. Apple nannte nicht, was genau doppelt sein soll. Die einzige Antwort kam von einem anderen Entwickler, nicht von Apple: [G, Q8]

1. Nachsehen, ob 4.3(a) (eigene Apps untereinander zu ähnlich) oder 4.3(b) (zu ähnlich zu fremden Apps) gemeint ist.
2. Für jede App aufschreiben: Für wen ist sie, welche Aufgabe löst sie, was kommt am Ende heraus. Dazu Bilder oder ein kurzes Video des Kern-Ablaufs.
3. Klar trennen: gemeinsame Technik im Hintergrund (erlaubt) gegen gleiche sichtbare Bildschirme und Inhalte (Problem).
4. Unterschiede müssen für den Prüfer **ohne Bezahlen** sichtbar sein. Was erst hinter der Bezahlseite anders ist, sieht er nicht.
5. Wenn sich Apps fast nur in Name und Inhalt unterscheiden: lieber zusammenlegen.

Weitere Forum-Titel zeigen, dass 4.3 auch zur **Kündigung des ganzen Kontos** führen kann und dass spätere Apps dann als "von einem gesperrten Konto" abgelehnt werden. [T, Q36]

### Folgerungen für unseren Baukasten

- **Nicht 30 Apps auf einmal einreichen.** Einzeln, mit Abstand, die verschiedensten zuerst. [meine Empfehlung]
- Jede App braucht sichtbar Eigenes **vor** der Bezahlseite: eigene Ergebnis-Seite, eigene Fragen, eigene Sammlungs-Logik, eigenes Aussehen (nicht nur andere Farbe).
- Punkt 4 der Forum-Antwort spricht gegen eine harte Schranke vor dem ersten Ergebnis: Der Prüfer soll den eigenen Nutzen sehen.
- Wenn Apple zwei Apps für zu ähnlich hält: zusammenlegen statt streiten. Ein Konto ist mehr wert als eine App.
- Die Zustimmung zur KI-Übermittlung (5.1.2(i)) gehört in den Kern, damit sie in keiner App fehlt.

## 5. Ideal einer Foto-KI-App: 22 prüfbare Kriterien

Zielwerte ohne Quelle sind Vorschläge von mir, damit man überhaupt etwas messen kann.

| Nr. | Kriterium | Warum | Woran man es misst | Quelle |
|---|---|---|---|---|
| 1 | Echter Betrag ist die größte Zahl auf der Bezahlseite | Apple hat Cal AI genau deshalb entfernt | Schriftgröße Abbuchungsbetrag ≥ jede umgerechnete Zahl | Q1 |
| 2 | Verlängerung steht klar da ("danach x pro Jahr, verlängert sich automatisch") | wie 1 | Satz direkt am Kauf-Knopf, ohne Scrollen | Q1, Q7 |
| 3 | Kein zweites Angebot direkt nach dem Nein | Apple-Rüge und schlechte Bewertungen | Nach Schließen folgt keine weitere Bezahlseite in derselben Sitzung | Q1 |
| 4 | Schließen-Knopf sofort sichtbar und groß genug | Meistgenannter Vorwurf bei PictureThis | Tippfläche ≥ 44 Punkte, voller Kontrast, keine Verzögerung | Q6 |
| 5 | Kein Kauf durch bloßes "Weiter" | Versehentliche Probezeit ist ein 1-Stern-Grund | Kauf-Knopf nennt Preis oder "Probezeit starten" | Q6 |
| 6 | Kündigungs-Weg in der App erklärt | wie 5 | Profil enthält "Abo verwalten" mit Sprung zu Apple | Q6 |
| 7 | Ein echtes Ergebnis vor der Schranke | Prüfer und Nutzer müssen den Nutzen sehen; 4.3/4.2 | Erstes Foto liefert volles Ergebnis ohne Kauf | Q8, Q7 |
| 8 | Bezahlseite am ersten Tag, am Ende des Fragebogens | 89,4 % der Probezeit-Starts am Tag 0 | Anteil neuer Nutzer, die am Tag 0 die Bezahlseite sehen (Cal AI: 87 %) | Q5, Q2 |
| 9 | Fragebogen nur so lang, wie Antworten das Ergebnis ändern | Lange Fragebögen werden meist beendet, wenn sie Sinn ergeben | Abschlussquote ≥ 80 % (Vorschlag); jede Frage taucht im Ergebnis wieder auf | Q3, Q33 [T] |
| 10 | Zustimmung zur KI-Übermittlung vor dem ersten Foto, mit Namen des Anbieters | Apple 5.1.2(i) | Ohne Zustimmung wird kein Foto gesendet (Test) | Q7 |
| 11 | Datenschutzerklärung im Store und in der App erreichbar | Apple 5.1.1(i) | Link im Profil und auf der Bezahlseite | Q7 |
| 12 | Kamera-Erlaubnis erst im Moment des Fotos | Apple 5.1.1(iii), (iv) | Keine Abfrage beim Start | Q7 |
| 13 | Ergebnis zeigt Unsicherheit ehrlich | Foto-KI liegt messbar daneben (Kalorien rund ein Drittel) | Jedes Ergebnis hat Spanne oder Sicherheits-Stufe; keine Prozent-Versprechen im Store | Q22 [T], Q7 |
| 14 | Gesundheitsnahe Apps: Hinweis "kein Ersatz für Arzt/Tierarzt", kein Wort "Diagnose" | Apple 1.4.1 | Textprüfung DE und EN | Q7 |
| 15 | Eigene Ergebnis-Seite je App, nicht nur anderer Text | Apple 4.3(a) | Zwei Apps nebeneinander: Aufbau der Ergebnis-Seite unterscheidet sich sichtbar | Q7, Q8 |
| 16 | Dauer-Nutzen, der ein Abo rechtfertigt (Sammlung, Verlauf, Fahrplan) | Apple 3.1.2(a); KI-Apps verlieren Zahler 36 % schneller | Anteil Nutzer mit zweitem Foto innerhalb von 7 Tagen (Zielwert festlegen) | Q7, Q4 |
| 17 | Abo-Laufzeiten: Jahr und eine kurze Laufzeit, höchstens 3 Karten | Plan-Anzahl und Laufzeit bringen mehr als Preisänderung | A/B-Versuch 2 gegen 3 Karten | Q5 |
| 18 | Probezeit bewusst gewählt, nicht einfach 3 Tage | Längere Probezeit wandelt besser um; je Kategorie verschieden | Umwandlung Probezeit zu Bezahlung (Vergleich: Gesundheit 35 %) | Q4, Q5 |
| 19 | Store-Bilder zeigen, was Abo kostet bzw. braucht | Apple 2.3.2 | Sichtprüfung | Q7 |
| 20 | Name, Symbol, Stichwörter ohne fremde Marken | Apple 2.3.7, 4.1 | Stichwort-Liste ohne Konkurrenznamen | Q7 |
| 21 | Deutsch und Englisch vollständig, weitere Sprachen als früher Versuch | Übersetzung brachte den größten Zuwachs aller Versuchsarten | `scripts/check_strings.py` grün; später 5 Sprachen | Q5 |
| 22 | Ergebnis kommt schnell und bricht nie stumm ab | Tempo ist die Stärke der Marktführer; Hänger sind 1-Stern-Grund | Zeit Foto bis Ergebnis (Zielwert z. B. unter 8 Sekunden, Vorschlag); Fehlerfall zeigt klare Meldung | [V] |

### Fehler, die man vermeiden muss

1. Wochenpreis groß, Jahresbetrag klein. (Q1)
2. Probezeit-Schalter, der die automatische Verlängerung versteckt. (Q1)
3. Zweite Bezahlseite direkt nach dem Nein, Glücksrad-"Rabatte". (Q1, Q2)
4. Bezahlen außerhalb von Apple ohne Apple-Kauf daneben. (Q1)
5. Winziger, blasser oder verzögerter Schließen-Knopf. (Q6)
6. Abo-Start durch einen Knopf, auf dem nur "Weiter" steht. (Q6)
7. Viele fast gleiche Apps kurz hintereinander einreichen. (Q7, Q8, Q36)
8. Unterschiede zwischen den Apps erst hinter der Bezahlseite. (Q8)
9. Foto ohne ausdrückliche Zustimmung an eine fremde KI schicken. (Q7)
10. Genauigkeit versprechen ("99 % genau"), besonders bei Gesundheit. (Q7, Q22)
11. Abo für etwas verlangen, das man nur einmal braucht. (Q7)
12. Bewertungen kaufen, belohnen oder nur Zufriedene zur Bewertung schicken. (Q7)
13. Fremde App-Namen in Titel oder Stichwörtern. (Q7)
14. Mit Einnahmen rechnen, die nur die oberen 10 % erreichen: Mehr als die Hälfte der neuen Abo-Apps bleibt unter 1.000 USD. (Q5)
15. Keine Versuche fahren. Apps mit Versuchen verdienen ein Vielfaches. (Q5)

---

# Teil B: Testwege vor der Veröffentlichung

**Ehrlicher Stand für ganz Teil B:** Nur vier Preisseiten ließen sich öffnen (PickFu, Lyssna, Appetize, GitHub; dort steht [G]). Alle anderen Preise und Regeln sind "nicht geprüft" und, wo ich etwas weiß, als Schätzung markiert. Die Adressen zum Nachsehen stehen dabei.

## 6. Kostenlose Rückmeldungen echter Menschen

Grundregel auf Reddit: Jedes Unterforum hat eigene Regeln in der Seitenleiste. Vor dem Posten dort nachlesen. Wer fast nur Eigenes postet, gilt als Spam (oft als "90/10-Regel" beschrieben). [T, Q37; genaue Regeln nicht geprüft]

| Ort | Wofür | Regeln zur Eigenwerbung | Realistischer Rücklauf |
|---|---|---|---|
| r/alphaandbetausers | Tester für unfertige Produkte finden. Laut einem alten Mod-Beitrag über 10.000 Mitglieder (2021). [T, Q38] | Eigenwerbung ist der Zweck des Forums. Genaue Vorgaben: nicht geprüft. | Schätzung: 0 bis 10 Tester pro Beitrag [V] |
| r/TestFlight | TestFlight-Links teilen | nicht geprüft | Schätzung: einige Installationen, wenig schriftliche Rückmeldung [V] |
| r/iOSProgramming | Fachliche Rückmeldung von Entwicklern | Eigenwerbung nur in einem festen Rahmen ("App Saturday" laut Suchtreffer). [T, Q39] | Gute Kritik an Technik und Bezahlseite, keine Zielgruppe [V] |
| r/SideProject | Projekt zeigen | Eigenwerbung erlaubt; Einzelheiten nicht geprüft | Schwankt stark [V] |
| r/AppIdeas | Idee prüfen, bevor man baut | nicht geprüft | Meinungen, keine Tester [V] |
| r/UI_Design | Kritik an Bildschirmfotos | nicht geprüft; meist nur als Bitte um Kritik, nicht als Werbung | Wenige, aber brauchbare Hinweise [V] |
| BetaList | Liste neuer Produkte | Kriterien und Fragen: betalist.com/criteria, betalist.com/faq (nicht geöffnet). Ein Titel bei Indie Hackers nennt 129 (vermutlich USD für schnellere Aufnahme). [T, Q40] | Eher Technik-Neugierige als Zielgruppe [V] |
| Product Hunt | Start-Tag mit Sichtbarkeit | Regeln: Community Guidelines und "Sharing your launch" (nicht geöffnet). Um Stimmen zu bitten kann laut einem Erfahrungsbericht zur Abstufung führen. [T, Q41] | Für Verbraucher-Apps ohne Publikum meist gering [V] |
| Indie Hackers | Austausch unter Gründern | nicht geprüft | Rat zu Preis und Bezahlseite, keine Zielgruppe [V] |
| Deutsche Foren (Apfeltalk, iphone-ticker-Umfeld) | Deutschsprachige Tester | Regeln nicht geprüft; vorher die Moderation fragen | unbekannt |
| Apple-Entwicklerforum | Es gibt dort Beiträge wie "[Open Beta] ..." [T, Q42] | nicht geprüft | gering [V] |

TestFlight selbst: bis zu 10.000 externe Tester über einen öffentlichen Link, ein Test-Stand läuft 90 Tage, der erste Stand geht durch eine kurze Apple-Prüfung. [V; Apples Hilfeseite Q43 nicht geöffnet]

Was fast immer gilt: [V]

- Um **Kritik** bitten, nicht um Downloads. Eine konkrete Frage stellen ("Versteht ihr auf Bild 2, was die App macht?").
- Ein Beitrag pro Forum, nicht derselbe Text überall.
- Nie um Bewertungen im Store bitten oder etwas dafür anbieten (Apple-Regel, Q7).
- Ein Reddit-Konto ohne Vorgeschichte, das sofort Links postet, wird oft automatisch gelöscht.

## 7. Bezahlte, günstige Wege

Belegt ([G]) sind nur PickFu und Lyssna. Alle anderen Preise: **nicht geprüft**, Schätzungen sind grobe Erinnerungswerte.

| Dienst | Wofür geeignet | Preis für 20 bis 50 Personen | Schnittstelle (API) | Nachsehen |
|---|---|---|---|---|
| **PickFu** | Zwei Bildschirmfotos, Symbole oder Namen gegeneinander, mit schriftlicher Begründung | **[G]** Ohne Abo ab 1 USD pro Antwort. Zielgruppen-Merkmale kosten extra (0,5 bis 1,5 Guthaben je Antwort). 50 Antworten ohne Merkmal also rund 50 USD, mit einem Standard-Merkmal rund 75 USD (gerechnet). Mitgliedschaften ab 200 USD pro Jahr. | **[G] Ja**, in jedem Konto enthalten. Ohne Abo 200 Anfragen pro Tag, 10 pro Minute. | pickfu.com/pricing (Q44) |
| Lyssna (früher UsabilityHub) | 5-Sekunden-Test, Erst-Klick-Test, Vorlieben-Test auf Bildern | **[G]** Gratis-Stufe: beliebig viele kurze Tests, aber nur 15 Antworten von selbst mitgebrachten Testern. Nächste Stufe 166 USD im Monat. Antworten aus dem Lyssna-Panel kosten extra; der Preis je Antwort steht nicht auf der Preisseite (eigener Rechner). | **[G]** Keine API genannt. Die 166-USD-Stufe nennt einen "MCP-Server" (Anschluss für KI-Werkzeuge). | lyssna.com/pricing (Q45) |
| Prolific | Eigene Umfrage oder eigener Klick-Prototyp, Teilnehmer nach Merkmalen | Man zahlt Stundenlohn plus Gebühr. Schätzung: 5 Minuten, 50 Personen: etwa 60 bis 90 USD [V] | Ja, es gibt eine öffentliche API zum Anlegen von Studien [V] | prolific.com/pricing (Q46) |
| Pollfish | Reine Umfrage an Verbraucher | Schätzung: ab etwa 1 USD je vollständiger Antwort [V] | nicht gefunden | nicht gefunden |
| Maze | Klick-Prototyp testen | Gratis-Stufe; Bezahlstufen Schätzung ab rund 100 USD im Monat [V] | nicht gefunden | Q47 |
| UserTesting | Videos von Menschen, die die App laut denkend bedienen | Kein öffentlicher Preis, Firmenverträge; für Einzelpersonen zu teuer [T, Q48; V] | vorhanden, aber nur für Firmenkunden [V] | Q48 |
| BetaTesting | Echte Tester für eine TestFlight-Beta | nicht gefunden | nicht gefunden | betatesting.com/pricing (Q49) |
| TestFi | Tester für kleine Entwickler | nicht gefunden | nicht gefunden | testfi.app (Q50) |
| Testlio | Professionelle Tester | Firmenverträge, kein Listenpreis [V] | nicht gefunden | nicht gefunden |

Empfehlung für unseren Fall: [meine Einschätzung]

- **Vor dem Bauen einer Nische:** Vergleichstest mit Bildern (PickFu oder Lyssna): "Welche dieser zwei Store-Seiten würdest du laden und warum?" Das kostet wenig und liefert Sätze echter Menschen.
- **Vollautomatisch** (Test anlegen, Ergebnis abholen) ist belegt mit PickFu möglich (API in jedem Konto, Q44). Bei Prolific nach meinem Wissen auch, dort bitte vorher prüfen.
- Günstigster belegter Einstieg: PickFu, 50 Antworten für rund 50 bis 75 USD.
- Videos mit lautem Denken sind am lehrreichsten, aber am teuersten. Fünf Bekannte mit Bildschirmaufnahme leisten Ähnliches.

## 8. Anfragen an kleine Creator vor dem Start

Keine Rechtsberatung. Vor der ersten Aussendung mit einer Anwältin oder der IHK klären. Die Rechtsquellen ließen sich nicht öffnen; Inhalte unten sind Vorwissen. [V]

### Was üblich ist [V]

- Kleine Creator (etwa 2.000 bis 50.000 Follower) persönlich anschreiben, kurz, mit Bezug auf ein konkretes Video.
- Angebot: Gratis-Zugang, manchmal kleiner Festbetrag oder Beteiligung.
- Kein fertiges Skript vorgeben; echte Meinung zulassen.

### Recht in Deutschland und der EU [V]

| Thema | Kern | Folge für uns |
|---|---|---|
| UWG § 7 Abs. 2 (unerlaubte Werbung per elektronischer Post) | Werbung per E-Mail ohne vorherige ausdrückliche Einwilligung gilt als unzumutbare Belästigung, auch gegenüber Gewerbetreibenden. Auch eine Kooperationsanfrage kann als Werbung gelten. Direktnachrichten in sozialen Netzen werden wie E-Mails behandelt (Q51 [T]). | Massen-Mails an gesammelte Adressen sind riskant (Abmahnung). Vertretbarer ist nur, wer öffentlich ausdrücklich "Kooperationsanfragen an ..." angibt, und auch das ist nicht sicher. |
| DSGVO | Namen und Kontaktdaten von Creatorn sind personenbezogene Daten. Sammeln und Speichern braucht eine Rechtsgrundlage; die Person muss informiert werden, woher man die Daten hat. | Keine großen Listen anlegen. Wenige, gezielte Kontakte, nach Absage löschen. |
| Werbekennzeichnung | Leitfaden der Medienanstalten (Q52 [T]): Wer für einen Beitrag Geld oder ein Produkt mit Erwartung einer Gegenleistung bekommt, muss klar "Werbung" oder "Anzeige" kennzeichnen. Grundlage u. a. UWG § 5a. | Im Angebot an den Creator ausdrücklich um Kennzeichnung bitten. Fehlt sie, kann auch der Auftraggeber haften. |
| Apple | Belohnte oder gefilterte Store-Bewertungen sind verboten (Q7 [G]). | Creator nie um Store-Bewertungen bitten. |

### Plattformregeln zu automatischen Massen-Nachrichten

- Instagram geht gegen Spam in Direktnachrichten vor und begrenzt Nachrichten an Fremde. [T, Q53]
- Automatische Nachrichten sind nach mehreren Ratgebern nur über die offizielle Schnittstelle und im Kern nur als Antwort auf Nutzer erlaubt, die selbst zuerst geschrieben haben. [T, Q54; nicht geöffnet]
- Folge: **Automatisches Anschreiben fremder Creator ist auf keiner großen Plattform erlaubt** und führt zur Kontosperre. Wenn überhaupt, dann von Hand, einzeln, in kleiner Zahl. [V]

## 9. Technische Testumgebungen ohne Mac und ohne iPhone

Unser Projekt kompiliert schon jetzt nur in der CI auf macOS (siehe `CLAUDE.md`). Die Frage ist, was man dort zusätzlich automatisch prüfen kann.

| Weg | Was es kann | Kosten | Vollautomatisch? | Beleg |
|---|---|---|---|---|
| iOS-Simulator auf GitHub-Actions-macOS | App bauen, im Simulator starten, Bildschirmfotos und Videos aufnehmen | **[G]** Standard-Maschinen in **öffentlichen** Repositories sind kostenlos (die Seite nennt macOS dabei nicht eigens). Bei privatem Repository: macOS kostet 0,062 USD pro Minute; im Gratis-Tarif sind 12 USD pro Monat enthalten, das sind gerechnet rund 190 macOS-Minuten. Grenzen (Schätzung, nicht geprüft): 6 Stunden je Lauf, wenige macOS-Läufe gleichzeitig. | Ja | Q55 [G]; Q56 nicht geöffnet |
| XCUITest (Apples eigenes Werkzeug) | Tippen, Wischen, Texte prüfen, Bildschirmfotos je Schritt | kostenlos, Teil von Xcode | Ja, in derselben CI | [V] |
| Maestro | Bedien-Abläufe als einfache Textdatei ("tippe auf Weiter"), läuft im iOS-Simulator | Werkzeug kostenlos und quelloffen; Maestro Cloud kostet (Preis nicht gefunden) | Ja, auf dem macOS-Läufer | [T, Q57]; [V] |
| Appetize.io | Simulator im Browser: App-Stand hochladen, per Link im Browser bedienen | **[G]** Gratis: 30 Minuten pro Monat, höchstens 3 Minuten je Sitzung, 1 Nutzer. Starter: 59 USD im Monat mit 500 Minuten, danach 0,06 USD pro Minute. Premium: 319 USD im Monat. | API und Automatisierung stehen in der Funktionsliste; in welcher Stufe, war nicht erkennbar. Gut, damit der Inhaber die App ohne iPhone anfassen kann; die Gratis-Stufe reicht nur für einen kurzen Blick. | Q59 [G] |
| BrowserStack / Sauce Labs | Echte iPhones aus der Ferne | Bezahldienste mit Probezeit; Preise nicht geprüft | Ja (mit XCUITest oder Maestro) | Q60 |
| KI bedient den Simulator | Eine KI sieht Bildschirmfotos und tippt selbst. Werkzeuge: `ios-simulator-mcp` ("Bildschirmfotos, Tippen, Wischen, Protokolle") und `idb-mcp` | Werkzeuge kostenlos; KI-Nutzung kostet | Nur auf einem Mac, also bei uns nur innerhalb eines CI-Laufs. Machbar, aber Bastelarbeit. | [T, Q61, Q62] |

Grenzen, die man kennen muss: [V]

- Der Simulator hat **keine echte Kamera**. Für unsere Apps braucht es einen Test-Weg, der ein fertiges Beispielfoto einspeist.
- Käufe lassen sich im Simulator mit einer StoreKit-Testdatei durchspielen, aber nicht mit echtem Geld.
- Echte Geschwindigkeit, Kamera-Verhalten und Hitze sieht man nur auf einem echten Gerät. Mindestens ein Test über TestFlight auf einem echten iPhone bleibt nötig.

Sinnvollste Kombination ohne Zusatzkosten: XCUITest oder Maestro in der vorhandenen CI, die für jede App den Weg "Start, Fragebogen, Beispielfoto, Ergebnis, Bezahlseite" durchläuft und Bildschirmfotos als Datei ablegt. Diese Bilder sind zugleich das Material für die Tests aus Punkt 6 und 7. [meine Empfehlung]

## 10. Kann man Konkurrenz-Apps ohne eigenes iPhone testen?

**Ehrliche Antwort: Nein, nicht wirklich.**

- Apps aus dem App Store laufen **nicht** im Simulator. Sie sind für echte Geräte gebaut und verschlüsselt; der Simulator hat keinen App Store. [V]
- Dienste wie Appetize zeigen nur Apps, deren Bau-Datei man selbst hochlädt, also keine fremden Store-Apps. [V]
- "iPhone-Spiegelung" am Mac braucht ein eigenes iPhone und einen Mac und ist in der EU weiterhin gesperrt. [T, mehrere Meldungen von heise und MacRumors, Q63, Q64]
- Dienste mit echten Geräten aus der Ferne erlauben zum Teil die Installation aus dem Store mit eigener Apple-ID. Das ist teuer, und eine Apple-ID auf fremden Geräten einzugeben ist ein Sicherheitsrisiko. [V, nicht geprüft]

### Was stattdessen geht

| Quelle | Was man sieht | Kosten | Beleg |
|---|---|---|---|
| App-Store-Seite der Konkurrenz | Bildschirmfotos, Vorschau-Video, Preise der In-App-Käufe, Bewertungen | kostenlos | [V] |
| YouTube und TikTok ("App-Name onboarding", "walkthrough", "review") | Kompletter Ablauf inklusive Bezahlseite, oft mit Kommentar | kostenlos | [V] |
| **ScreensDesign** | Für Cal AI: Video mit 28 Kapiteln, darunter Fragebogen und Bezahlseite, Bildbeschreibungen, Umsatz- und Download-Schätzung. Viele Calorie- und Erkennungs-Apps sind gelistet. Ein Teil ist ohne Konto sichtbar, volle Bildergalerien und Kennzahlen hinter "Unlock Pro". | Preis nicht gefunden | [G, Q3] |
| **Mobbin** | Große Sammlung von App-Bildschirmen und Abläufen, auch Onboarding und Bezahlseiten | Teil gratis; Pro-Preis nicht geprüft (Schätzung: niedriger zweistelliger USD-Betrag im Monat) | mobbin.com/pricing (Q65), [V] |
| **Page Flows** | Aufgezeichnete Abläufe als Video (Onboarding, Upgrade, Kündigen) | Preis nicht geprüft | pageflows.com/pricing (Q66), [V] |
| Galerien der Bezahlseiten-Dienste (Superwall, Adapty "State of Paywalls") | Beispiele und Auswertungen von Bezahlseiten | kostenlos | Q67 [T] |
| Bewertungs-Auswertungen (justuseapp, Kimola, unitQ) | Gebündelte Nutzerkritik je App | teils kostenlos | Q24, Q26 [T] |

Für uns reicht meist: Store-Seite, zwei oder drei YouTube-Durchläufe und ScreensDesign. Ein gebrauchtes iPhone bleibt die einzige Möglichkeit, eine Konkurrenz-App wirklich selbst zu bedienen.

---

# Was offen geblieben ist

1. Preise in Teil B außer PickFu, Lyssna, Appetize und GitHub (also Prolific, Maze, Pollfish, BetaTesting, TestFi, BrowserStack, Mobbin, Page Flows, ScreensDesign, BetaList, Lyssna-Panel je Antwort).
2. Welche Dienste eine API haben, außer PickFu (belegt) und der Annahme zu Prolific.
3. Die genauen Regeln der Subreddits und der deutschen Foren.
4. Konkrete Preise von Cal AI.
5. Belegte Kritik an Rock Identifier, CoinSnap, Picture Insect (nur Vorwissen).
6. Der vollständige RevenueCat-Bericht und Adaptys Onboarding-Bericht (beste Fragebogen-Länge, Bindung nach 30 Tagen).
7. Apples Abschnitt 5.6 und die Aufteilung der Ablehnungsgründe im Transparenzbericht.
8. Wortlaut von UWG § 7 und des Leitfadens der Medienanstalten.

Alle diese Punkte lassen sich mit den Adressen unten in etwa 25 Seitenabrufen nachholen, sobald das Abruf-Kontingent wieder frei ist.

---

# Quellen

## Geöffnet und gelesen [G]

- Q1: MacRumors, 21.04.2026, "Apple Pulled Cal AI for Deceptive Billing Design, Not External Payments": https://www.macrumors.com/2026/04/21/apple-cal-ai-app-store-removal/
- Q2: Superwall, Fallstudie Cal AI (15.04.2026, Herstellerangaben): https://superwall.com/case-studies/cal-ai
- Q3: ScreensDesign, Cal AI - Calorie Tracker: https://screensdesign.com/apps/cal-ai-calorie-tracker/
- Q4: RevenueCat, Subscription app trends and benchmarks 2026: https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026
- Q5: Adapty, State of in-app subscriptions 2026, key findings: https://adapty.io/blog/mobile-app-monetization-2026/
- Q6: Deceptive Patterns, Hall of Shame, "Picture This" (06.06.2023): https://deceptive.design/articles/picture-this-app-uses-deceptive-tactics-to-trick-users-into-paid-upgrades-and-makes-it-difficult-to-cancel-subscriptions
- Q7: Apple, App Review Guidelines (gelesen bis einschließlich 5.1): https://developer.apple.com/app-store/review/guidelines/
- Q8: Apple Developer Forums, "Repeated Guideline 4.3 spam rejections on recent submissions": https://developer.apple.com/forums/thread/850731

- Q44, Q45, Q55, Q59 (Adressen unten in der Liste): PickFu-Preise, Lyssna-Preise, GitHub-Abrechnung, Appetize-Preise. Ebenfalls geöffnet und gelesen.

## Nur als Suchtreffer gesehen, nicht geöffnet [T] (Ausnahmen: Q44, Q45, Q55, Q59)

- Q20: eesel.ai, Cal AI pricing 2026: https://www.eesel.ai/blog/cal-ai-pricing
- Q21: NewsBytes, "Why Apple removed MyFitnessPal-owned Cal AI": https://www.newsbytesapp.com/news/business/why-apple-removed-myfitnesspal-owned-cal-ai-from-app-store/story ; TechCrunch: https://techcrunch.com/2026/04/21/apples-cal-ai-crackdown-signals-its-still-policing-the-app-store/ ; 9to5Mac: https://9to5mac.com/2026/04/21/popular-calorie-tracker-briefly-pulled-from-app-store-over-iap-and-billing-violations/
- Q22: Healio, 04.08.2026, "AI photo-based calorie-tracking tools underestimate them by 33": https://www.healio.com/news/primary-care/20260804/ai-photobased-calorietracking-tools-underestimate-them-by-33
- Q23: HealthDay, "How accurate are photo-based calorie apps? NIH puts 4 to the test": https://www.healthday.com/health-news/nutrition/how-accurate-are-photo-based-calorie-apps-4-are-put-to-the-test
- Q24: JustUseApp, Cal AI Reviews: https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews
- Q25: Slashdot, "AI nutrition tracking stinks": https://slashdot.org/story/25/11/21/1724242/ai-nutrition-tracking-stinks
- Q26: unitQ, CoinSnap Scorecard: https://unitq.com/unitq-scorecards/coinsnapvalueguide
- Q27: App Store, Rock Identifier: Stone ID: https://apps.apple.com/us/app/id1546796934 ; CoinSnap: https://apps.apple.com/app/id1634551626
- Q28: TechCrunch 2018, "Sneaky subscriptions are plaguing the App Store": https://techcrunch.com/2018/10/15/sneaky-subscriptions-are-plaguing-the-app-store/amp/
- Q29: Sophos, "iPhone fleeceware": https://www.sophos.com/en-us/blog/iphone-fleeceware
- Q30: RevenueCat, State of Subscription Apps 2026 (Bericht): https://www.revenuecat.com/state-of-subscription-apps-2026/
- Q31: Adapty, State of In-App Subscriptions 2026 (Bericht): https://adapty.io/state-of-in-app-subscriptions-report/
- Q32: PPC Land, "AI apps earn 41% more per user but churn 30% faster": https://ppc.land/ai-apps-earn-41-more-per-user-but-churn-30-faster-revenuecat-finds/
- Q33: Adapty, State of Onboarding 2026: https://adapty.io/state-of-onboarding/report/
- Q34: Apple Newsroom, Mai 2026, "The App Store stopped over $2.2 billion in fraudulent transactions in 2025": https://www.apple.com/uk/newsroom/2026/05/the-app-store-stopped-over-2-point-2-billion-usd-in-fraudulent-transactions-in-2025/
- Q35: Security Affairs, "Apple Blocks Over 2 Million Apps in 2025 Fraud Crackdown": https://securityaffairs.com/192484/security/apple-blocks-over-2-million-apps-in-2025-fraud-crackdown.html
- Q36: Apple Developer Forums, weitere 4.3-Fälle: https://developer.apple.com/forums/thread/842971 ; https://developer.apple.com/forums/thread/847079 ; https://developer.apple.com/forums/thread/805678
- Q37: Gleam, "What's the 90/10 Rule on Reddit?": https://gleam.io/faq/marketing-and-growth-strategies/promotion/reddit-90-10-rule-explained ; Indie Hackers, "How to get feedback on Reddit without getting banned": https://www.indiehackers.com/post/how-to-get-feedback-on-reddit-without-getting-banned-dda2b5bdb1
- Q38: The Hive Index, r/alphaandbetausers: https://thehiveindex.com/communities/r-alpha-and-beta-users/
- Q39: r/iOSProgramming, "Reminder: App Saturday" (Spiegelseite): https://redlib.hackliberty.org/r/iOSProgramming/comments/1k4lasw/reminder_app_saturday
- Q40: BetaList FAQ und Kriterien: https://betalist.com/faq ; https://betalist.com/criteria ; Indie Hackers, "BetaList is worth $129": https://www.indiehackers.com/post/betalist-is-worth-129-5a8f02b736
- Q41: Product Hunt, Community Guidelines: https://help.producthunt.com/en/articles/3615694-community-guidelines ; "Sharing your launch": https://www.producthunt.com/launch/sharing-your-launch ; Erfahrungsbericht: https://medium.com/@RossCurrie/asking-for-upvotes-on-producthunt-how-to-get-bumped-from-the-daily-top-5-968c187a4891
- Q42: Apple Developer Forums, "[Open Beta] ...": https://developer.apple.com/forums/thread/790933 ; Apfeltalk Community: https://www.apfeltalk.de/community/
- Q43: Apple, TestFlight: https://developer.apple.com/testflight/ ; externe Tester einladen: https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers
- Q44: PickFu Preise: https://www.pickfu.com/pricing ; https://help.pickfu.com/en/articles/2039821-how-much-will-my-poll-cost
- Q45: Lyssna Preise: https://lyssna.com/pricing ; https://help.lyssna.com/en/articles/4953377-lyssna-pricing
- Q46: Prolific Preise: https://www.prolific.com/pricing
- Q47: Maze Preise (Drittseite): https://www.g2.com/products/maze-maze/pricing
- Q48: UXtweak, "UserTesting Pricing in 2026": https://blog.uxtweak.com/usertesting-pricing/
- Q49: BetaTesting Preise: https://betatesting.com/pricing
- Q50: TestFi, "User testing pricing 2026": https://www.testfi.app/blog/user-testing-pricing-2026
- Q51: Kanzlei Plutte, "Zulässigkeit von Werbenachrichten via Social Media": https://www.ra-plutte.de/zulaessigkeit-von-werbenachrichten-via-social-media/ ; IHK Düsseldorf, "Werbung per Telefon, Fax und E-Mail": https://www.ihk.de/duesseldorf/recht-und-steuern/recht/merkblaetter-von-a-bis-z/werbung-per-telefon-fax-und-e-mail-5852168 ; IHK Darmstadt, "Kalte Werbung per E-Mail: Gericht zieht klare Grenze": https://www.ihk.de/darmstadt/servicemarken/news/service/kalte-werbung-per-e-mail-gericht-zieht-klare-grenze-7046700
- Q52: Medienanstalten, Leitfaden Werbekennzeichnung: https://www.ma-hsh.de/files/infothek/publikationen/Leitfaden_Medienanstalten_Werbekennzeichnung_Social_Media.pdf ; Verbraucherzentrale: https://www.verbraucherzentrale.de/wissen/digitale-welt/soziale-netzwerke/influencer-oder-nicht-wann-ein-beitrag-in-sozialen-medien-werbung-ist-39954
- Q53: Engadget, "Instagram is cracking down on DM spam": https://www.engadget.com/instagram-fights-dm-spam-with-limits-on-text-and-photos-165013992.html
- Q54: Metricool, "Is Instagram DM Automation Safe?": https://metricool.com/is-instagram-dm-automation-safe-rules-limits-and-best-practices/ ; ManyChat: https://manychat.com/blog/instagram-dm-automation-rules/
- Q55: GitHub Docs, Abrechnung von GitHub Actions: https://docs.github.com/en/billing/concepts/product-billing/github-actions
- Q56: GitHub Docs, Grenzen und Läufer: https://docs.github.com/en/actions/reference/limits ; https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Q57: Maestro, iOS und GitHub Actions: https://docs.maestro.dev/get-started/supported-platform/ios ; https://docs.maestro.dev/cloud/ci-integration/github-actions/maestro-github-action-for-ios
- Q58: AgentDeals, "Appetize Free Tier 2026": https://agentdeals.dev/vendor/appetize
- Q59: Appetize Preise: https://appetize.io/pricing ; https://support.appetize.io/plans-and-pricing
- Q60: BrowserStack Preise: https://www.browserstack.com/pricing?product=app-live
- Q61: ios-simulator-mcp: https://github.com/joshuayoes/ios-simulator-mcp
- Q62: idb-mcp: https://mcpservers.org/servers/askui/idb-mcp
- Q63: heise, "iPhone mirroring on the Mac: Useful function remains blocked in the EU": https://heise.de/-10453123
- Q64: MacRumors, "Apple Explains Why iPhone Mirroring Remains Unavailable in the EU on macOS Tahoe": https://www.macrumors.com/2025/06/18/apple-on-iphone-mirroring-still-not-in-eu/
- Q65: Mobbin Preise: https://mobbin.com/pricing.md
- Q66: Page Flows Preise (Drittseite): https://toolradar.com/tools/pageflows/pricing
- Q67: Adapty, State of Paywalls 2026: https://adapty.io/state-of-paywalls/report/ ; RevenueCat, "The ultimate guide to App Store rejections": https://www.revenuecat.com/blog/growth/the-ultimate-guide-to-app-store-rejections
