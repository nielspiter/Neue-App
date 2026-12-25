# Entdeckerfuchs

**Zweck:** Ein Kind fotografiert zusammen mit einem Elternteil ein Ding, ein Tier oder eine Pflanze. Der Fuchs sagt,
was es ist und wie sicher er sich ist. Dann liest er eine kurze, altersgerechte Erklärung vor, stellt ein Mini-Quiz und
gibt eine kleine Entdecker-Aufgabe. Der Fuchs trägt den ausgeschnittenen Fund in seinen Bau.

**Zielgruppe:** Familien mit Kindern von etwa 3 bis 11 Jahren. **Eingerichtet und freigegeben wird die App von den
Eltern** (Familien-App, nicht Apples Kinder-Kategorie, siehe „Offene Punkte“).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.entdeckerfuchs` |
| Proxy-ID | `kids` (`proxy/src/recipes/kids.ts`) |
| Abos | `entdeckerfuchs.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis), `entdeckerfuchs.premium.monthly` (3,99 €). **Kein Wochenabo.** |
| Gratis | 3 Entdeckungen pro Tag, für immer (die App zählt selbst). Bau, Quiz, Vorlesen, Wochenbericht immer frei. Abgelehnte, unklare und wiederholte Fotos zählen nicht. |
| Aufbau | Leiste mit drei Zielen (Start, Bau, Quiz), „Eltern“ mit Schloss oben rechts, eigene Begrüßung vor dem Fragebogen (`WelcomePage`), eigener Entdecken-Ablauf, eigene Bezahlseite hinter der Elternsperre, Elternbereich mit vier Unterseiten |
| Farben | Eine Aktionsfarbe `#D9480F` (flach). Himmel `#EDF6FF`, Erde `#C9E6FF`, Kammern weiß, Gras nur als Kante; dunkel = Nacht (`Sources/Scenes.swift`). SF Rounded |
| Bildmotiv | Der Fuchsbau im Querschnitt: oben die Wiese, darunter Kammern mit Gängen. Jedes Thema ist eine Kammer, der Fuchs winkt, sitzt, springt, schnüffelt, schaut heraus oder schläft (`Views/FoxView.swift`) |
| Markenzeichen | Das iPhone schneidet den Fund aus (Apple Vision), ohne Rand, mit weichem Schatten, leicht schief. Findet es kein sauberes, ganzes Motiv (`SubjectForm`): das Foto in einer runden Öffnung. Einzelheiten: `LEITBILD.md` |
| Sprachen | Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch; Auswahl im Elternbereich (`entdeckerfuchs.language`), auch für Vorlesen und Antworten |

## Eigener Nutzen
- **Alles erkennen, nicht nur Natur:** Bagger, Schneebesen, Brücke, Wolke, Stein, Tier, Pflanze.
- **Unsicherheit als Spiel:** Sicherheitsstufe in Kindersprache. Rät der Fuchs nur, fragt er erst nach einem Merkmal. Sagt das Kind
  „Nein“, nennt er seine zweite Vermutung und schaut auf Wunsch noch einmal hin.
- **Vorlesen** mit der Stimme des iPhones in der Sprache des Textes (automatisch oder auf Knopfdruck), Satzlänge nach Altersstufe.
- **Feste Schutzsätze**, unabhängig von der KI: Pilze, Pflanzen, Tiere und alles Gewachsene oder Lebendige bekommen immer den Satz
  der App. Die KI kann die Stufe nur verschärfen. Aussagen wie „essbar“ oder „harmlos“ streicht das iPhone in allen acht Sprachen.
- **Der Bau** nach Themen, Verlauf, Abzeichen ohne Zeitdruck. Dasselbe Ding zählt als wiedergefunden, nicht doppelt.
- **Quiz aus dem eigenen Bau** ohne Internet, mit Farbfeldern für Kinder, die noch nicht lesen. Falsche Antworten kommen zuerst aus derselben Kammer.
- **Aufgabe des Tages** und Monats-Aufgabe, die das iPhone anhand der erkannten Merkmale selbst abhakt.
- **Elternbereich hinter der Elternsperre:** Wochenbericht mit Gesprächsideen, Kind, Entdecker-Buch als PDF, Samstags-Erinnerung,
  Bilder im Bau, Erlaubnis geben/zurücknehmen, Abo, Sprache, Daten löschen, Hilfe.

## Datenblatt (was das iPhone verlässt)
Zur Auswertung werden Foto und die hier genannten Angaben übertragen. Bau, Quiz und Einstellungen werden lokal gespeichert.

| Feld | Wann | An wen | Zweck |
|---|---|---|---|
| Foto (verkleinert, als JPEG neu erzeugt, ohne Ort und Kameradaten) | nur nach Foto machen/aussuchen, nur mit Eltern-Erlaubnis, nur wenn das iPhone keinen Menschen erkannt hat | Vermittler (Cloudflare Worker) → OpenAI | Erkennen und Erklären |
| Altersstufe (`3-5`, `6-8`, `9-11`) | mit jedem Foto | dito | Satzlänge |
| Lieblingsthemen (englische Wörter, z. B. „animals“) | mit jedem Foto, falls gewählt | dito | Beispiele |
| Eingetippter Name nach „Das stimmt nicht“ (höchstens 60 Zeichen) | nur beim erneuten Fragen, nur nach der Elternsperre | dito | bessere Erkennung |
| Sprache, Land (z. B. `de`, `DE`) | mit jedem Foto (Kern) | dito | Sprache der Antwort |
| Zufällige Gerätekennung | mit jedem Foto (Kern) | nur Vermittler | Missbrauchsbremse |

Nicht übertragen: Name, genaues Alter, Ort, Funde im Bau, Quizergebnisse, Erlaubnis-Datum.

## Schutz (in der App selbst gelöst)
- **Elternsperre** (Rechenaufgabe mit Zahlwörtern, nach drei falschen Antworten eine Minute zu, im Hintergrund wieder zu, wird vorgelesen) vor: Zustimmung,
  Bezahlseite, Elternbereich, Senden eines selbst getippten Namens, Löschen eines Fundes, iPhone-Einstellungen, allen Links nach außen. Ein Kind sieht nie einen Preis;
  sind die Gratis-Entdeckungen weg, „schläft der Fuchs“ bis morgen.
- **Zustimmung vor dem ersten Foto** (Apple 5.1.2(i)) mit Namen der Dienste, jederzeit zurücknehmbar.
- **Keine Menschen:** Das iPhone sucht vor dem Senden nach Gesichtern und Menschen (Apple Vision, ohne Internet) und hält solche Fotos
  zurück. Das klappt nicht immer; so steht es auch in der Zustimmung. Zusätzlich lehnt die KI Personen ab.
- Im Bau liegt nur der ausgeschnittene Fund, nie das ganze Foto; Eltern können auch das ausschalten.
- Ohne Internet lassen sich höchstens fünf Fotos aufheben; sie werden nach dem Anschauen oder beim Löschen entfernt.
- Keine Werbung, keine Analyse-Werkzeuge, keine Mitteilungen an das Kind, keine Serien, die verfallen.

## Offene Punkte (Niels)
- **Rechtsfrage (vor dem Einreichen):** Familien-App außerhalb der Kinder-Kategorie (Vorschlag) oder Kinder-Kategorie?
  Apple erlaubt in der Kinder-Kategorie kaum Weitergabe an fremde Dienste; außerhalb darf im Store-Text nicht
  „für Kinder“ stehen. Dazu: Reicht die Eltern-Zustimmung für Fotos, die ein Kind macht, nach DSGVO und den
  Nutzungsbedingungen von OpenAI? Vorschlag: vor dem Start kurz von einer Fachperson für Datenschutz prüfen lassen.
- Name „Entdeckerfuchs“ im App Store prüfen. In Name, Untertitel und Beschreibung nie „für Kinder“ (Apple 2.3.8, nur in der Kinder-Kategorie erlaubt).
- Datenschutz-Angaben im App Store: „Fotos“ und „Andere Benutzerinhalte“ (getippter Name, Altersstufe, Themen), nicht mit der Person verknüpft, kein Tracking.
- Name, Anschrift und Support-Adresse in `docs/entdeckerfuchs/privacy.html` und `support.html`.
- App-ID, App in App Store Connect und zwei Abos (ohne Wochenabo) anlegen, wie in `docs/EINRICHTUNG.md`.
- Altersfreigabe im App Store: 4+.
- In App Store Connect bei beiden Abos **Familienfreigabe** einschalten (gilt dann für die ganze Familie).

## Fotos vor dem Store
Alle Beispielfotos sind gemeinfrei (`Resources/DemoPhotos/LIZENZEN.md`). Für die Store-Bilder besser ersetzen:
- **Marienkäfer:** das Tier mindestens 1200 px breit und ganz scharf (jetzt nur rund 180 px, auf Hinschauen und Ergebnis sichtbar weich).
- **Bagger oder Spielzeugauto:** seitlich, freigestellt; zeigt, dass die App nicht nur Natur kann.
- **Pusteblume** mit Stiel und **Katze** als ganzes Tier (jetzt nur Kugel und Porträt in der runden Öffnung).

## Wünsche an den Kern
- `ScanFlowView`: Prüfschritt vor dem Senden (`beforeUpload: (UIImage) async -> Bool`), z. B. Gesichter-Sperre, damit
  Apps wie diese den Kern-Ablauf nutzen können.
- Elternsperre im Kern: Bezahlseite, Zustimmung (A21) und Links im Profil optional hinter eine Sperre legen.
- `AccessGate`: Gratis-Auswertungen **pro Tag** statt insgesamt (Messlatte B6.4); bis dahin zählt die App selbst und
  der Kern-Profilbereich zeigt die Tageszahl als „Gratis übrig“ an.
- `CoreSettingsView`: Bereich „Abo“ ohne Kaufknopf, wenn die App die Bezahlseite selbst öffnet.
- Zufällige Gerätekennung löschbar machen (öffentliche Funktion), damit „Alle Daten löschen“ sie mitnehmen kann.
- `languageName` im Vermittler um Niederländisch und Polnisch ergänzen (kids.ts hat bis dahin eine eigene Liste).
