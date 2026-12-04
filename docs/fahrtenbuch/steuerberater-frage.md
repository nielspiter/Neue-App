# Fahrtenbuch: Frage an eine Steuerberatung (Vorbereitung für den Fragebogen)

Stand 2026-12-04. Alle Rechtsangaben stammen aus der öffentlichen Konkurrenz-Erfassung (`/mnt/project-files/konkurrenz-erfassen/apps/04-fahrtenbuch.md`, Abschnitt 4: BMF-Schreiben 04.04.2018, BFH-Beschluss VI B 37/23 vom 12.01.2024, Vimcar- und Driversnote-Hilfeseiten, Forvis Mazars). Ich bin keine Steuerberatung; was hier steht, ist die **Prüfliste**, nicht die Antwort.

## Teil A: Für Niels (einfach)

**Worum geht es?** Wer einen Firmenwagen auch privat fährt, kann beim Finanzamt ein Fahrtenbuch statt der 1-%-Regel nutzen. Das Finanzamt prüft dann das Fahrtenbuch, nicht die App. Ein Siegel gibt es nicht. Wichtig ist, dass man im Buch **nichts heimlich ändern kann**. Unsere App speichert alles nur auf dem iPhone. Das ist gut für den Datenschutz, aber schwerer zu beweisen. Eine Fachperson soll sagen, ob unsere Lösung dafür reicht und welche Sätze wir in der App und im Store ehrlich schreiben dürfen.

**Was kostet das?** Ich kenne keinen belegten Preis. Ich habe kein Angebot eingeholt und schätze nichts. Vorgehen: Zwei bis drei Steuerberatungen mit Schwerpunkt Selbständige/Fahrzeuge um ein **Festpreis-Angebot für ein Kurzgutachten** bitten (Fragen unten, ca. zwei Seiten Unterlage von uns). Das Angebot kommt zu dir; ohne dein Ja wird nichts bestellt (Geld/Vertrag).

**Was kann schon ohne Prüfung gebaut werden?** Alles, was keine Steuerzusage braucht: Erfassung, Liste, Orte, Fristen, Tacho-Foto, Jahresübersicht, Export. Die Prüfung entscheidet nur, welche Worte wir benutzen dürfen und ob die Unveränderbarkeit so reicht. Die Bau-Entscheidung liegt beim Koordinator (der Auftrag sagt: Bau erst nach dieser Frage).

## Teil B: Was genau zu prüfen wäre (Fragenliste für die Fachperson)

Zu jedem Punkt: Was wir tun, und die Frage.

1. **Pflichtangaben.** Wir erfassen je Dienstfahrt Datum, Start- und Zielort mit Adresse, Kilometerstand vor und nach der Fahrt, Fahrtzweck, besuchten Kunden/Geschäftspartner; Privatfahrt nur Datum und Kilometerstände; Umweg mit Route und Grund; Kennzeichen sowie Stand zum 1.1. und 31.12. *Frage:* Fehlt etwas? Genügt Straße plus Ort oder muss immer der Name des Kunden dabei sein? Wie genau muss bei Kunden-Datenschutz (Namen im Buch) vorgegangen werden?
2. **Unveränderbarkeit ohne Server.** Wir speichern jeden Eintrag mit Zeitpunkt und einer Prüfsumme, in die der vorherige Eintrag eingeht (Kette). Nichts wird überschrieben; eine Korrektur ist eine neue, sichtbare Zeile mit Grund. Die Kette wird beim Öffnen und im PDF geprüft und als „gebrochen“ angezeigt, wenn jemand die Datei von Hand ändert. *Fragen:* Reicht das als „technisch ausgeschlossen oder in der Datei selbst sichtbar dokumentiert“? Reicht ein Änderungsprotokoll **im selben PDF** (Anforderung laut Erfassung: nicht nur auf Abfrage eines Administrators und nicht in fremder Datei)? Wird die Gerätezeit, die der Nutzer verstellen kann, als Schwäche gesehen?
3. **Fremder Zeitstempel.** Idee: Monatsabschluss als PDF an die eigene E-Mail-Adresse des Nutzers; das Zustelldatum des Mailservers dient als unabhängiger Zeitnachweis. *Fragen:* Hilft das? Genügt jährlich? Gäbe es eine einfachere Lösung ohne unsere Server (Datenregel: nichts auf Servern)? Falls nur ein unabhängiger Zeitstempeldienst genügt: wie viel Aufwand und welche Datenschutzfolgen (nur Prüfsumme senden, nie Inhalte)?
4. **Zeitnähe.** Wir erinnern und sperren stille Änderungen nach 7 Tagen (nach dem Vorbild der Konkurrenz). *Fragen:* Ist „7 Tage“ als Faustregel tragfähig oder gibt es eine feste Frist? Was gilt bei Urlaub/Krankheit? Wie sollen nachträgliche Einträge gekennzeichnet werden („nachgetragen am …“)?
5. **Zusammenfassen und Auto-Erkennung.** Die App erkennt Fahrten über GPS und schlägt Start/Ziel vor, der Nutzer bestätigt. *Fragen:* Dürfen automatisch erkannte Anfangs- und Zieladressen übernommen werden, wenn der Nutzer sie bestätigt? Dürfen Fahrten zusammengeführt werden (mit Protokoll)? Reicht „Ort + Zweck“ oder verlangt das Amt Zwischenstopps?
6. **Kilometerstand per Foto.** Der Nutzer fotografiert den Tacho, die App schlägt die Zahl vor, der Nutzer bestätigt. Das Foto selbst wird nicht im Buch gespeichert (Datenschutz) oder doch als Beleg (Frage). *Frage:* Ist das Foto ein sinnvoller Beleg, den man mit ins Buch nehmen sollte?
7. **Aufbewahrung.** 10 Jahre; wir bieten Sicherung als verschlüsselte Datei. *Fragen:* Wer trägt die Verantwortung bei Geräteverlust? Welcher Hinweis ist Pflicht?
8. **Österreich.** Kilometergeld 0,50 €/km, höchstens 30.000 km/Jahr steuerfrei (Quelle der Erfassung, nicht über das BMF selbst geprüft). *Frage:* Anforderungen AT getrennt prüfen oder zuerst nur Deutschland?
9. **Haftung und Beratung.** *Fragen:* Wann wird aus einer App „Steuerberatung“ (Vorbehaltsaufgabe)? Reicht der Satz „keine Steuerberatung, Hilfsmittel“? Haftungsausschluss in den Nutzungsbedingungen?
10. **Vergleichsrechner (V2).** Die App rechnet 1-%-Regel gegen Fahrtenbuch aus Listenpreis, Kilometern und Privatanteil. *Fragen:* Darf sie das als Orientierung zeigen? Welcher Hinweis ist nötig? Welche Sätze (Quelle) sind aktuell?

## Teil C: Was man ohne Prüfung ehrlich versprechen darf (Entwurf, vor Gebrauch von der Fachperson gegenlesen lassen)

**Erlaubt (aus dem, was die App tatsächlich tut):**
- „Hält alle Pflichtangaben der Finanzverwaltung für ein Fahrtenbuch als Eingabefelder bereit.“ (nur wenn Frage 1 ohne Lücke bleibt; bis dahin: „enthält die üblichen Angaben“.)
- „Keine Einträge werden still überschrieben. Änderungen stehen als neue, sichtbare Zeilen im Buch und im PDF.“
- „Alles bleibt auf deinem iPhone. Es gibt kein Konto, keinen Stecker und keinen Server von uns.“ Zusatz ehrlich: „Nur das optionale Tacho-Foto wird zur Auswertung übertragen und von uns nicht gespeichert; Adressen schlägt Apples Kartendienst nach.“
- „Erinnert dich rechtzeitig vor Ablauf der üblichen 7 Tage.“
- „Das Finanzamt prüft dein Fahrtenbuch im Einzelfall. Kein Programm kann eine Anerkennung garantieren.“

**Nicht erlaubt (bis eine Fachperson es schriftlich bestätigt hat):** „vom Finanzamt anerkannt“, „GoBD-konform“, „Finanzamt-sicher“, „zertifiziert“, „rechtssicher“, „Steuerberater-geprüft“ (solange es nicht stimmt), Hinweise wie „spart dir X € Steuern“. Das gilt für Store-Text, Bezahlseite, App, PDF und Werbung. Konkurrenz-Texte (Vimcar, Driversnote) sind kein Maßstab, weil sie ihre eigene Prüfung haben.

**Wenn die Prüfung negativ ausfällt:** Die App heißt dann Fahrten-Tagebuch (Kilometer, Orte, Auswertung, Vergleichsrechner), ohne Steuerversprechen. Das Soll wird auf Pflicht P1 bis P3 als „unterstützt“ statt „zugesagt“ gekürzt. Dies steht schon im Bedarfsblatt als Rückstellgrund.

## Teil D: Vorschlag für die Karte im Fragebogen (an den Strang „Apps zum Branchenführer optimieren“)

**Frage:** Soll eine Steuerberatung unsere Fahrtenbuch-Lösung prüfen, bevor wir sie als „Finanzamt-tauglich“ bewerben?
- **Vorauswahl (Empfehlung): Ja, aber erst mit Festpreis-Angebot, das ich dir zeige.** Folge: Bau der Teile ohne Steuerzusage startet trotzdem; die Worte im Store warten auf die Antwort. Du entscheidest über das Geld, wenn das Angebot da ist.
- Nein, wir sagen nie „anerkannt“ und bauen ein Fahrten-Tagebuch mit Hinweis. Folge: weniger Kosten, aber schwächeres Verkaufsargument gegen Driversnote/Vimcar.
- Später, nach den ersten echten Nutzern. Folge: App bleibt ohne Steuerversprechen im Store, Aufnahme in die Planung später.

**Kurzbegründung auf der Karte:** Das Finanzamt prüft das Fahrtenbuch, nicht die App. Ohne Fachprüfung dürfen wir nur sagen, was die App tut.
**Frist:** mehrere Tage; nach Fristablauf gilt die Empfehlung (keine Ausgabe ohne Angebot).
**Folgefragen für denselben Durchlauf:** Preis-Modell (Abo wie Driversnote oder zusätzlich Einmalkauf wie Meyer; Vorschlag 44,99 €/Jahr, 5,99 €/Monat), Name (Tachoklar / Wegbuch / Kilometerklar), Gratis-Grenze (Vorschlag: Buch von Hand bis 15 Fahrten im Monat gratis, wie bei Driversnote; Auto-Erkennung, Tacho-Foto, PDF mit Protokoll im Abo), Start Österreich später.

## Quellen (öffentlich, nur Hinweise, nicht rechtsgültig verwertet)

Siehe Konkurrenz-Erfassung Abschnitt 8: FM (Forvis Mazars, BFH VI B 37/23), VC-RECHT (Vimcar, rechtliche Anforderungen), HC-DN-EL (Driversnote Edit-Log), AT (Kilometergeld), LEX (Lexware). Die Primärquellen (EStG § 6 Abs. 1 Nr. 4, BMF 04.04.2018, BFH) sind der Fachperson zu nennen; ich habe sie nicht selbst am Gesetzestext geprüft.
