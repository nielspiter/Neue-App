# Entdeckerfuchs

**Zweck:** Ein Kind fotografiert zusammen mit einem Elternteil ein Ding, ein Tier oder eine Pflanze. Der Fuchs sagt,
was es ist und wie sicher er sich ist. Dann liest er eine kurze Erklärung vor, stellt ein Mini-Quiz und
zeigt eine kleine Entdecker-Aufgabe aus der festen Liste der App. Der Fuchs trägt den ausgeschnittenen Fund in seinen Bau.

**Zielgruppe:** Familien mit Kindern von etwa 3 bis 11 Jahren. **Eingerichtet und freigegeben wird die App von den
Eltern** (Familien-App, nicht Apples Kinder-Kategorie, siehe „Offene Punkte“).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.entdeckerfuchs` |
| Proxy-ID | `kids` (`proxy/src/recipes/kids.ts`) |
| Abos | `entdeckerfuchs.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis), `entdeckerfuchs.premium.monthly` (3,99 €). **Kein Wochenabo.** |
| Gratis | 3 Entdeckungen pro Tag, für immer (die App zählt selbst). Bau, Quiz, Vorlesen, Wochenbericht immer frei. Abgelehnte, unklare und wiederholte Fotos zählen nicht. |
| Aufbau | Leiste mit drei Zielen (Start, Bau, Quiz), „Eltern“ mit Schloss oben rechts, eigene Begrüßung (`WelcomePage`) und eigene Fragenseiten (`FoxQuestions`, Antworten im Speicher des Kerns), eigener Entdecken-Ablauf, eigene Bezahlseite hinter der Elternsperre, Elternbereich mit vier Unterseiten |
| Farben | Eine Aktionsfarbe `#D9480F` (flach). Himmel `#EDF6FF`, Erde `#C9E6FF`, Kammern weiß, Gras nur als Kante; dunkel = Nacht (`Sources/Scenes.swift`). SF Rounded |
| Bildmotiv | Der Fuchsbau im Querschnitt: oben die Wiese, darunter Kammern mit Gängen. Jedes Thema ist eine Kammer, der Fuchs winkt, sitzt, springt, schnüffelt, schaut heraus oder schläft (`Views/FoxView.swift`) |
| Markenzeichen | Das iPhone schneidet den Fund aus (Apple Vision), alle mit demselben hauchdünnen Rand und einem Bodenschatten. Findet es kein sauberes, ganzes Motiv (`SubjectForm`): das Foto in einer runden Öffnung. Einzelheiten: `LEITBILD.md` |
| Sprachen | Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch; Auswahl im Elternbereich (`entdeckerfuchs.language`), auch für Vorlesen und Antworten |

## Eigener Nutzen
- **Alles erkennen, nicht nur Natur:** Bagger, Schneebesen, Brücke, Wolke, Stein, Tier, Pflanze.
- **Unsicherheit als Spiel:** Sicherheitsstufe in Kindersprache. Rät der Fuchs nur, fragt er erst nach einem Merkmal. Sagt das Kind
  „Nein“, nennt er seine zweite Vermutung und schaut auf Wunsch noch einmal hin. Geratenes bleibt auch im Bau „Vielleicht …“
  oder „unbekannt“ und kommt nie ins Quiz. Den Namen kann ein Erwachsener dort berichtigen.
- **Vorlesen** mit der Stimme des iPhones in der Sprache des Textes (automatisch oder auf Knopfdruck).
- **Ohne Hinweis bleibt nur, was sicher harmlos ist** (`HarmlessThings.swift`): Der ganze Name steht auf einer kurzen Liste (Stuhl, Ball,
  Buch …, acht Sprachen), die KI ist sicher und meldet keine Gefahr. Alles andere trägt den freundlichen Hinweis „Komm, wir fragen einen
  Erwachsenen!“, Tiere, Pflanzen, Pilze und Beeren immer. Erkennen Warnliste (`HazardWords.swift`) oder KI eine Gefahr, steht dort ein
  deutliches Schild. Auch vieles Harmlose bekommt so den Hinweis; das ist gewollt.
- **Pilze und die gefährlichsten Funde tragen immer das Schild** (`WorstFinds.swift`): jeder Pilz, Giftpflanzen, Giftschlangen, Kampfmittel, Spritzen,
  Medikamente, Knopfzellen, Magnete und Ähnliches, acht Sprachen. Die Liste verstärkt nur; was fehlt, behält den Hinweis.
- **Fuchs-Lexikon** (`Lexicon.swift`, `Resources/Lexikon`): 138 häufige Funde und 35 Gruppen mit festen Texten für drei Altersstufen, einem Merkmal,
  einem Rätsel und zwei Nachfragen, acht Sprachen, ohne Internet. **Die KI schreibt keinen Satz, den ein Kind sieht**; sie nennt Name, Oberbegriff und
  Kennung (`lexicon_id`). Unbekannte Kennung, geratener Fund oder Widerspruch: nur der Gruppentext ohne Rätsel. Mit Schild nie Rätsel, Nachfragen
  oder Merkmal; Tiere mit Schild (Löwe, Krokodil) bekommen trotzdem ihren eigenen oder den Gruppentext. Ohne Gruppe und bei Pilzen bleiben die allgemeinen Sätze (`FindFacts.swift`). Das gilt auch für alte Einträge, im Buch und beim Vorlesen.
- **Feste Aufgaben** (`Tasks.swift`): je Alter (3–5, 6–8, 9–11) und Art des Funds, immer mit „zusammen mit einem Erwachsenen“.
  Aufgabentexte der KI werden nicht gezeigt. Unter 6 nichts mit Rädern, Strom, Metall oder Kleinteilen.
- **Der Bau** nach Themen, Verlauf, Abzeichen ohne Zeitdruck. Dasselbe Ding zählt als wiedergefunden, nicht doppelt (zwei „Hunde“ oder ein roter und ein blauer Ball bleiben getrennt). Ein Bau je Familie,
  nicht je Kind; die Altersstufe gilt für alle.
- **Quiz aus dem eigenen Bau** ohne Internet, Lieblingsthemen zuerst, mit Farbfeldern für Kinder, die noch nicht lesen. Falsche Antworten kommen zuerst aus derselben Kammer;
  Ober- und Unterbegriffe (Käfer/Marienkäfer) stehen nie zusammen zur Wahl.
- **Aufgabe des Tages** und Monats-Aufgabe, die das iPhone anhand der erkannten Merkmale selbst abhakt.
- **Elternbereich hinter der Elternsperre:** Wochenbericht mit Gesprächsideen, Kind, Entdecker-Buch als PDF, Samstags-Erinnerung,
  Bilder im Bau, Erlaubnis geben/zurücknehmen, Abo, Sprache, Daten löschen, Hilfe.

## Datenblatt (was das iPhone verlässt)
Zur Auswertung werden Foto und die hier genannten Angaben übertragen. Bau, Quiz und Einstellungen werden lokal gespeichert.

| Feld | Wann | An wen | Zweck |
|---|---|---|---|
| Foto (verkleinert, als JPEG neu erzeugt, ohne Ort und Kameradaten) | nur nach Foto machen/aussuchen, nur mit Eltern-Erlaubnis, nur wenn das iPhone keinen Menschen erkannt hat | Vermittler (Cloudflare Worker) → OpenAI | Erkennen |
| Eingetippter Name nach „Das stimmt nicht“ (höchstens 60 Zeichen) | nur beim erneuten Fragen, nur nach der Elternsperre | dito | bessere Erkennung |
| Festes Kennzeichen `lexicon: 1` | mit jedem Foto | dito | sagt der KI, dass die App eigene Texte hat |
| Sprache, Land (z. B. `de`, `DE`) | mit jedem Foto (Kern) | dito | Sprache der Antwort |
| Zufällige Gerätekennung | mit jedem Foto (Kern) | nur Vermittler | Missbrauchsbremse; steht in `PrivacyInfo.xcprivacy` als Geräte-Kennung |

Ohne eingerichtete KI-Adresse wird nichts gesendet, gespeichert oder gezählt; die App sagt, dass es gerade nicht geht, und zeigt kein Beispiel.

Nicht übertragen: Name, Alter und Altersstufe, Lieblingsthemen, Ort, Funde im Bau, Quizergebnisse, Erlaubnis-Datum.

## Schutz (in der App selbst gelöst)
- **Elternsperre** (Rechenaufgabe mit Zahlwörtern, nach drei falschen Antworten eine Minute zu, auch nach Schließen und Öffnen, im Hintergrund wieder zu, wird vorgelesen) vor: Zustimmung,
  Bezahlseite, Elternbereich, Senden eines selbst getippten Namens, Löschen eines Fundes, iPhone-Einstellungen, allen Links nach außen. Ein Kind sieht nie einen Preis;
  sind die Gratis-Entdeckungen weg, „schläft der Fuchs“ bis morgen.
- **Zustimmung vor dem ersten Foto** (Apple 5.1.2(i)) mit Namen der Dienste, jederzeit zurücknehmbar.
- **Keine Menschen:** Das iPhone sucht vor dem Senden nach Gesichtern und Menschen (Apple Vision, ohne Internet) und hält solche Fotos
  zurück. Das klappt nicht immer; so steht es auch in der Zustimmung. Zusätzlich lehnt die KI Personen ab.
- Im Bau liegt der ausgeschnittene Fund. Gelingt das Ausschneiden nicht, ein runder Ausschnitt des Fotos, auf dem auch Hintergrund zu
  sehen sein kann (so steht es in der Zustimmung). Eltern können das Aufheben der Bilder ausschalten.
- Ohne Internet lassen sich höchstens fünf Fotos aufheben; sie werden nach dem Anschauen oder beim Löschen entfernt.
- Keine Werbung, keine Analyse-Werkzeuge, keine Mitteilungen an das Kind, keine Serien, die verfallen.

## Offene Punkte (Niels)
- **Rechtsfrage (vor dem Einreichen):** Familien-App außerhalb der Kinder-Kategorie (Vorschlag) oder Kinder-Kategorie?
  Apple erlaubt in der Kinder-Kategorie kaum Weitergabe an fremde Dienste; außerhalb darf im Store-Text nicht
  „für Kinder“ stehen. Dazu: Reicht die Eltern-Zustimmung für Fotos, die ein Kind macht, nach DSGVO und den
  Nutzungsbedingungen von OpenAI? Vorschlag: vor dem Start kurz von einer Fachperson für Datenschutz prüfen lassen.
- Name „Entdeckerfuchs“ im App Store prüfen. In Name, Untertitel und Beschreibung nie „für Kinder“ (Apple 2.3.8, nur in der Kinder-Kategorie erlaubt).
- Datenschutz-Angaben im App Store: „Fotos“, „Andere Benutzerinhalte“ (getippter Name) und „Geräte-ID“, nicht mit der Person verknüpft, kein Tracking.
- Name, Anschrift und Support-Adresse in `docs/entdeckerfuchs/privacy.html` und `support.html`.
- App-ID, App in App Store Connect und zwei Abos (ohne Wochenabo) anlegen, wie in `docs/EINRICHTUNG.md`.
- Altersfreigabe im App Store: 4+.
- In App Store Connect bei beiden Abos **Familienfreigabe** einschalten (gilt dann für die ganze Familie).

- **Vor dem Hochladen das Rezept `kids` veröffentlichen** (`proxy/src/recipes/kids.ts`, neue Felder `group` und `lexicon_id`, keine Aufgaben mehr).
  Die App verträgt auch die alte Fassung, und das neue Rezept verträgt alte Apps.

## Neue Gestaltung zum Testen
- **Start:** Aufgabe groß mit Farbfleck (nur bei reinen Farbaufgaben, `Mission.dotColor`), „Vorlesen“ oben links, Schutzsatz fett mit Zeichen,
  Fuchs auf der Wiese, großer runder Foto-Knopf, darunter die Kammer mit den letzten Funden oder den wartenden Fotos.
- **Gefahr-Seite** (nur bei erkannter Gefahr): „Vorsicht!“ groß, darunter drei große Zeichen mit Wort (`DangerSign`), der Fund groß auf der Wiese, das Warndreieck direkt an ihm (nur am Rand überlappend), der Himmel geht weich in die Erdfarbe über, Name und ein Satz.
  Der Schutzsatz steht nicht noch einmal da, wird aber immer vorgelesen (auch von VoiceOver). Nur bei „Stopp! Bleib weg davon“ bleibt er stehen: Das sagt kein Zeichen.
  Auf kleinen iPhones steht der Fund mit Warndreieck in der Kammer neben Name und Satz.
  Batterien und Knopfzellen haben eigene Sätze (`FindFacts.battery`), zuerst immer: verschluckt sehr gefährlich.
- **Ergebnis** (`BoldFind.swift`): Name groß oben („Ein Marienkäfer“), darunter die Sicherheit, der Fund riesig auf der Kuppe der Wiese, der Fuchs klein daneben.
  Der Schutz steht immer vor dem Bild auf eigenem Feld, mit denselben Zeichen wie auf der Gefahr-Seite, aber kleiner und ohne „Vorsicht!“ (`DangerSign.friendly`), und darunter immer der ausgeschriebene Schutzsatz (SOLL P6). Die Worte an den Zeichen entfallen hier, weil der Satz dasselbe sagt. In der Kammer steht genau ein Satz. Die übrigen Sätze liest „Vorlesen“ vor, zu lesen sind sie unter „Mehr vom Fuchs“ (`FoxMoreSheet`). Beide Knöpfe stehen immer im ersten Bild.
  KI-Hinweis in einer Zeile und daneben klein, aber in dunkler Tinte „Das stimmt nicht“ stehen fest über dem Knopf; passt beides nicht nebeneinander, steht der Link darunter. Ohne sauberen Ausschnitt: das eigene Foto groß, der Fuchs davor.
- **„Ich bin nicht sicher“:** Die Ja/Nein-Frage ist die eine Aufgabe, mit kräftigen Knöpfen und Daumen; das eigene Foto steht neben dem Vorschlag. Foto-Tipp und „Das stimmt nicht“ kommen erst nach der Antwort. Auf kleinen iPhones steht der Fund neben der Frage.
- Bedienungshilfen-Schriftgrößen: bisheriger Aufbau.
- Umschalten: Elternbereich, „Gestaltung zum Testen“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
  Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

In beiden Fassungen: Neben einem Warnschild steht nie „sicher“ über dem Namen (`FindAnalysis.nameLead`), sonst „Sicher erkannt“.

## Fotos vor dem Store
Alle Beispielfotos sind gemeinfrei, unter Unsplash-Lizenz oder mit KI erzeugt (Taschenuhr, Stuhl, Batterien; `Resources/DemoPhotos/LIZENZEN.md`). Für die Store-Bilder besser ersetzen:
- **Bagger oder Spielzeugauto:** seitlich, freigestellt; zeigt, dass die App nicht nur Natur kann.

## Wünsche an den Kern
- `ScanFlowView`: Prüfschritt vor dem Senden (`beforeUpload: (UIImage) async -> Bool`), z. B. Gesichter-Sperre, damit
  Apps wie diese den Kern-Ablauf nutzen können.
- Elternsperre im Kern: Bezahlseite, Zustimmung (A21) und Links im Profil optional hinter eine Sperre legen.
- `AccessGate`: Gratis-Auswertungen **pro Tag** statt insgesamt (Messlatte B6.4); bis dahin zählt die App selbst und
  der Kern-Profilbereich zeigt die Tageszahl als „Gratis übrig“ an.
- `CoreSettingsView`: Bereich „Abo“ ohne Kaufknopf, wenn die App die Bezahlseite selbst öffnet.
- Zufällige Gerätekennung löschbar machen (öffentliche Funktion), damit „Alle Daten löschen“ sie mitnehmen kann.
- `languageName` im Vermittler um Niederländisch und Polnisch ergänzen (kids.ts hat bis dahin eine eigene Liste).
