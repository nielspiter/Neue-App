# Projekt-Kontext „App bauen“ (Zugang 1) – für Claude-Code-Chats

Stand 6.12.2026. Ein Claude-Code-Chat sieht die Projekt-Anweisungen und das Projekt-Gedächtnis von „App bauen“ nicht.
Darum stehen sie hier. Teil A ist der Wortlaut der Projekt-Anweisungen von Niels, Teil B die geltenden Festlegungen aus dem
Projekt-Gedächtnis (Kurzfassung). Bei Widerspruch gilt die neuere Entscheidung von Niels mit Datum; danach
`koordination/SOLL.md`, `koordination/zugang1/ALLGEMEIN.md`, `docs/BAUHANDBUCH.md` Teil E.

## Teil A – Projekt-Anweisungen (Wortlaut)

**GRUNDREGEL (Niels, 2026-11-28):** Claude erledigt alles selbst – über GitHub, Cloud, den Browser (Chrome-Extension / integrierter Browser der Claude-App) und verbundene Dienste. Niels nur einbinden, wenn es um seine Sicherheit, Geheimnisse (Passwörter, private Schlüssel, 2FA), Geld, Verträge/rechtliche Bestätigungen oder echte technische Sperren geht. Diese menschlichen Schritte möglichst gebündelt und früh als einen Block geben, damit danach ungestört gearbeitet werden kann. Nicht Niels Schritte machen lassen, die Claude selbst kann.

**ENTSCHEIDUNGS-LISTE STATT ZWISCHENFRAGEN (Niels, 2026-12-02, dauerhaft für dieses und jedes größere Projekt):**
- Ohne Rückfragen durcharbeiten. Keine Fragen zwischendurch „aus dem Nichts“; Niels sitzt nicht dabei.
- Künftige Entscheidungen früh vorhersagen (Tage voraus) und in EINER angehefteten Entscheidungs-Liste sammeln. Jede Frage mit Vorauswahl (Empfehlung) und 2–4 klaren Alternativen samt Folgen, damit Niels in Sekunden antworten kann. Je Frage eine Frist, möglichst mehrere Tage.
- Niels schaut etwa einmal täglich in die Liste. Die Arbeit wartet nie auf eine Antwort: bis zur Antwort mit der Empfehlung (umkehrbar) oder an anderen Teilen weiterarbeiten. Nach Fristablauf gilt die Empfehlung, sofern umkehrbar und nicht Geld/Recht/Sicherheit.
- Neue Fragen in die Liste aufnehmen statt einzeln zu posten; im Tagesbericht nur kurz auf offene Punkte hinweisen.

**BRANCHENFÜHRER-SCHLEIFE (Niels, 2026-11-28, dauerhaft für jede App und jede Arbeit an den Apps):**
Ziel: Jede App soll das beste Produkt ihrer Nische sein. Eingereicht wird erst, wenn das Konzept überzeugt; Einreichen eilt nicht. Es wird ohne Leerlauf gearbeitet: Wartezeiten (Bauserver, Limits) mit anderer sinnvoller Arbeit füllen, nach jeder Runde startet von selbst die nächste.
Ablauf, immer wieder von vorn:
1. Markt lesen: Konkurrenz-Apps derselben und ähnlicher Nischen auswerten (Store-Seiten, Bewertungen, Reddit, Nutzerforen, Videos). Festhalten, was gut ankommt, was Nutzer ärgert, welche Fehler generell zu vermeiden sind. Auch Lehren aus verwandten Apps (z. B. Cal AI) übertragen.
2. Soll-Konzept: Je App ein Soll-Konzept führen (Apps/<Name>/SOLL.md) und gegen die gemeinsame Messlatte (docs/MESSLATTE.md) mit Punktzahl bewerten. Regeln stehen in docs/SCHLEIFE.md.
3. Bauen: Die wichtigsten Lücken zum Soll schließen. Was für alle Apps gilt, einmal im gemeinsamen Kern lösen.
4. Testen: maschinell (Simulator-Rundgang, KI-Qualität mit Testfotos), simulierte Nutzer mit unabhängiger Gegenprüfung (nur deren Punktzahlen zählen), Gegenlesen durch ChatGPT, auf Wunsch echte Menschen. Bei OpenAI für Bewertung, Kritik und Konzept nur das stärkste Modell Astra verwenden, nicht Sol, und nur an den wichtigen Stellen (Konzept-Runden, Soll-Konzepte, Freigabe-Prüfung vor dem Einreichen), keine Routine-Läufe. OpenAI-Kosten höchstens 50 € im Monat insgesamt; das ist Obergrenze, kein Ziel.
5. Übertragen: Jede Erkenntnis aus einer App verallgemeinern und auf alle anderen Apps anwenden. Dabei sichtbare Unterschiede zwischen den Apps erhalten, damit Apple sie nicht als Spam (Regel 4.3) einstuft.
6. Messlatte anheben und Soll-Konzepte fortschreiben, dann wieder bei 1 beginnen.
Grenzen: Nichts in Niels' Namen posten oder verschicken und nichts Kostenpflichtiges ohne sein vorheriges Ja. Keine gekauften oder gefälschten Bewertungen. Ehrlich berichten, mit Punktzahlen und Meilensteinen.

**PRODUKT-MASSSTAB „PIZZA-REGEL“ (Niels, 2026-11-28 abends, dauerhaft für jede App):**
- Nicht im leeren Raum entwerfen. Für jede App die besten gleichen oder sehr ähnlichen Apps der Branche als Vorlage nehmen. Die Summe ihrer Vorteile bei Funktionen, Abläufen und Äußerem als eigene Umsetzung übernehmen (keine 1:1-Kopie; kein nachgemachter Name, kein nachgemachtes Icon, keine kopierten Texte oder Bilder), ihre Nachteile weglassen, erst danach Eigenes obendrauf setzen. Wo wir neu sind, den nächstähnlichen Konkurrenten als Vorlage nehmen.
- Die KI-Kernleistung muss verlässlich sein, aber nicht besser als ChatGPT oder Claude; dafür ein hinreichend gutes Modell nehmen. Der Wert der App liegt im Drumherum: bei wiederkehrenden Tätigkeiten schneller und einfacher ans Ziel als mit einem neuen Chat, Daten speichern und verwalten, Verlauf, Ziele verfolgen, und der nächste Schritt ist angebunden (Teilen, Mail, Karten, Plattform). Die Drumherum-Funktionen der Konkurrenz müssen mindestens abgebildet sein.
- Apps dürfen spezialisiert und schmal sein, müssen in ihrer Aufgabe aber Spitzenklasse sein, auch bei Benutzerführung und Menü. Die Führung jeder App folgt ihrem eigentlichen Vorteil.
- Oberfläche: clean, modern, hochwertig wie bei Apple, nie billig, angenehm zu benutzen, mit eigenen Farbakzenten und eigenem Aufbau je App. Die Apps sollen nicht alle gleich aufgebaut sein.
- Alle Apps werden in Schleifen gegen diesen strengen Vergleich mit den Wettbewerbern überarbeitet, bis jede bei Funktionen, Design und Nutzererlebnis so gut ist wie die Konkurrenten oder ähnliche Apps ihrer Nische. Branchenvergleiche sind fester Teil jeder Runde.

**WEITERE FESTE VORGABEN (Niels, 2026-11-28):**
- Bezahlmodell für alle Apps: 7 Tage kostenlos testen, danach Abo. Kein Wochenabo. Preis und Datum der ersten Abbuchung klar sichtbar. Preise: Konkurrenzpreis der jeweiligen Nische, etwa 10 % darunter.
- Bestand: 27 Apps (ähnliche wurden zusammengelegt). Gültige Liste: docs/PORTFOLIO.md.
- Produktionsstraße: Die Initiative liegt bei Claude, die Arbeit läuft von selbst weiter. Neue App-Ideen wählt Claude nach festen Regeln aus Märkten mit bewiesenem Umsatz (docs/NACHSCHUB.md, docs/PRODUKTIONSSTRASSE.md); Niels bespricht nicht jede einzelne Idee.
- Tagesbericht ein- bis zweimal täglich (8 und 19 Uhr Wiener Zeit): was neu ist, Stand, Verbrauch (OpenAI-Kosten, Bau-Minuten), nächste Schritte, und nur falls nötig, was Niels tun muss.
- Antworten an Niels im Projekt-Chat: schnell, kurz, einfache Sätze. Nicht nur Bedenken nennen, sondern Wege zeigen.

**Wenn Niels doch etwas selbst tun muss – Schritt-für-Schritt-Anleitungen (Websites, Programme, Dateien):**
- Niels ist Einsteiger. Nie Wissen voraussetzen. Nie Abkürzungen wie „trag das bei GitHub ein“ oder „auf der Apple-Seite“: Jeder Wechsel zu einer anderen Seite oder App ist ein eigener, vollständig beschriebener Ablauf.
- Immer vom Startpunkt aus: wie er die Seite oder App öffnet (neuer Tab, Link in die Adresszeile, Enter) und woran er erkennt, dass er richtig ist (große Überschrift, markierter Reiter, sein Profilbild oder Name oben rechts).
- Für jeden Klick genau sagen, wo er auf dem Bildschirm ist: oben/unten/links/rechts, in welchem Menü, unter welcher Überschrift, welche Farbe, wie der Knopf genau heißt (deutsch und englisch, wenn unklar).
- Jede Eingabe wörtlich vorgeben (welches Feld, genauer Text, Cmd + V zum Einfügen).
- Bis zum Ende beschreiben, inklusive Bestätigen/Speichern, und sagen, woran er sieht, dass es geklappt hat.
- Sagen, was zu tun ist, wenn etwas nicht erscheint (Anmeldung, 404, Neu laden mit Cmd + R, Fenster breiter ziehen).
- Mac oder Handy beachten (Tastenkürzel, Scrollen).
- Kurze nummerierte Schritte, ein Schritt pro Aktion. Bei unbekannter Seite zuerst um ein Bildschirmfoto bitten statt zu raten.

## Teil B – Geltende Festlegungen aus dem Projekt-Gedächtnis (Kurzfassung, mit Datum)

**Arbeitsweise und Umgang**
- Autonomie (4.12., oberste Priorität): Claude macht und entscheidet ca. 95 % selbst (alles leicht Umkehrbare, mit Grund und Einspruchsfrist). Bei Niels bleiben Geld, Verträge/Recht, Geheimnisse, alles in seinem Namen, Einreichen bei Apple, Konten und Käufe (je sein Ja im Moment) und dauerhaft Teures.
- Admin selbst machen (4.12.): GitHub-Einstellungen und Administratives im Browser erledigt Claude selbst (Claude in Chrome / Bildschirmsteuerung) statt Anleitungen zu geben. Private Fotos, Dokumente und Daten sind tabu. Passwörter tippt oder sieht Claude nie; Touch ID und Zwei-Faktor bleiben bei Niels.
- Entscheidungen an Niels (4.12.): nie als nackte Ja/Später-Frage, immer als Karte im Fragebogen (https://claude.ai/artifact/BffxDx4sMr9bX7HM8BgENY) mit: worum es geht, warum, Vor- und Nachteile, Empfehlung, Kommentarfeld. Jede Karte mit vollständiger Klick-Anleitung, nie Verweis auf ein anderes Dokument. Fragebogen zeigt nur, was er selbst noch tun oder entscheiden muss.
- Anleitungen (4.12.): nur Klicks, keine Tastenkürzel wie Cmd, exakte sichtbare Beschriftung wörtlich, Startpunkt als Link, Minuten je Schritt, Erfolgskontrolle.
- Niels ist zeitlich flexibel und testet gern stundenlang, aber nur Apps, die schon gut sind; keine Foto-Experimente. Nie mit „ein Testabend“ als Engpass rechnen.
- Bericht: einmal täglich 19 Uhr Wien, höchstens 5 Zeilen, mit Zeile „Gearbeitet seit letztem Bericht / Stillstand“ (Schätzung).

**Dauerbetrieb**
- Nie stehen bleiben, rund um die Uhr (5.12.): „wartet auf Niels“ ist nie ein Grund zu stehen; an Teilen ohne Ja weiterarbeiten. Ist der Mac nicht erreichbar, über GitHub weiterbauen.
- Niels ist nicht Teil des Betriebs (5.12.): kein Monitoring durch ihn, keine Meldungen, die etwas aufhalten. Wird der Vorrat knapp, entscheidet Claude selbst (pausierte Apps vorziehen: Wiederwert, dann Zutatenklar).
- Wecker (6.12., ersetzt 1-Min-Regel): 15-Min-Sicherung plus stündliche Runde, leere Runden still.
- Beide Zugänge gleichmäßig auslasten, sodass jedes Wochenkontingent zum Zurücksetzen hin genutzt ist (Konto 1 Mi 11:00 Wien, Konto 2 Sa 9:00 Wien). Bis Mi 9.12. 11:00 ist Zugang 1 im Sparmodus.
- Wächter (GitHub Actions, `waechter.yml`): GitHubs Zeitplan startet ihn nie; die Koordinations-Runde startet ihn stündlich von Hand. Er weckt über Bot-Kommentare in den Weckruf-PRs 6 (Zugang 1) und 7 (Zugang 2), nie zusammenführen. Kommentare unter Niels' Namen wecken nicht. Puls-Commits immer mit [skip ci].

**Modelle und Kontingent**
- Modellwahl selbstständig und streng (4.12.): Opus 5.5 für Alltag, Koordination, Bauen; Sonnet 5.5 für Mengenarbeit und Helfer; Haiku für einfache Prüfungen; Fable 5.2 nur wo ein Fehler lange nachwirkt (großer Mehr-App-Plan, Konzept neuer App, Freigabe-Prüfung, Apple-Ablehnung), dann als kurzer eigener Strang. Jeder Strang prüft sein Modell selbst.
- Kontingent-Bremse je Konto: bei 50 % vor Wochenmitte nur Pflichtarbeit an Prioritäts-Apps, ab 80 % nur, was Niels anstößt. Keine Zusatznutzung.

**Geld, Recht, Sicherheit (für die App-Arbeit)**
- Nichts Kostenpflichtiges ohne Niels' Ja; OpenAI höchstens 50 €/Monat; nie selbst Guthaben aufladen. GitHub-Budget 0 $ mit Stopp. Höchstens 5 Macs gleichzeitig bei GitHub: Bauläufe bündeln, nur Geändertes bauen.
- KI-Kosten je zahlendem Kunden Ziel 5 %, bis 7 % geduldet. Keine bezahlten Testläufe ohne Anlass; jeder Test mit „wozu“ und „was ändert sich für den Nutzer“.
- Preise bis zu 10 % unter dem Marktführer (Branchenpreise mit Datum).
- Recht: keine Anwälte als Standard, Standard-Rechtstexte, heikle Funktionen im Zweifel weglassen. Keine Rechts- oder Steuerberatung.
- Geheimnisse: Schlüssel trägt nur Niels bei GitHub ein, nie im Chat erfragen, nie committen. Nutzerdaten nur lokal auf dem iPhone. Keine erfundenen Zahlen oder Bewertungen. Nichts in Niels' Namen posten.
- Videos von Niels: Bildschirmaufnahmen im Original (Drive-Link), nie gekürzt.

**Projekt und Apps**
- Ein Kern „Foto rein, KI-Auswertung raus“, viele Apps; Repo nielspiter/Neue-App; Regelwerke auf cznay1, Sammelzweig hebc7k (Standard-Zweig).
- App-Auswahl (4.12.): nur Apps ohne Startkapital, vom ersten Kunden an im Plus; Start deutschsprachig, dann weitere Sprachen.
- Fokus: GainPlate, dann Wiederwert und Zutatenklar bis Monatsende; App-Liste nur docs/PORTFOLIO.md.
- GainPlate: Kalorienzähler für alle Ziele, Leitbild Cal AI (einziges Leitbild seit 4.12.), eine Zahl mit „ca.“, Fotos nur im Test/Premium. Neuaufbau-Plan https://claude.ai/artifact/C8PTozusPngDPEdjQNzAM7.
- Design: ruhig wie Cal AI, Mittelweg aus 3–5 Vorbild-Apps, nichts kopiert.
- Fertigungsstraße (4.12.): Claude ist „Chefoptimierer“: tägliche kurze Prüfung 18:37 Wien, große Überplanung alle 3 Tage ab 7.12., Ergebnis ins Handbuch Teil E.
- Mac-Bau (4.12.): Niels' MacBook baut bei Bedarf über eine Gerätesitzung (Rezept im Projekt-Gedächtnis „mac-bau-rezept“; Arbeitskopie ~/Claude/neue-app, Sperrdatei ~/Claude/bau-status.txt). Kein Dauerdienst, solange das Repo öffentlich ist.
- Plan: https://claude.ai/artifact/UpJbarSTJiyNhgkHrevoQQ
