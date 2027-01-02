# Margino (Korrekturhilfe, Ordner Rotstift)

**Zweck:** Hausaufgabe, Test oder Klassenarbeit fotografieren und in einer Minute sehen, was richtig ist, mit Punkten,
Notenvorschlag, kindgerechten Erklärungen und passenden Übungsaufgaben.

**Zielgruppe:** Eltern von Schulkindern, Lehrkräfte und Nachhilfe in Deutschland und Österreich. Die Nutzer sind
Erwachsene; die Inhalte sind Arbeiten von Kindern.

| Was | Wert |
|---|---|
| Name | **Margino** (Claude + Astra, 15.12.2026); Ordner und Bundle-ID bleiben intern „Rotstift“ |
| Bundle-ID | `com.nielspiter.rotstift` |
| Proxy-ID | `correction` (`proxy/src/recipes/correction.ts`) |
| Abos | `rotstift.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `rotstift.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
| Gratis | 3 Korrekturen (unlesbare Fotos zählen nicht) |
| Aufbau | Menü klassisch, Fragebogen mit Abschnitten, Antworten als Zeilen, linksbündig, direkt zur Kamera, eigene Bezahlseite (`PremiumPage`), Analyse als Liste zum Abhaken, Hochformat-Rahmen, Nachbereitung als „Der Weg zur Aufgabe“ |
| Aussehen | „Textmarker statt Rotstift“: das fotografierte Blatt im Mittelpunkt. Gelb heißt „Hier wartet eine Frage“, durchgestrichen „war falsch, ist geklärt“ (bei Rechnungen steht die richtige Lösung daneben oder darunter), Haken „stimmt“ (derselbe Haken in Grau: erledigt), gestrichelt „nicht sicher gelesen“, Stift nur „üben“. Die App zeichnet keine Randlinie; sie steht nur im Foto des Kindes. Hauptknopf schwarze Kapsel, Nebenweg graue Kapsel. Selbst herausgefunden: Die richtige Lösung steht groß im Heft neben der durchgestrichenen, darunter bei kleinen Malaufgaben ein Punktfeld in voller Breite (7 · 8 ist 8 · 8 ohne eine Reihe, die weggenommene Reihe steht als leere Kreise da). Ist eine Arbeit ganz geschafft, steht die ganze Rechnung groß in der eigenen Handschrift da |

## Eigener Nutzen
- Bis zu vier Seiten pro Arbeit.
- Aufgabe für Aufgabe: Zeichen neben dem Blatt (Haken, halbe gelbe Scheibe, gelbes Fragezeichen, gestricheltes Fragezeichen; in freien Texten so viele wie Fehler in der Zeile), Fehlerstelle mit dem Textmarker, Punkte und Antwort.
- Unsicher gelesene Stelle („124 oder 144?“) als eigener Schritt (`ReadingFlow`), vor jeder Denkfrage. Bei der Denkfrage ist „Antwort prüfen“ erst mit einer Eingabe aktiv; die Lösung steht nie von selbst da.
- Umschalter **„Eltern / Kind“**. Eltern: Notenvorschlag mit Schlüssel, Punkte, Fehlerart, Lösung mit dem Zusatz „Nur für Eltern“.
  Kind: eine Denkfrage, danach ein Tipp, keine Note und keine Lösung.
- Eindeutig rechenbare Aufgaben kann das Kind neu beantworten; geprüft wird nur auf dem iPhone (`AnswerCheck`), nichts wird gesendet.
  Alle anderen Aufgaben haben kein Eingabefeld.
- Note wird auf dem Gerät berechnet, passend zum Land des iPhones: Deutschland 1 bis 6 mit Tendenz und Oberstufe 0 bis 15 Punkte,
  Österreich 1 bis 5, Schweiz 1 bis 6, Frankreich 0 bis 20 (Grundschule 0 bis 10), Spanien und Italien 0 bis 10, Niederlande 1 bis 10,
  Portugal 1 bis 5 und ab Klasse 10 0 bis 20. Andere Länder: nur Prozent, keine erfundene Note. Im Profil jederzeit umstellbar.
  Bestehensgrenze einstellbar (DE, AT: 40 bis 60 %), ganzer Schlüssel einsehbar.
- Aufsätze und freie Texte: Hinweise statt Note, keine Punkte, kein Prozentwert, zählen nicht im Lernstand.
- Nachbereitung je Arbeit als Fahrplan: gemeinsam ansehen → Fehler verstehen → drei Übungsaufgaben → nach einer Woche wiederholen.
- Mappe mit „Noch zu klären“ und „Geklärt“ (Fächer-Auswahl ab neun Arbeiten), Lernstand mit Verlauf, Fächer-Schnitt, typischen Fehlerarten und Abzeichen.
- Lernprofile für mehrere Kinder oder Klassen als Tier-Symbole, **ohne Namen**.

## Schutz von Kindern und Daten
- Die App fragt nie nach Namen, sucht Felder für Name, Klasse, Schule und Anschrift in acht Sprachen und schwärzt sie; Zeilen ohne Feldwort („Mia Muster, 4b“) findet sie nicht, der Nutzer prüft die Vorschau. Die KI ist angewiesen, sichtbare Namen nicht zu übernehmen.
- Gesichter erkennt die App nicht. Vor dem Senden steht der Hinweis, sie selbst abzudecken; an den Feldern für Hinweis und Rückfrage steht „keine Namen“. Geprüft wird das nicht.
- Ohne Adresse des KI-Dienstes gibt es kein Ergebnis: ehrliche Meldung, nichts gesendet, gezählt oder gespeichert. Beispiel-Ergebnisse nur für Bildschirmfotos (`-shotScan`).
- Reine Rechnungen und Gleichungen mit einer Lücke rechnet die App mit genauen Brüchen nach (`SumReader`, `AnswerCheck`), dazu vergleicht sie Antwort und Lösung der KI. Passt etwas nicht, bleibt die Aufgabe offen, bis ein Mensch entscheidet. Einfache Größen („3 m = 300 cm“) und „20 % von 50“ rechnet sie auch (`QuantityReader`). Bei „6 : 1/2“ gilt die übliche Lesart (12); passt eine Zahl nur zur anderen (3), bleibt die Aufgabe offen.
- Liegt ein schwarzer Balken über einer Aufgabe, wartet sie immer auf einen Menschen: Das Rezept meldet `covered`, und die App sucht die Balken selbst auf dem Foto (`CoveredTasks`). Das ist eine Hilfe, keine Garantie; der Hinweis beim Schwärzen bittet, solche Balken wegzutippen. Lässt die KI eine Aufgabe ganz weg, steht bei der Note ein Hinweis, aber nur, wenn eine Nummer fehlt und dort auch ein Balken liegt: Lücken wie „Nr. 3, 5, 7“ sind bei Hausaufgaben üblich.
- Verlangt die Aufgabe eine Form (gekürzt, Dezimalzahl, gemischte Zahl, Bruch, Einheit) und fehlt nur sie, bleibt das Urteil der KI, mit dem Grund „Der Wert stimmt, gefragt war …“ (`FormCheck`). Unter dem Lösungsweg des Kindes steht, dass die App sich irren kann.
- Die App schreibt nie eine selbst gerechnete Zahl in Antwort oder Lösung. Passt eine Entscheidung nicht zum gelesenen Text, steht ein Vermerk dabei (Ergebnis, Mappe, PDF, Kinderansicht).
- Gespeichert wird auf dem iPhone (SwiftData). Geschwärzte Fotos gehen zur Auswertung an den KI-Dienst; er kann Anfragen bis zu 30 Tage aufbewahren.
- Löschen einer Arbeit entfernt auch das Zwischenergebnis der Auswertung, erzeugte PDFs und ihre Erinnerungen.
- Hinweis überall: Vorschlag der KI, es gilt die Bewertung der Lehrkraft.
- App-Store-Einstufung: 4+; Kategorie Bildung. Nicht für die Kinder-Kategorie gedacht (Nutzer sind Erwachsene).

## Neue Gestaltung zum Testen
„Heute“ gibt es zusätzlich mit dem ganzen Blatt als einem großen Bild von Rand zu Rand (`Sources/Views/TodayPage.swift`, `SheetStage.swift`): oben Thema, Stand und was Gelb heißt, im linken Rand des Papiers die Zeichen. Darunter liegt eine Karte mit runden Ecken: „Aufgabe a“, die Hilfefrage, „7 · 8 =“ mit leerem Feld. Hauptknopf, Kamera und darunter der Hinweis zu KI und Lehrkraft (getrennt davon der Rest der Gratis-Korrekturen) stehen fest über der Menüleiste. Die gefragte Stelle hat auf dem Blatt und am Zeichen im Rand einen kräftigen schwarzen Rand.
Unsichere Stelle: nur sie ist auf dem Blatt gestrichelt umrahmt; in der Karte Nahaufnahme, „Steht da „124“?“ und „Ja“ / „Nein, anders“ (eintippen, was dasteht). Die zweite Lesart erscheint nie, weil sie oft die Lösung ist. Kennt die App keine zwei Lesarten, führt nur „Aufgabe e prüfen“ weiter.
Derselbe Aufbau gilt für Diktat, Aufsatz, geklärte Arbeiten, mehrere Seiten (wischen) und die leere Seite: Beispielblatt mit dem Schild „Beispiel“, „Sieh, wo es hakt“, ein Satz, Knopf, darunter wohin das Foto geht und dass Namen vorher abzudecken sind; „Das verlässt dein iPhone“ öffnet den vollen Wortlaut (`PhotoGoesTo`). Das Blatt bekommt den Platz, den Kopf und Karte übrig lassen (`TodayStack`, `SheetFit`); passen nicht alle Zeilen, bleiben die um die Frage und „Rest der Arbeit ansehen“; das Blatt endet dann nach einer ganzen Zeile. Bei großer Schrift rollt alles, der Hauptknopf steht dann zuerst in der Karte.
Umschalten: Profil, unter „Sprache“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Offene Punkte
- Name „Margino“ vor dem Start auf Markenrechte und App-Store-Verfügbarkeit prüfen (koordination/FUER_NIELS_AM_ENDE.md).
- Notenschlüssel unterscheiden sich je Bundesland und Schule; der eingebaute ist ein üblicher Vorschlag.
- Qualität mit echten Fotos von Handschrift prüfen (besonders Grundschule) und den Prompt danach schärfen.
- Später möglich: Lehrplan-Themen je Klassenstufe, Klassensatz-Modus für Lehrkräfte.

## Datenblatt (Messlatte 3.0, Regel 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung verlässt das Gerät nur, was hier steht. **Wann:** erst nach der
Zustimmung zur KI-Auswertung und nur, wenn der Nutzer „Auswerten“ tippt; bei Ablehnung nichts. **An wen:** unseren
Vermittler (Cloudflare Worker, speichert nichts) und von dort an den KI-Dienst (derzeit OpenAI). Ein gespeichertes
Ergebnis wird auf dem Gerät wiederverwendet, ohne neuen Versand.

| Feld | Inhalt | Warum |
|---|---|---|
| Fotos | bis zu 4, auf dem iPhone verkleinert (längste Seite 1280 px) und neu als JPEG gespeichert, dadurch ohne Ortsangaben. Vor dem Senden: Zeilen mit Name, Vorname, Klasse, Datum, Schüler, Schule, Lehrkraft oder Anschrift im oberen Drittel werden auf dem iPhone schwarz überdeckt (Texterkennung auf dem Gerät), weitere Balken zieht der Nutzer selbst; gesendet und gespeichert wird nur das geschwärzte Foto. Die Erkennung ist eine Hilfe, keine Garantie: Namensfelder werden nach Möglichkeit überdeckt, du prüfst die Vorschau vor dem Senden. | die Auswertung |
| `app`, `locale`, `region` | App-Kennung, Sprache und Land der App | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung dieser Installation, kein Name | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `role` | Rolle aus dem Fragebogen (Lehrkraft, Nachhilfe, Eltern) | Ton und Strenge |
| `level` | Schulstufe aus dem Fragebogen (Grundschule, Sek. I, Oberstufe) | richtige Erwartung an Lösungen |
| `services` | Kennung des KI-Dienstes, dem der Nutzer zugestimmt hat (z. B. `openai`), vom Kern beigelegt; kein Personenbezug | der Vermittler sendet nur an diesen Dienst |

Belegt am gebauten Stand: `Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht sie Feld für Feld mit dieser Liste.

Nicht gesendet: Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Ohne Zustimmung geht keine Anfrage hinaus: `Tests/DataSheetTests.swift`
(`testNoRequestWithoutConsent`) baut den Client wie im Betrieb (mit dem zugestimmten Dienst wie `CoreServices`) und
prüft, dass ohne Zustimmung nichts abgefangen wird. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am
gebauten Stand, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- Keine zwingenden. Schön wäre: Seiten in der Kamera nachträglich umsortieren oder löschen können.

## Familien-Baustein (Champion der Familie „Prüfen/Erklären“ mit Briefklar)
Diese Teile sind so gebaut, dass sie sich später als gemeinsamer Baustein herauslösen lassen:
- **Text-Prüfung** (`TextReview`, `TextCorrection`, `TextReviewCard`): Originaltext mit markierten Fehlern,
  korrigierte und verbesserte Fassung, Fehler je Art mit Regel. Hängt nur an `T()` und `Theme`, nicht an Rotstift-Daten.
- **Wiederkehrende Fehler** (`Insights.recurring`): zählt Regeln über alle Einträge (Zahl der Einträge, nicht Treffer).
- **Fehler-Sammlung + Übungsblatt-PDF** (`MistakeCollectionView`, `PracticeSheet`): Sammlung nach Kategorie, PDF mit
  getrennten Lösungen. Als Baustein: Einträge als Protokoll (Frage, Fehler, Richtig, Erklärung) statt `CorrectionAnalysis`.
