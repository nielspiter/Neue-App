# Nachgefragt (Arbeitsname, Projekt-id „kichat“)

**Zweck:** KI-Helfer für Menschen ab 60: Frage sprechen oder Foto zeigen, kurze große vorgelesene Antwort; Betrugs-Check für verdächtige Nachrichten.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.nachgefragt` (Vorschlag) |
| Proxy-ID | `askhelper` (`proxy/src/recipes/askhelper.ts`) |
| Abos | Vorschlag 4,99 €/Monat, 39,99 €/Jahr; gratis 3 Fragen am Tag |
| Daten | Frage (Text/Foto) an den KI-Anbieter über den Proxy; Verlauf nur auf dem Gerät |
| Zweig | `claude/kichat-leitbild` |

## App-Gerüst (erste Fassung, 14.12.2026)

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.nachgefragt` |
| Proxy-ID | `askhelper` (Text ohne Foto erlaubt, bis zu 4 Fotos) |
| Abos | `nachgefragt.premium.monthly` (4,99 €), `nachgefragt.premium.yearly` (39,99 €), kein Wochenabo |
| Gratis | 3 Fragen am Tag (eigener Zähler `DailyAllowance`), mit Abo faire Grenze 40 am Tag (Annahme, noch ohne Kostenmessung) |
| Aufbau | eigenes Menü unten (Fragen · Betrug? · Antworten), Profil oben rechts, das Fragezeichen aus Schnur mit dem runden Sprechknopf als Punkt |
| Aussehen | alle Farben, Schriften, Maße in `Sources/Style.swift` (`Look`); Grundstil wird nach der Abstimmung nur dort eingesetzt |
| Texte | 8 Sprachen, erzeugt mit `texte/texte.py` (dort ändern, dann ausführen) |

Daten: Frage als Text und gezeigte Fotos gehen über den Proxy an den KI-Dienst. Gesprochene Fragen werden auf dem iPhone
in Text umgewandelt (`requiresOnDeviceRecognition`); kann das iPhone die Sprache nicht ohne Internet, bittet die App ums Schreiben.
Antworten liegen als JSON in Application Support, Einstellungen und Vertrauensperson in den Einstellungen des iPhones.

Offene Punkte:
- Tagesgrenze im Abo (40) nach der ersten Kostenmessung des Rezepts prüfen (Bauhandbuch Schritt 4).
- „Nochmal einfacher“ und „Ausführlicher“ zählen je als Frage (jede kostet einen KI-Aufruf); steht unter den Knöpfen.
- Kern-Texte in Sie-Form kommen aus `texte/texte.py` (`core.…`, Liste `AppRecipe.coreKeys`).
- `SUPPORT_EMAIL` ist leer: Bis der Inhaber eine Adresse einträgt, bietet „Antwort melden“ Kopieren und die Hilfe-Seite an.
- **Vor dem Hochladen:** `askhelper` ist jetzt Fassung 5 (Texte bis 3.000 Zeichen, Krise, Notrufnummer des Landes, festes Betrugs-Netz, hohe Bildgenauigkeit).
  Diese Fassung im Vermittlungs-Dienst veröffentlichen, bevor die App hochgeladen wird (auf dem Sammelzweig liegt noch Fassung 1). Kosten der hohen Bildgenauigkeit dabei messen.

## Gestaltung „Die Schnur“ (Meisterentwurf 25.12.2026)

- Verschlungen = Frage, gerade = Antwort, Haken = Betrug. Alles gezeichnet in `Sources/Views/Cord.swift`, keine Fotos, darum keine Bildnachweise.
- **Ergebnis des Betrugs-Checks** (31.12.2026): Urteil zuerst (nie Grün), dann die Nachricht (bis 110 Zeichen ganz), der feste Rat in drei
  nummerierten Schritten an der Schnur in der Farbe des Urteils, ein gefüllter Anruf-Knopf. Unten fest „Vorlesen“, „In Not? 112 anrufen“ und
  „Schon geklickt oder bezahlt?“. Bei „Vorsicht“ steht der Haken neben dem Wort.
  Ohne Fund: graue Lupe, hohle Kreise, keine Schnur (nie ein Häkchen). Auf niedrigen Bildschirmen (unter 740 pt) stehen Schritte und Anruf vor der
  Nachricht; fest bleibt eine schlanke Zeile mit „Vorlesen“ und „Schon geklickt oder bezahlt?“, Notruf und KI-Hinweis folgen gleich nach dem Anruf.
- **Neue Fassung des Ergebnisses** (31.12.2026, `LookVariant.bold`, nur in Testversionen, Profil letzte Zeile „Gestaltung zum Testen“,
  `-lookVariant bold`; vor dem Einreichen `LookVariant.inThisBuild` auf `false`): keine Schnur mehr auf dieser Seite. Urteil mit Zeichen daneben,
  je Urteil eine eigene Form (`VerdictSign`: Haken im Achteck, Fragezeichen in der Raute, graue Lupe ohne Rahmen), darunter die Nachricht auf ihrer Karte
  (bricht nur zwischen Wörtern um) mit einem Satz zum Urteil (`verdictReason`; ohne Fund nur der Satz der App), dann drei Schritte je Urteil
  (`ScamWords.advice`) und „Mehr dazu lesen“. „Vorsicht“ behält den festen Rat; bei „Unklar“ und ohne Fund steht das Nachfragen unter bekannter Nummer
  zuerst. Jede Fassung nennt Zahlen, Antippen, Daten, Codes und Karten; eine Entwarnung gibt es nie. Vorgelesen und geschickt wird derselbe Rat.
  Fest oben rechts, auch beim Rollen: „Vorlesen“. Fest unten in jedem Urteil: Anruf und „Schon geklickt oder bezahlt?“ als Knöpfe, darunter leise „In Not? 112 anrufen“ und der KI-Hinweis, auch auf dem iPhone SE,
  nie neben „Vorlesen“ (größte Schrift: „Vorlesen“ und Notruf oben auf der Seite). Was neben den Schritten Platz hat, rechnet `ResultPlan`; auf dem
  iPhone SE steht die Nachricht ohne Karte über den Schritten, in so vielen Zeilen, wie Platz haben (höchstens drei; gekürzt nur zwischen Wörtern, mit „ganz lesen“), die ganze Karte samt Satz gleich unter dem ersten Bildschirm. Auf der Karte stehen Nachrichten bis drei Zeilen ganz, längere gekürzt mit „Ganze Nachricht zeigen“; dafür rutscht eher „Mehr dazu lesen“ nach unten. Auch die Schritte brechen nur zwischen Wörtern um. Maße je Bildschirmhöhe in `ResultFit`.
- Eigener Einstieg (`KlariloRoot`) und eigene Bezahlseite (`KlariloPaywall`, 40 Perlen, die hellen sind gratis); der Kern bleibt unverändert.
- Rot nur bei „Vorsicht“, „Schon geklickt oder bezahlt?“ und Notruf. Das Wort „Zettel“ gibt es für Nutzer nicht mehr, es heißt „Antwort“.
- Beispieldaten (`-seedDemo YES`) ersetzen vorhandene Antworten und tragen eine erfundene Vertrauensperson mit Filmnummer ein.
- Wunsch für den Store, nicht nötig: ein eigenes Foto eines Fernsehers mit „Kein Signal“ für die Store-Bilder.

## Sicherheit und eigener Nutzen (24.12.2026)

- **Kein allgemeiner Chat** (Apple 4.3): Antworten mit Schritten statt Gesprächsverlauf, Vorlesen mit wanderndem Satz, Betrugs-Check mit
  festem Urteil, Seite „Schon geklickt oder bezahlt?“ ohne KI und ohne Internet (erst „Was ist passiert?“, dann nur die passenden Schritte, alle bleiben erreichbar), Schicken an die Vertrauensperson ohne Betrüger-Link.
- **Festes Betrugs-Netz** (`ScamNet.swift`, 28.12.2026): 70 Merkmale in 8 Sprachen, seit Lauf 2 mit allgemeinen Regeln (Aufforderung und Geldbetrag, Guthabenkarte kaufen, Freigabe in der Bank-App, Abholung von Geld oder Karte, Link beliebiger Endung), auf dem iPhone, ohne KI, Internet, Zustimmung und Abo; liest auch Text auf Fotos
  (`PhotoText.swift`). Das strengere Urteil gewinnt immer, „sicher“ gibt es nicht (`Guard.swift`). Regeln nur in `netz/regeln.py` ändern, dann
  `python3 Apps/Nachgefragt/netz/erzeugen.py`: schreibt App und Rezept zugleich. Beispiele für die Tests: `Tests/nachrichten.json` (alles erfundene Namen und Adressen).
  Gemessen mit fremden Nachrichten (28.12.2026, Lauf 2): 77 % erkannt. Nirgends eine Trefferquote versprechen.
  Grenze: Neuartige, ungewöhnlich formulierte Maschen übersieht ein festes Netz; darum bleibt die KI die zweite Schicht und es gibt nie eine Entwarnung.
- **Fester Rat** (`scam.fixed`: nichts zahlen, nichts antippen, keine Daten, Codes oder Karten herausgeben, selbst unter bekannter Nummer anrufen) bei jedem Ergebnis des Betrugs-Checks und bei jeder Meldung ohne Ergebnis, einmal.
  In der neuen Fassung bei „Unklar“ und ohne Fund dieselben Warnungen in anderer Reihenfolge (`scam.steps.unclear`, `scam.steps.harmless`).
  Ohne Fund heißt es „Kein klares Zeichen gefunden“ in Grau; Titel, Gründe und Rat kommen dann nur aus der App.
- **„In Not? 112 anrufen“** (Nummer des Landes) und das Krisentelefon des Landes stehen auf der Zustimmungs-Seite, beim Warten, auf jeder Antwort ohne Notfall-Kasten, unter jeder Meldung ohne Antwort und auf der Bezahlseite nach einer Frage.
- **Ohne KI-Dienst** gibt es nie ein Beispiel als Antwort, sondern eine Meldung; bei Verdacht die feste Prüfung mit dem Hinweis „nur auf dem iPhone geprüft“.
- **Geheime Angaben** (`SecretFilter`): PIN, TAN, Passwort, IBAN, Karten-, Steuer- und Ausweisnummer und Bestätigungscodes werden im Text zu „•••“, bevor etwas gespeichert, gesendet oder geteilt wird.
- **Notfall und Krise** (`Safety.swift`): Erkennung auf dem iPhone in 8 Sprachen, schon beim Schreiben, auch mit Tippfehlern (`Typos`), vor Zustimmung, Bezahlseite und Tagesgrenze; zählt nicht als Frage.
- **Notruf** (Stand Dezember 2026): 112 in der EU, IS, LI, CH, TR, AL, GE, MD, MK, ME; NO 113; GB/IE 999; US/CA/MX/AR/PR/EC/CR/UY 911; BR 192, CL 131, CO 123, PE 106,
  JP 119, HK 999, CN 120, AU 000, NZ 111. Alle anderen Länder: „örtlicher Notruf“ ohne Nummer. Quellen: EENA (112 in Europa), Behördenseiten der Länder.
- **Nummern** (Stand Dezember 2026, vor jeder Veröffentlichung prüfen): DE 116 123, AT 142, CH 143, GB/IE 116 123, US/CA 988, FR 3114, ES 024,
  IT 02 2327 2327 (nur 9 bis 24 Uhr), PT 1411, NL 0800 0113, BE 1813 / 0800 32 123, PL 800 70 2222, BR 188, AU 13 11 14, NZ 1737; sonst findahelpline.com.
  Quellen: findahelpline.com, Seiten der Träger und Behörden (familienportal.de, telefonseelsorge.at, samaritans.org, 988.ca, sante.gouv.fr, sanidad.gob.es, portugal.gov.pt, rijksoverheid.nl, gov.pl, cvv.org.br, telefonoamico.it). Sperr-Notruf 116 116 und Schritte: Verbraucherzentrale.
- **Antwort melden** (Apple 1.2): Grund, sichtbarer Text, Versand nur durch den Nutzer.
- **Neue Fassung**: Das Urteil eines Betrugs-Checks wird dadurch nie milder; die Fassung davor bleibt abrufbar.

## Wünsche an den Kern

1. `TabShell`: Reiter-Wörter auch bei den Bedienungshilfe-Schriftgrößen zeigen (heute nur Symbole); deshalb eigenes Menü.
2. Antwortsprache für die KI als Einstellung (`AppLanguage.current` liest nur `Locale.preferredLanguages`); die App setzt dafür
   `AppleLanguages` nur für sich selbst.
3. Gratis-Zähler je Tag im `AccessGate` (heute nur Gesamtzahl), dann kann die App ihren eigenen Zähler weglassen.
4. Kern-Texte wahlweise in der Sie-Form (heute je App überschrieben).
5. Zustimmungs-Bildschirm (`AIConsentView`) öffentlich machen, damit Apps ohne `ScanFlowView` ihn nutzen können.
