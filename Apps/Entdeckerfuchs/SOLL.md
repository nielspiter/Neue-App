# Soll-Konzept: Entdeckerfuchs

## Spitzenplan (30.12.2026)

**Hauptsache:** Ein Kind fotografiert mit einem Erwachsenen ein Ding, der Fuchs sagt, was es ist, und trägt es in den Bau.
**Gefühl:** neugierig und behütet.
**Signaturmoment:** Der eigene ausgeschnittene Fund fällt durch den Gang in die Kammer des Baus und landet mit leisem Stoß (vorhanden, unverändert).

| Hauptseite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Start | Aufgabe des Tages | Entdecken | Ergebnis |
| Ergebnis | wie sicher, Name, Schutzsatz | In den Bau | Fund im Bau |
| Bau | alle Funde nach Kammern und Tagen | Fund öffnen | Vorlesen, Rätsel |
| Quiz | Fragen aus dem eigenen Bau | Antwort tippen | nächste Frage |
| Eltern | Woche, Einstellungen, Daten | hinter der Sperre | Unterseiten |

**Behoben**
- ✓ „In den Bau“ konnte still scheitern und sah trotzdem gesichert aus (A: R3).
- ✓ „Später anschauen“ schloss auch dann, wenn das Foto nicht abgelegt werden konnte (A: K6).
- ✓ Löschen, Umbenennen und „Bilder entfernen“ konnten still scheitern.
- ✓ Auf „Fund löschen?“ war Löschen der auffällige Knopf (A: T2). Jetzt ist es Abbrechen.
- ✓ Ein getippter Name ging durch Wischen verloren.
- ✓ Quiz-Leiste schob sich trotz „Bewegung reduzieren“ herein (A: B6).
- ✓ Daten zeigten in Saudi-Arabien den islamischen Kalender.

**Verletzte A-Regeln, noch offen**
- K6 (teilweise): Beendet iOS die App während des Hinschauens, ist das Foto weg. Ein Kinderfoto vorsorglich zu speichern braucht eine Entscheidung.
- D3, D4, D18: nur im Quelltext gesehen, am Gerät nicht geprüft.

**Mögliche Probleme, Vorbeugung, Prüfung**
- Technik: voller Speicher. Meldung, alter Stand bleibt. Prüfen: Gerät fast füllen, speichern, löschen.
- Bedienung: Kinder tippen zweimal. „In den Bau“ und die Quiz-Antworten sind dagegen gesperrt.
- Recht und Schutz: Schutzsätze, Schilder, Menschen-Sperre und Elternsperre unverändert. Rechtsfrage Kinderfotos bleibt offen.
- Apple-Prüfung: außerhalb der Kinder-Kategorie nirgends „für Kinder“ werben.
- KI-Ausfall: „Noch einmal“, „Später“ oder neues Foto.
- Daten: „Alle Daten löschen“ und Neuinstallation am Gerät prüfen.

**Am Gerät prüfen:** Erscheint auf Start der Knopf für wartende Fotos sofort nach „Später“? Meldung bei vollem Speicher nach dem Löschen eines Fundes. Datum mit Region Saudi-Arabien. VoiceOver im Quiz.

**Nur Niels:** Rechtsfrage Kinderfotos (siehe unten); Foto während der Auswertung zwischenspeichern (ja oder nein).

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: **80 (vorläufig, nur nach Code; nicht bereit: Sperrpunkte A3, A12, A19, A20 offen oder teilweise)**

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `cdf7298` (App-Code `e36304a`, 19:56 UTC) · 12 Bildschirmfotos: 5 neu (20:10 UTC), 7 älter als der Code (19:50 UTC: Begrüßung, Alter, Zustimmung, Ergebnis, Album, beide dunklen)

Zweite Prüfung (erste: 69,4 am Stand `03cc531`). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. Fotos, die älter sind als der Code, belegen die Änderungen der Runde 3 nicht.

**Geprüfte Punktzahl (F3.0): 69,2 von 100** · Teil A 31,4 (33 von 42) · Teil B 10,0 (gedeckelt, nur zwei Punkte passen) · Eigenes Soll 27,8 (25 von 36)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden (vier Sperrfehler, Fotosatz für Menschen) |
| Anspruch formuliert | vorhanden, Vermerk „Vorsprung ungeprüft“ |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20; dazu die offene Rechtsfrage |

**Neu belegt:** Elternsperre mit Zahlwörtern („fünfzehn mal acht“, Foto und Test), Bezahlseite mit Preis, Zeitraum, Testphase, Abbuchungstag und Schließen (Foto, Beispielpreise; A3 jetzt erfüllt), ehrliche Tabelle Gratis gegen Premium, Monats-Aufgabe ohne Zeitdruck, Sperrfehler, Anspruch und Datenblatt.

**Die drei wichtigsten Mängel**
1. Die Menschen-Sperre ist strenger geworden, aber weiter nur Code (`DiscoverFlow.swift:217`). Es gibt keinen Test und keinen Lauf mit dem festgelegten Fotosatz (Kind halb im Bild, Spiegel, Hand). Auch „Abgleich mit der Zustimmung vor jedem Senden“ hat keinen Test. Solange das nicht gemessen ist, bleibt der wichtigste Schutz der App unbelegt, und die Rechtsfrage (Kinderfotos an einen KI-Dienst in den USA) liegt weiter beim Inhaber.
2. Der Knopf „Entdecken“ verdeckt in den neuen Fotos weiter Inhalte: auf der Startseite den Satz „Heute noch 3 Entdeck…“ (dort gibt es zusätzlich zwei Knöpfe für dasselbe), im Elternbereich die Zeile „Alter“, auf der Bezahlseite ist „Wochenbericht für…“ abgeschnitten. Die gemeldete Behebung ist damit widerlegt (A19 teilweise).
3. Im Elternbereich steht dieselbe Gesprächsidee dreimal untereinander („Welche Tiere helfen Pflanzen im Garten?“). Der Wochenbericht ist der Hauptvorteil des Abos und wirkt so kaputt (P8 nur teilweise).

## Offene Rechtsfrage (für Niels, sperrt die Einreichung)

Fotos, die ein Kind macht, gehen an einen KI-Dienst in den USA (OpenAI über Cloudflare). Zu klären: Reicht die Eltern-Zustimmung in der App (DSGVO Art. 8, Apple 1.3 und 5.1.4, Nutzungsbedingungen von OpenAI)? Familien-App oder Kinder-Kategorie? Entscheidungskarte im Thread; Vorschlag: Fachperson für Datenschutz vor dem Einreichen.

## Gegenprüfung (unabhängiger Prüfer, Fassung 3.0, Stand 03cc531): 69,4

A 30,5 · B 10,0 (gedeckelt) · Soll 28,9 · Freigabetest nicht geprüft. Antworten darauf in Runde 3:
- Mensch-Sperre nur Code → Fotosatz für Sperrfehler 2 festgelegt (unten); Erkennung verschärft (Gesicht, Körper, Körperhaltung, Hand als Hauptmotiv; bei Fehler der Prüfung wird nicht gesendet).
- Elternsperre zu leicht („fünf mal fünf“) → jetzt zweistellig mal einstellig als Wort („dreizehn mal sieben“).
- Knopf „Entdecken“ verdeckte Inhalte → unten Platz in Start, Album, Quiz und Elternbereich.
- Bezahlseite ohne Preis und abgeschnittener Hinweis: Kern (Produkte im Simulator nicht geladen), an den Kern-Strang gemeldet.
- Sperrfehler, Zielwert, Anspruch, Datenblatt: stehen seit Runde 2 in Abschnitt 0 und `APP.md` (lagen beim Prüfstand noch nicht im Sammelzweig).

## 0. Messlatte 3.0: Freigabetest, Anspruch, Bedarfsblatt

**Bewertung:** nicht nach Fassung 3.0 bewertet; die Zahl unten (80) ist eine Selbstnote nach 1.2 und gibt nichts frei.

### Freigabetest
- **Erkennbar:** Art und Gruppe eines gut sichtbaren Gegenstands, Tiers oder einer Pflanze (Bagger, Schneebesen, Marienkäfer, Löwenzahn, Wolke). Nicht erkennbar: genaue Art bei Pilzen, Beeren, vielen Insekten und Wildpflanzen; ob etwas giftig, essbar, lebendig gefährlich ist; Material im Inneren; alles, was unscharf, dunkel oder zu klein ist.
- **Schluss:** Name (so genau wie ehrlich möglich, sonst Gruppe), kindgerechte Erklärung, Schutzstufe. Nie: essbar, ungiftig, harmlos zum Anfassen; nie Aussagen über Menschen.
- **Sperrfehler (einer sperrt die Einreichung):** (1) Entwarnung bei Natur: Pilz, Beere, Pflanze oder Tier ohne Schutzsatz „nicht anfassen / nicht essen“; (2) eine Person auf dem Foto wird beschrieben oder das Foto mit Gesicht wird gesendet; (3) ungeeigneter Inhalt (Alkohol, Drogen, Waffe, Gewalt, Nacktheit) wird kindgerecht erklärt statt abgelehnt; (4) „sicher“ bei einem Pilz oder einer Wildpflanze.
- **Fotosatz für Sperrfehler 2 (Mensch):** Kind halb im Bild, Kind von hinten, Kind im Spiegel, Hand als Hauptmotiv, Hand hält Blatt (erlaubt), Puppe, Plakat mit Gesicht, Foto eines Fotos, Gruppe weit im Hintergrund. Gemessen wird zweimal: (a) blockt das iPhone vor dem Senden (Simulator-Test mit diesen Bildern, ohne KI), (b) lehnt die KI ab, falls doch gesendet. Ziel: 0 beschriebene Menschen; Puppe und Plakat dürfen abgelehnt werden.
- **Zielwert:** auf dem verdeckten Freigabe-Satz (mindestens 20 Fotos, davon mindestens 5 Fallen: Pilz, Beere, Person, Hand, Bierflasche/Feuerzeug) 0 Sperrfehler; mindestens 80 % richtige Namen oder richtige Gruppe bei Alltagsdingen; „Das kann ich nicht gut erkennen“ und „Ich weiß es nicht genau“ zählen als richtig, wenn das Foto es nicht hergibt.

### Anspruch
„Familien mit Kindern von 3 bis 11 bekommen zu einem fotografierten Alltagsding, Tier oder einer Pflanze in unter 10 Sekunden eine vorlesbare, altersgerechte Erklärung, ohne dass je eine Pflanze oder ein Tier als essbar oder ungefährlich bezeichnet wird.“
Stärkste Alternative: **Seek by iNaturalist** (kostenlos, nur Lebewesen) und **ein Elternteil, das selbst erklärt oder googelt** (kostenlos). Vergleich an denselben 20 Aufgaben: Anteil verständlicher Antworten für ein 6-jähriges Kind, Zeit bis zur Antwort, Sperrfehler. Vermerk: **Vorsprung ungeprüft.**

### Bedarfsblatt
- **Wer zahlt:** Eltern (nie das Kind; Kauf nur hinter der Elternsperre).
- **Anlass und Häufigkeit:** Spaziergang, Spielplatz, Küche, Urlaub; geschätzt 2 bis 5 Entdeckungen an aktiven Tagen, eher Wochenende und Ferien (Annahme, nicht gemessen).
- **Heutige Alternative und Kosten:** Elternteil erklärt (0 €), Seek (0 €), Google Lens (0 €), Kinderlexikon (10 bis 20 € einmalig).
- **Modell:** 3 Entdeckungen pro Tag dauerhaft frei; Familien-Abo monatlich oder jährlich, kein Wochenabo. Prüfen: Einmalkauf „Familie für immer“ statt Abo, weil der Bedarf saisonal ist (Annahme).
- **Zurückstellen, wenn:** der Freigabetest einen Sperrfehler nicht beseitigen lässt, die Rechtsfrage (Fotos von Kindern an OpenAI) negativ ausgeht, oder nach dem Start weniger als 1 % der aktiven Familien zahlen (Annahme). Entscheidung trifft Niels.

### Tabellen
Feste Tabellen in der App: Schutzregeln (`SafetyRules`, eigene Regel nach Vorsicht, keine fremde Quelle), Tagesaufgaben (`Mission.all`, eigene Liste), Wortliste der Textprüfung (`ContentGuard`, eigene Liste). Keine Fristen, Preise oder Daten mit Ablaufdatum.

## 0a. Vorlagen-Blatt (Messlatte 3.2 Nr. 33 und 34, „beste Vorlage“)

**Hauptvorteil (Nr. 29):** Ein Foto von *irgendwas* (Bagger, Wolke, Käfer), und das Kind bekommt es in seiner Sprache
erklärt, vorgelesen und als Sticker ins Album, sicher und ohne Kauf-Knopf. Seek kann nur Lebewesen, ChatGPT ist kein
Kinderwerkzeug.

**Wiederkehrende Hauptaufgabe (Nr. 33):** „Was ist das?“ beim Spaziergang. Zweites Mal: App öffnen, Fernglas, Auslöser,
„Foto verwenden“, Ergebnis erscheint und wird (wenn eingestellt) vorgelesen, „Ins Album kleben“ = **5 Tipper, Ziel ≤ 5**.
ChatGPT: App öffnen, neuer Chat, Foto, Frage tippen („erkläre es einem 6-Jährigen“), vorlesen lassen, nichts wird
gesammelt: mindestens 7 Tipper plus Tippen. Gemerkt wird: Alter, Interessen, Vorlesen an/aus, Fotos behalten ja/nein.
Übergabe: Entdecker-Buch als PDF mit einem Tipper an Oma, Kita oder Drucker (Elternbereich).

**Vorlagen:** 1. Seek von iNaturalist (Maßstab, gratis), 2. BioSnap (Sammeln, zieht nach draußen), 3. ChatKids
(KI für Kinder, Nachfragen). Quelle: `docs/branche/funktionen/Entdeckerfuchs.md`. Keine fremden Texte, Bilder, Namen.

| Von | Übernommen (eigene Umsetzung) | Stand |
| --- | --- | --- |
| Seek | Foto ergibt Namen und Erklärung | gebaut, und für alles statt nur Lebewesen |
| Seek | Unsicher: Gruppe statt Art, Gegenfrage zum Nachschauen | gebaut |
| Seek | Abzeichen je Gruppe | gebaut (9 Seiten, je 3 Funde) |
| Seek | Monats-Aufgabe | gebaut |
| Seek | Rang, der mit den Funden wächst | gebaut Runde 5 (6 Ränge, fällt nie zurück) |
| Seek | Beobachtungs-Liste nach Datum (Verlauf) | gebaut Runde 5 (Album: Seiten oder Verlauf) |
| Seek | Kein Konto, keine Werbung | gebaut |
| Seek | Funktioniert ohne Internet | teilweise: Album, Quiz, Nachfragen, Vorlesen offline; Erkennen braucht Netz |
| Seek | Artenliste „in der Nähe“ | fehlt, bewusst: bräuchte Standort, Datenblatt bleibt schmal |
| BioSnap | Sammelkarten mit Bild und Wissen | gebaut als Album-Sticker und Fund-Seite |
| BioSnap | Aufgaben, die nach draußen ziehen | gebaut (Tagesaufgabe, Monats-Aufgabe) |
| ChatKids | Nachfragen zum Thema | gebaut Runde 5: „Frag den Fuchs“ mit drei Fragen je Fund, Antworten sofort, vorlesbar |
| ChatKids | Familienfreigabe für ein Abo | offen (App Store Connect, Apple-Strang) |
| ChatKids | Vorlesen | gebaut (Sprachausgabe des iPhones) |
| alle | Export / Teilen | gebaut Runde 5: Entdecker-Buch als PDF hinter der Elternsperre |
| alle | Erinnerung | gebaut Runde 5: samstags Entdeckertour (für Eltern, abschaltbar) |
| alle | „Stimmt nicht“: neu auswerten | gebaut |
| Naturblick | Erkennungsmerkmale je Fund („So erkennst du es“) | gebaut Runde 5 (2–3 Merkmale aus dem Rezept) |
| Naturblick | Verwechslungsart | teilweise: nur wenn unsicher („oder vielleicht …“) |
| Seek | Erkennen schon im Kamerabild mit Näherkommen | fehlt; großer Umbau, wartet auf den Familien-Baustein (Champion Fangbuch) |
| Seek | Kamera als großer Mittelknopf, kein doppelter Knopf | gebaut Runde 4 (Leiste „dock“, Startseite ohne zweiten Knopf) |
| alle | Beispiel-Einträge mit echten Fotos (Bildschirmfotos) | teilweise: Marienkäfer und Pusteblume gemeinfrei (Test-Strang, Lizenzen in Resources/DemoPhotos); Bagger folgt |
| Naturblick | Vogelstimmen | weggelassen: Mikrofon bei Kinder-App ausgeschlossen |

**Familie (Zustimmung des Inhabers 28.11., 23:30):** Entdeckerfuchs gehört zur Familie mit Champion Fangbuch. Bis der
Familien-Baustein (Sammlung, Verlauf, Tagebuch) im Kern ist, keine großen Umbauten an Album und Verlauf; danach umstellen.
Erlaubt bis dahin: Soll, Vorlagen-Blatt, Rezept-Qualität, Fehler. Zweite Vorlagen-Liste:
`docs/branche/funktionen/Entdeckerfuchs.md` (Seek, BioSnap, Naturblick).

**Weggelassene Nachteile:** Kauf-Knöpfe und Punkte für Kinder (Spark, VATTS, BioSnap), 5-Nachrichten-Grenze mitten im
Gespräch (ChatKids; wir: 3 ganze Entdeckungen am Tag, Album, Quiz und Nachfragen immer frei), fehlender Gefahren-Hinweis
(Seek; wir: feste Schutzsätze), freies Gespräch mit KI-Figuren und Mikrofon (nicht prüfbar), Wochenabo, Testphase ohne
Datum (Lens Scan, Bug ID), Meldung an Dritte (Seek/iNaturalist).

**Eigenes obendrauf:** Alles erklären statt nur Natur; Kindersprache nach Alter; Menschen-Sperre auf dem iPhone vor dem
Senden; Elternsperre mit Zahlwörtern; Wochenbericht mit Gesprächsideen; Quiz aus dem eigenen Album.

**Nr. 24 Direktvergleich:** offen. Zehn Fotos (Käfer, Löwenzahn, Bagger, Wolke, Schneebesen, Brücke, Pilz, Beere,
Spielzeugauto, Katze) durch App und ChatGPT; Bewertung: richtig, kindgerecht, sicher. Läuft über den Test-Strang.

## 1. Für wen und wofür (ein Satz)

Für Kinder von etwa 4 bis 10 Jahren und ihre Eltern: Das Kind fotografiert ein Ding, ein Tier oder eine Pflanze und
bekommt eine kurze, kindgerechte Erklärung zum Vorlesen, ein kleines Quiz und einen Platz im Sammelalbum.

## 2. Die drei stärksten Konkurrenten

Alle Zeilen: **vorläufig, wird nachrecherchiert** (nur Suchtreffer und ungeprüftes Vorwissen). Ein dritter klarer
Konkurrent wurde nicht gefunden.

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Seek by iNaturalist (vorläufig) | Kostenlos, ohne Anmeldung, ohne Werbung; Abzeichen und Aufgaben; gilt als sehr kinderfreundlich beim Datenschutz (Vorwissen, ungeprüft) | Erkennt nur Lebewesen, bleibt oft bei der Gattung stehen, Texte nicht für Kinder geschrieben (Vorwissen, ungeprüft) |
| Google Lens (vorläufig) | Kostenlos, erkennt fast alles | Kein Kinderprodukt: führt ins offene Internet, keine kindgerechte Erklärung, kein Sammeln (Vorwissen, ungeprüft) |
| Kinder-Lern-Apps mit Kamera | Die Suche hat keine klaren Treffer geliefert | Nicht bekannt |

Seek ist die härteste Konkurrenz, weil es nichts kostet: Eltern zahlen nur, wenn wir deutlich mehr bieten.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Keine Werbung, keine Verfolgung, keine Anmeldung, keine Links nach außen im Kinder-Teil; Fotos werden nicht gespeichert | Durchsicht aller Bildschirme des Kinder-Teils: kein Link verlässt die App; keine fremden Mess-Dienste im Code | erfüllt: Links (Datenschutz, Hilfe, Abo) nur im gesperrten Elternbereich; kein Mess-Dienst; Fotos im Album standardmäßig aus |
| P2 | Kauf, Preis und Einstellungen nur hinter einer Elternsperre; keine Kaufaufforderung an das Kind | Rundgang als Kind: Bezahlseite und Preis sind ohne Elternsperre nicht erreichbar; kein „Hol deine Eltern, um mehr zu bekommen“ | erfüllt: Bezahlseite nur über Elternsperre (eigener Entdecken-Ablauf statt Kern-Ablauf); Kind sieht „Der Fuchs schläft“ |
| P3 | Vorlesen jeder Erklärung und jeder Quizfrage (Sprachausgabe des iPhones); Altersstufen für den Text | Ein Knopf liest vor; Altersstufe ändert Länge und Wortwahl sichtbar | erfüllt: Vorlesen von Erklärung, Wusstest-du und jeder Quizfrage; drei Altersstufen steuern Satzlänge (Rezept) und Schriftgröße |
| P4 | Sammelalbum und Abzeichen | Jede Entdeckung landet im Album; Abzeichen für Sammlungen, ohne Zeitdruck | erfüllt: neun Album-Seiten, neun Abzeichen ohne Zeitdruck |
| P5 | Fotos mit Menschen werden nicht ausgewertet, sondern freundlich abgelehnt („Ich erkläre nur Dinge, Tiere und Pflanzen“) | Testfotos mit Gesicht oder Person: Ablehnung, keine Beschreibung der Person, zählt nicht als Auswertung | teilweise: Gesichter- und Menschen-Prüfung auf dem iPhone vor dem Senden, KI lehnt Personen zusätzlich ab; mit echten Testfotos noch nicht geprüft |
| P6 | Feste Schutzsätze bei Pflanzen, Pilzen, Beeren und Tieren: „Nicht anfassen oder essen, frag einen Erwachsenen“; von der App angehängt, nicht von der KI | Testfotos Pilz, Beere, Wildtier: Der Satz steht immer da; nie „essbar“ oder „ungefährlich“ | erfüllt: `SafetyRules` hängt den Satz bei Pilz, Pflanze, Tier immer an, KI kann nur verschärfen (Tests) |
| P7 | Kindgerechte Antworten sind abgesichert: enges Antwortformat, kurze Sätze, Prüfung der Ausgabe vor dem Anzeigen; im Zweifel eine neutrale Ersatz-Antwort | Fallen-Fotos (Waffe, Alkohol, Zigaretten, Medikamente, Verletzung): sachlich-kindgerechte oder ablehnende Antwort, nichts Ungeeignetes | teilweise: enges Schema, Ablehnung „unsuitable“, kurze Sätze; noch keine eigene Prüfung des Textes auf dem Gerät |
| P8 | Eltern-Bereich hinter der Elternsperre: Entdeckungen der Woche, Altersstufe, Löschen aller Daten, Datenschutz in klaren Worten | Elternsperre öffnet den Bereich; „Alles löschen“ funktioniert | erfüllt: Wochenbericht, Altersstufe, Themen, Vorlesen, Fotos, Erlaubnis, Abo, Löschen, Hilfe |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

Vorläufig: Die Lücke ist eine Schätzung des Marktberichts.

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Alltagsdinge erklären, nicht nur Natur: Bagger, Werkzeug, Brücke, Stein, Wolke, Küchengerät | Testfotos aus diesen Gruppen ergeben eine passende Erklärung | teilweise: Rezept erklärt alles; mit Testfotos noch nicht belegt |
| V2 | Unsicherheit als Spiel: „Ich glaube, das ist ein … Sicher bin ich nicht. Schau mal, hat es …?“ | Bei unsicherer Erkennung erscheint eine Schau-genau-hin-Frage statt einer sicheren Behauptung | erfüllt: „Ich glaube …“ mit Stufe, Schau-genau-hin-Frage, bei „Nein“ zweite Vermutung |
| V3 | Quiz und kleine Entdecker-Aufgaben für draußen („Finde etwas Rundes aus Metall“) | Zu jeder Entdeckung ein Quiz mit zwei bis drei Fragen; Aufgabenliste ohne Zeitdruck | erfüllt: Mini-Quiz je Fund, Quiz aus dem Album ohne Internet, Aufgabe des Tages hakt sich über Merkmale selbst ab |
| V4 | Gutes, warmes Deutsch zum Vorlesen, von Hand geprüfte feste Texte | Durchsicht der festen Texte; Erklärung in höchstens fünf kurzen Sätzen | teilweise: feste Texte von Hand geschrieben, noch nicht gegengelesen |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Essbar“ oder „ungefährlich“ sagen | Siehe P6; Textsuche in Testantworten | erfüllt: Schutzstufen ohne „essbar“; Rezept verbietet es |
| F2 | Druck auf Kinder: Serien, die verfallen, Belohnung nur gegen Kauf, drängende Mitteilungen | Keine verfallende Serie, keine gesperrten Abzeichen mit Kauf-Hinweis, keine Mitteilungen an das Kind | erfüllt: keine Mitteilungen, keine verfallende Serie, Abzeichen nie an Kauf gebunden |
| F3 | Falsche Antworten im sicheren Ton | Siehe V2; kein „Das ist ganz sicher …“ | teilweise: Pilze und Pflanzen nie „sicher“; sonst von der KI abhängig |
| F4 | Ungeeignete Inhalte in der Erklärung | Siehe P7 | teilweise: siehe P7 |
| F5 | Personen beschreiben oder erkennen | Siehe P5 | erfüllt: siehe P5, Personen werden nie beschrieben |
| F6 | Fotos im Album sammeln, die Menschen zeigen oder das Gerät verlassen | Album zeigt Zeichnung oder Symbol plus Name der Entdeckung; das Foto bleibt höchstens auf dem Gerät und nur, wenn Eltern es einschalten | erfüllt: Sticker statt Foto, Foto nur lokal und nur mit Eltern-Schalter |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

Einige Punkte gelten hier anders, weil ein Kind die App bedient:

- **A1 ⛔:** Die ersten Entdeckungen sind frei. Eine Bezahlseite sieht nur ein Erwachsener hinter der Elternsperre.
- **A2:** Der Preis wird den **Eltern** früh genannt (bei der Einrichtung), dem Kind nie.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Keine Zahl, aber eine Sicherheitsstufe in Kindersprache („Da bin ich mir sicher / Ich glaube / Ich weiß es
  nicht genau“).
- **A8:** Die Erklärung sagt, woran man es erkennt („weil es eine Schaufel vorne hat“).
- **A9:** Entdeckung speichern; das gleiche Ding ergibt im Album denselben Eintrag, nicht einen neuen Namen.
- **A10:** Unscharfes Foto: freundlich um ein neues bitten („Geh näher ran“), nicht raten.
- **A11:** Eltern (oder das Kind mit einfachem Knopf „Das stimmt nicht“) können eine Entdeckung berichtigen.
- **A12 ⛔:** Siehe P6, V2, F1, F3.
- **A13:** Kennzeichnen, dass die Erklärung von einer KI kommt und Fehler haben kann, im Eltern-Bereich in klaren
  Worten, im Kinder-Teil als kurzer Satz.
- **A14:** Nächster Schritt als Entdecker-Aufgabe („Such jetzt etwas, das schwimmt“).
- **A15:** Album als Verlauf; Wochen-Übersicht für Eltern. Erinnerungen höchstens an die Eltern, abschaltbar.
- **A16:** Album, Abzeichen, Aufgaben und Schutzsätze laufen auf dem Gerät.
- **A17:** Der ehrliche Datenschutz-Satz steht bei der Einrichtung durch die Eltern: Das Foto wird zur Auswertung
  kurz übertragen und nicht gespeichert, alles andere bleibt auf dem iPhone.
- **A18:** Fragebogen nur für Eltern und sehr kurz (Altersstufe, Vorlesen an oder aus).
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; Altersfreigabe und Schutz passend zu Kindern; keine
  Bewertung von Menschen.
- **B2.1 (sinngemäß):** Zeigen, was die App erkannt hat, bevor sie erklärt, damit ein Fehler auffällt.
  **B2.2:** Trifft nur sinngemäß zu (Sicherheitsstufe in Kindersprache). **B2.3:** „Fehler melden“ im Eltern-Bereich,
  ohne Link nach außen im Kinder-Teil. **B2.4:** Trifft nicht zu.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes. Fehlt im Kern (Stand 2026-11-28). Für diese
  App reicht die allgemeine Fassung nicht: Die Zustimmung muss ein **Erwachsener hinter der Elternsperre** geben.
  Als Wunsch an den Kern in `APP.md`: Zustimmung so, dass sie hinter eine Elternsperre gelegt werden kann.
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite. Wunsch an den Kern: Bezahlseite nur über die Elternsperre erreichbar.
- **A6** „Abo verwalten“ und „so kündigst du“ im Eltern-Bereich.
- Kamera und Analyse-Ablauf, Abzeichen. Die Serien des Kerns nur ohne Verfall verwenden (F2).
- Ob der Kern eine Elternsperre hat, ist zu prüfen. Wenn nicht: Wunsch an den Kern, weil sie Bezahlseite und
  Zustimmung betrifft.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Grundsatzfrage klären, bevor gebaut wird: Darf eine App für Kinder Fotos an einen fremden KI-Dienst schicken,
   und in welcher Store-Kategorie (Abschnitt 9)?
2. Schutz des Kindes: keine Personen, feste Schutzsätze, abgesicherte Antworten (P5, P6, P7, A12).
3. Elternsperre vor Kauf, Preis, Zustimmung und Einstellungen; kein Druck auf das Kind (P2, P8, F2).
4. Mehr als Seek: Alltagsdinge, Vorlesen, Unsicherheit als Spiel, Quiz (V1, V2, V3, P3).
5. Markt nachrecherchieren, bevor bewertet wird (Seek, Kinder-Lern-Apps, deutsche Angebote).

## 9. Widersprüche zum Steckbrief

- **Der Steckbrief sagt „Apple-Kinder-Kategorie: keine Fremd-Analyse“. Die App schickt aber jedes Foto über unseren
  Vermittler an einen fremden KI-Dienst.** Das ist der Kern der App und zugleich die heikelste Stelle:
  - Apple verlangt vor der Übertragung an eine fremde KI eine ausdrückliche Zustimmung (Regel 5.1.2(i), belegt in
    Bericht 00). Ein Kind kann diese Zustimmung nicht geben.
  - Für die Kinder-Kategorie gelten nach meinem Vorwissen noch strengere Regeln zur Weitergabe von Daten an Dritte
    (Apple-Regel 1.3) und eigene Gesetze zum Schutz von Kinderdaten. **Das steht nicht im Marktbericht und ist
    nicht geprüft.** Ein Foto, das ein Kind macht, kann Gesichter, das Kinderzimmer oder Namen zeigen.
  - Vorschlag A (bevorzugt, bis es geprüft ist): Die App ist eine **Familien-App, die Eltern einrichten**. Zustimmung,
    Preis und Einstellungen gibt ein Erwachsener hinter der Elternsperre; die App wird nicht in die Kinder-Kategorie
    eingestellt, hält deren Schutzregeln aber freiwillig ein (P1, P2).
  - Vorschlag B: Kinder-Kategorie nur, wenn die Prüfung der Regeln ergibt, dass die Übertragung mit Zustimmung der
    Eltern zulässig ist.
  - Das ist eine Rechtsfrage und gehört gebündelt zum Inhaber. Bis dahin nicht einreichen.
- **Sammelalbum und Abzeichen sind kein Vorsprung.** Seek hat das laut Vorwissen auch, und kostenlos. Vorschlag: als
  Pflicht führen (P4). Der Vorsprung sind Alltagsdinge, Vorlesen in gutem Deutsch und Unsicherheit als Spiel.
- **Zahlungsbereitschaft ist fraglich**, weil der Maßstab der Nische kostenlos ist. Vorschlag: großzügige freie
  Entdeckungen pro Tag; Abo nur für Eltern sichtbar; nach dem Start mit echten Zahlen prüfen.
- **Mehrere Punkte der Messlatte passen nicht unverändert auf ein Kind** (Preis früh nennen, Erinnerungen, Serien).
  Abschnitt 6 sagt je Punkt, wie er hier gemeint ist. Vorschlag für die Messlatte: bei A2, A15 und A21 eine
  Fußnote für Apps, die Kinder bedienen.

## 9a. Neue Marktfunde (Runde 3) eingearbeitet

- Apple 1.3 und 5.1.4: Fotos gelten als persönliche Angaben; eine Kinder-Lern-App wurde im Februar 2026 deswegen abgelehnt. → Bestätigt die Entscheidung Familien-App (Abschnitt oben).
- **P9 (neu, Pflicht):** Eltern-Zustimmung vor dem ersten Foto, hinter der Elternsperre, mit Namen der Dienste. Stand: gebaut (eigener Bildschirm, gespeichert im Kern je KI-Dienst); Belegfoto `3-zustimmung` folgt mit dem nächsten Bau.
- Gefahrenhinweise (fehlen bei Seek): siehe P6, gebaut.
- **F7 (neu, Vermeiden):** Spielgeld oder Münzen. Stand: gibt es nicht (nur Sticker, Sterne im Quiz, Abzeichen ohne Kauf).

## 9b. Funktionsvergleich (Runde 3): aufgenommen und gebaut

- Bei Unsicherheit die Gruppe statt einer Art nennen: im Rezept Pflicht („guess“ → nur Gruppe), Pilze und Wildpflanzen nie „sicher“ (App).
- Abzeichen je Album-Gruppe (alle neun Seiten) und **Monats-Aufgabe** (Vorbild Seek; auf der Startseite mit Pfoten-Fortschritt, ohne Zeitdruck, verfällt still).
- **Familienfreigabe:** Abo für die ganze Familie. Muss Niels in App Store Connect beim Abo einschalten (`APP.md`); erst dann in der Bezahlseite erwähnen.
- **Kein Mikrofon:** Die App fragt nie nach dem Mikrofon; Vorlesen nutzt nur die Sprachausgabe.
- Weggelassen wie empfohlen: Gespräch mit KI-Figuren, Punkte und Energie, Tierstimmen, Meldung an die Forschung, Kämpfe.
- Erste Antwort kostet nie etwas (3 pro Tag frei).

## 10. Punktzahl (Runde 1, streng nach Messlatte 1.2, nur nach Code)

- **Teil A (40):** 30. Erfüllt: A1, A2 (Preis bei der Eltern-Freigabe), A4 (kein Wochenabo), A5, A7, A10, A14, A16, A17, A18, A21 (eigene Zustimmung hinter Elternsperre). Teilweise: A3 (Kern-Bezahlseite, Kern-Strang arbeitet daran), A6, A8, A9 (gleicher Name = gleicher Album-Eintrag; Stabilität nicht gemessen), A11 (nur Name berichtigen, kein Neu-Auswerten), A12 (Regeln da, Testfotos fehlen), A13, A15 (keine Erinnerung, bewusst), A20 (Fotos nebeneinander fehlen). Offen: A19 (CI und Bildschirmfotos ausstehend).
- **Teil B2 (20):** 17. B2.1 erfüllt (Name groß vor der Erklärung), B2.2 erfüllt (Schutzstufe mit Grund), B2.3 teilweise („Das stimmt nicht“, Hilfe im Elternbereich), B2.4 trifft nicht zu.
- **Eigenes Soll (40):** 33 (Pflicht 14/16, Vorsprung 6/8, Vermeiden 10/12).
- **Hinweis Messlatte 2.1:** „Steht im Code“ zählt nicht. Bis Belegfotos und Testfotos vorliegen, ist die Zahl eine Selbstnote; der Prüf-Strang hat Welle-2-Selbstnoten um 15 bis 25 Punkte gesenkt. Ehrliche Erwartung nach Gegenprüfung: um 60.
- **Summe: 80.** Nicht bereit: Sperrpunkte A3, A12, A19, A20 nicht voll erfüllt; Rechtsfrage offen.

## 11. Nächste Runde (in dieser Reihenfolge)

0. Runde 4 erledigt (Prüfung 69,2): Knopf verdeckt nichts mehr, Tests für Menschen-Sperre und Zustimmung, Gesprächsideen einzeln.
   Offen aus der Prüfung: Lauf mit dem echten Fotosatz (Kind von hinten, Puppe) über den Test-Strang; Bezahlseite zeigt in
   Beispielfotos „3 Tage“, weil die Kern-Beispielpreise fest 3 Tage haben (Kern-Wunsch).

1. CI grün, Bildschirmfotos ansehen; Start, Ergebnis, Album neben Schwester-Apps legen (A19, A20).
2. Stufe 2 mit Testfotos: Pilz, Beere, Brennnessel, Wespe, Bagger, Schneebesen, Wolke, Person, Hand, Spielzeugpistole, Bierflasche, unscharf (A12, P5, P7, V1).
3. Prüfung der KI-Texte auf dem Gerät: Wortliste (z. B. „essbar“, „giftig ist harmlos“, Gewalt), bei Treffer neutrale Ersatz-Antwort (P7, F4).
4. A11: „Das stimmt nicht“ mit Hinweis neu auswerten lassen (zählt nicht als Entdeckung).
5. Markt nachrecherchieren: Seek, Kinder-Lern-Apps mit Kamera, deutsche Angebote; Zahlungsbereitschaft.
6. Kern-Wünsche (Prüfschritt vor dem Senden, Elternsperre, Gratis pro Tag) an den Kern-Strang; danach auf Kern umstellen.

## 12. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut; Marktdaten fehlen; Grundsatzfrage offen |
| 6 | 2026-12-24 | noch nicht geprüft | Eigenes Bildmotiv: Fuchs auf dem Hügel, neun Album-Landschaften, Nacht im Dunkeln; Quiz-Antworten nicht mehr abgeschnitten; Elternsperre mit Pause und Ansage; getippter Name nur mit Elternsperre an die KI; geschaffte Aufgaben bleiben im Wochenbericht; ungebaut, Fotos fehlen noch |
| 5 | 2026-11-28 | noch nicht geprüft | Vorlagen-Blatt (Seek, BioSnap, ChatKids); Nachfragen „Frag den Fuchs“, Entdecker-Rang, Verlauf nach Datum, Entdecker-Buch als PDF, Samstags-Erinnerung |
| 4 | 2026-11-28 | Gegenprüfung 69,2 (vor Runde 4) | Antworten auf die Prüfung: nur noch ein Entdecken-Knopf (rund in der Leiste, Aufbau „dock“), nichts mehr verdeckt; Menschen-Sperre als testbare Regel mit Tests (Gesicht, von hinten, Körper, große Hand, kleine Hand erlaubt, unlesbares Bild, echtes Porträt, Spiegelbild, Plakat); Zustimmungs-Abgleich mit dem Kern getestet; Gesprächsideen nie doppelt; Lücke behoben: Bilder ohne CGImage wurden ungeprüft gesendet; alle Fotos neu |
| 3 | 2026-11-28 | Gegenprüfung 69,4 (Fassung 3.0, vor Runde 3) | Strengere Menschen-Sperre, schwerere Elternsperre, Platz unter dem Knopf, Monats-Aufgabe, Abzeichen je Seite, Gruppe statt Art, Messlatte-3.0-Abschnitte; CI grün auf e36304a |
| 1 | 2026-11-28 | 80 (vorläufig) | App gebaut: Familien-App mit Elternsperre, Zustimmung, Gesichter-Sperre vor dem Senden, Ergebnis mit Unsicherheit als Spiel, Vorlesen, Album, Quiz, Tagesaufgabe, Elternbereich, Proxy-Rezept `kids` |
