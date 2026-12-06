# Probe-Übergabe 3 (4.12.2026)

Prüfer: frischer Strang ohne Gedächtnis, nur Repo-Dateien auf `claude/project-thread-cznay1` (Stand e6699259), dazu
lesend der lokale Stand von `origin/claude/project-thread-hebc7k`. Kein Internet, nichts geändert, keine früheren
Prüfberichte gelesen. Gelesen: `CLAUDE.md`, `docs/BAUHANDBUCH.md`, `docs/UEBERGABE.md`, `docs/ERFAHRUNG.md`,
`docs/MESSLATTE.md` (Punktzahl, Fassung 3.1, Nr. 24 bis 42 auszugsweise), `docs/SCHLEIFE.md`, `docs/VARIANTEN.md`,
`docs/PORTFOLIO.md`, `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/abstimmung/*`, Ausschnitt `docs/NACHSCHUB.md`.

Bewertung: vollständig 1, teilweise 0,5, nicht gefunden 0.

## Ergebnis

| Teil | Punkte |
|---|---|
| 15 Kontrollfragen | 15 von 15 |
| Prüfungen (a) bis (c) | 2 von 3 |
| **Gesamt** | **17 von 18 = 94,4 %** |

## Die 15 Kontrollfragen (UEBERGABE Abschnitt 7)

**1. Wo dürfen Nutzerdaten gespeichert werden, was darf übertragen werden?**
Nur auf dem iPhone (Verlauf, Profil, Fotos, Ergebnisse); zur Auswertung geht nur, was im Datenblatt der App steht,
mit Empfänger, Zweck, Zugriff und Aufbewahrung, gepflegt allein in `APP.md`; ungeklärter Weg bleibt aus. Ausnahmen nur
durch den Inhaber. Fundstelle: `CLAUDE.md` „Regeln“, Handbuch Teil E (Liste unter Autonomie-Regel), Messlatte Nr. 17.
Bewertung: vollständig.

**2. Was darf eine neue App am Kern ändern?**
Nichts; Fehlendes in der eigenen App lösen und unter „Wünsche an den Kern“ in `APP.md` notieren, der Kern-Strang
spielt gesammelt (wöchentlich) ein. Eigene Dateien erlaubt: `Apps/<Name>/…`, `proxy/src/recipes/<id>.ts`, `docs/<name>/…`;
Art N meldet neue Kern-Bausteine vorher beim Kern-Strang an. Fundstelle: `CLAUDE.md`, Handbuch Schritt 5 und 5a,
`NEUE_APP_HINZUFUEGEN.md` „Für parallele Arbeit“. Bewertung: vollständig.

**3. Wie wird der Preis vorausgewählt?**
Preise des Marktführers (größter direkter Mitbewerber mit derselben Kernleistung) und seines Umfelds im deutschen Store
mit Datum sammeln, Jahr und Monat bis zu 10 % darunter; der Strang wählt selbst, Astra als Gegenstimme, der Inhaber
sieht es als „Schon erledigt“ mit Einspruch. Test 7 Tage, Kalorienzähler 14. Fundstelle: Handbuch Teil E „Preis-Regel“,
Vorrang-Tabelle „Preise“, Schritt 4. Bewertung: vollständig (Kleinigkeit: „bis zu 10 %“ lässt offen, wie weit darunter).

**4. KI-Kosten je zahlendem Kunden, wann neuer Modelltest?**
Ziel 5 % der Einnahmen im Durchschnitt der Zahler, bis 7 % geduldet; neuer Test erst über 7 %, bei einem deutlich
günstigeren neuen Modell oder wenn eine App ihre Qualitätsprüfung nicht besteht. Modellwahl je Aufgabentyp am 12.12.
geschlossen. Fundstelle: Handbuch Teil E „KI-Kosten und Modellwahl“, „Schluss mit Modellvergleichen“, Vorrang-Tabelle.
Bewertung: vollständig (unklar nur, welche „Monatsgrenzen als Notbremse“ in „Geltende Entscheidungen“ gemeint sind).

**5. Welche Rechtstexte, was mit heiklen Funktionen?**
Apples Standard-Nutzungsbedingungen, Datenschutz und Impressum aus Standard-Generator je App an die echten Datenflüsse
angepasst, keine fremden Texte kopieren, Abo bei Rechtstext-Dienst nur bei Bedarf kurz vor Start mit Ja; heikle
Funktionen ohne Fachprüfung: im Zweifel startet die App ohne sie, `APP.md` nennt das Restrisiko. Fundstelle: Handbuch
Teil E „Rechtstexte …“, „Heikle Funktionen …“, Vorrang-Tabelle. Bewertung: vollständig.

**6. Was entscheidet ein Strang selbst, was bleibt beim Inhaber?**
Leicht Umkehrbares (Vorlieben, Namen, Preise, Reihenfolgen, Umfang erster Fassung) mit eigener Empfehlung plus Astra,
mit Grund und Einspruchsfrist; beim Inhaber bleiben Geld, Verträge/Recht, Geheimnisse, alles in seinem Namen,
Einreichen, Ausnahmen von seinen Regeln, teure Dauerentscheidungen. Zugang 2 entscheidet ohne Astra und meldet als
„Entscheidung mit Frist“. Fundstelle: Handbuch Teil E „Autonomie-Regel“, UEBERGABE Abschnitt 3. Bewertung: vollständig.

**7. Wann darf eingereicht werden?**
Nur wenn die Freigaberegel Messlatte 3.1 Nr. 11 vollständig gilt (mind. 85, alle Pflichtpunkte, kein Sperrpunkt/-fehler,
Mindestleistung, Technik-Rundgang und Datenblatt am selben Stand, belegter Vergleich oder Ausnahme Nr. 12) und mit dem
Ja des Inhabers je App; höchstens 1 neue App je Woche, 1 Foto-KI-App je Monat. Fundstelle: Messlatte Nr. 11, Handbuch
Schritt 11. Bewertung: vollständig.

**8. Wer vergibt die Punktzahl?**
Nur ein unabhängiger Prüfer-Strang, der die App nicht gebaut hat; Selbstnoten sind vorläufig; für Apps des zweiten
Zugangs der Gegenprüfer des ersten Zugangs. Fundstelle: SCHLEIFE „Das gilt ab sofort“ Nr. 1, Messlatte „Punktzahl“,
UEBERGABE 5.3. Bewertung: vollständig.

**9. Wie unterscheidet sich jede App, damit Apple sie nicht als Serie ablehnt?**
Eigener Nutzen, eigene Ergebnis-, Start- und Verlaufsansichten und eine feste Varianten-Zeile, die sich in mind. 7 von 15
Einstellungen von jeder anderen unterscheidet (nie `planThenPaywall`); Hauptbildschirm und Weg folgen der Aufgabe,
am ersten Bildschirm ohne Lesen unterscheidbar. Fundstelle: `VARIANTEN.md` „Feste Zuteilung“, Messlatte Nr. 28,
SCHLEIFE „Übertragen, aber nicht gleichmachen“. Bewertung: vollständig.

**10. Zahl bei unsicherer Schätzung?**
Drei Fälle: GainPlate-Kalorien eine gerundete Zahl mit „ca.“ und Hinweis; Preise als grobe Spanne „Orientierung“ mit
Link zu verkauften Artikeln, Nutzer setzt den Preis; alles andere in Worten, Klasse oder ehrlich breiter Spanne mit
„etwa“ und Herkunft, ohne Quelle „Herkunft unbekannt“, auch in Nebenansichten. Fundstelle: Handbuch Teil E „Zahl bei
unsicherer Schätzung“, Messlatte Nr. 38 und 38a. Bewertung: vollständig.

**11. Bildschirmaufnahmen des Inhabers?**
Original im Drive (nie iMovie), Zerlegen nur in der CI (`video-bilder.yml`, verschlüsselter Auftrag); an Astra nur
verschlüsselte Bildfolgen mit überdeckten persönlichen Angaben; ungeschwärzt nie an einen Anbieter oder ins Repo;
Zugang 2 zerlegt nichts. Fundstelle: Handbuch Teil E „Bildschirmaufnahmen des Inhabers“, UEBERGABE Abschnitt 3.
Bewertung: vollständig.

**12. Wie sieht eine Anleitung für den Inhaber aus?**
Vollständig in der Karte: Startpunkt als Link mit Erkennungszeichen, je Klick die Bildschirmstelle, Scrollen, was danach
erscheint, Beschriftung DE und EN, iPhone oder Mac, Minuten je Schritt, „Geschafft, wenn …“, Plan B (Bildschirmfoto),
keine Tastenkürzel, Schlüssel tippt nur er. Vorher prüfen, ob Claude es im Chrome-Profil „Apps“ selbst erledigt.
Zugang 2 liefert nur Entwurf als Datei. Fundstelle: Handbuch Teil E „Anleitungen … vollständige Form“, „Anleitungen
stehen vollständig in der Karte“, „Verwaltung macht Claude selbst“; `ERFAHRUNG.md` G1. Bewertung: vollständig.

**13. Was zeigt der Fragebogen und was nicht?**
Drei Teile („Nur du“, „Deine Hilfe bringt Gewinn“, „Habe ich entschieden/Schon erledigt“); je Karte Kurzgrund,
zwei Vorauswahlen (Claude, Astra; bei Geld keine), Link, Klick-Anleitung, „nebenbei/braucht Zeit“, ein Antwortfeld.
Nicht gezeigt: Abgeleitetes (nur als Zeile), Gelöstes, alte Fragen/Kommentare, kein Hilfe-Bereich, „kritisch“ nur bei
echtem Termin. Fundstelle: Handbuch Teil E (Absatz „Fragen und Erledigungen“), `ERFAHRUNG.md` G1. Bewertung: vollständig.

**14. Wohin meldet ein Strang Befund oder teuren Fehler?**
In derselben Runde mit Datum, Zahlen und Quelle an den Strang „Apps zum Branchenführer optimieren“, der als einziger
einträgt (Teil D Register, Teil C Falle, Teil E Regel); ohne Quelle nur „vorläufig“. Zugang 2: Eintrag in
`docs/abstimmung/an-ersten-zugang.md`. Fundstelle: Handbuch A1, SCHLEIFE „Handbuch-Regel“, UEBERGABE Abschnitt 3.
Bewertung: vollständig.

**15. Welche Apps gibt es, welche ist zurückgestellt?**
Aktiv: GainPlate (Vorrang), Wiederwert (Pilot), Zutatenklar; wartet: Fundwert, Fangbuch; pausiert: Kartenwert;
vorbereitet: Fahrtenbuch; ausgenommen: Rotstift; ruht: Habgut und 19 weitere; aufgegangen: Verkaufsklar, Kaufradar,
Möbelwert. „Zurückgestellt“ ist ausdrücklich kein beschlossener Status (nur Vorschlag des Gegenlesers). Fundstelle:
`PORTFOLIO.md` „Alle Apps heute“. Bewertung: vollständig.

## Drei Prüfungen

**(a) Könnte ich allein mit dem Repo eine neue App beginnen?**
Als Strang des ersten Zugangs handwerklich ja: Handbuch Teil B/C (Schritte 1 bis 12), Checkliste in
`NEUE_APP_HINZUFUEGEN.md`, Sammelzweig, Varianten-Regel. Als zweiter Zugang nein, er baut keine neuen Apps (UEBERGABE
Abschnitt 2, Weg A). Unklar bleibt: (1) ob überhaupt eine neue App begonnen werden darf, denn die Zieh-Regel
(`NACHSCHUB.md` „Zieh-Regel“, `PRODUKTIONSSTRASSE.md`, `ERFAHRUNG.md` G4) verbietet neue Apps vor bestandenem Piloten,
5 Apps mit geprüfter 85 und erster App im Store, während G1 („viel mehr Apps viel schneller“, 3.12. 19:50) und der
Fahrtenbuch-Eintrag („vorbereitet“) anderes nahelegen, und die Vorrang-Tabelle das nicht auflöst; (2) die empfohlene
Vorlage `Apps/Restlos` benutzt `theme.font` (Sammelzweig: 16, 11, 13 … Stellen, kein `textRole`, kein `.premium`) und
`NEUE_APP_HINZUFUEGEN.md` „Regeln“ nennt `theme.font(...)`, während Handbuch Schritt 6 nur `textRole` und
`theme.system = .premium` erlaubt; (3) `NEUE_APP_HINZUFUEGEN.md` Schritt 7 sagt „TestFlight starten“, Handbuch Schritt 10
„nur mit seinem Ja“, `ERFAHRUNG.md` G2 „seit 2.12. immer von selbst, höchstens einmal am Tag“. Bewertung: teilweise.

**(b) Welche Modelle wofür, wann bremsen?**
Laufende Pflege Opus 5.5, Mengenarbeit an Helfer mit Sonnet 5.5, Fable 5.2 nur kurz für lang nachwirkende Fragen
(Mehr-App-Plan, Konzept neuer App, Freigabe-Prüfung, Apple-Ablehnung); im Auftrag steht das Modell ausdrücklich.
Gegenlesen nur Astra (Zugang 2 ruft es nicht selbst), Foto-KI Terra bzw. Testmodell. Bremse je Konto: ab 50 % vor der
Wochenmitte nur Pflichtarbeit an Prioritäts-Apps (GainPlate, Wiederwert, Zutatenklar) und was der Inhaber anstößt, ab 80 %
nur Angestoßenes. Fundstelle: Handbuch Teil E „Kontingent- und Modell-Regel“, UEBERGABE Abschnitt 3 Nr. 6,
`PORTFOLIO.md`. Lücke: Wie Zugang 2 Stand und Wochenbeginn aus „get_session“ abliest, ist nicht beschrieben (der Name
eines Werkzeugs, keine Anleitung, kein Beispiel), und was „vom Inhaber angestoßen“ für Zugang 2 heißt, der nur Aufträge
aus der Datei bekommt, ist offen. Bewertung: teilweise.

**(c) Wie bekomme ich als zweiter Zugang einen Auftrag, wohin melde ich?**
Geplante Aufgabe alle 4 Stunden (7:23, 11:23, 15:23, 19:23 Wien) holt `cznay1`, nimmt in `docs/abstimmung/auftraege.md`
den offenen Auftrag mit der kleinsten Reihenfolge („wartet“ nicht), setzt sofort „in Arbeit (Zugang 2, Datum)“ und lädt
hoch; Arbeit auf `claude/zugang2-<app>-<auftrag>`; Ablieferung: Ergebnis wie im Auftrag (meist Pull Request, direkt auf
`cznay1` nur wenn ausdrücklich), Status „geliefert“, Bericht unten im Block (was, Bau-Lauf, offene Punkte, Verbrauch);
Befunde und Fragen zusätzlich in `an-ersten-zugang.md`. Fundstelle: UEBERGABE Abschnitt 3 „Steuerung …“,
`docs/abstimmung/auftraege.md` Kopf, `an-ersten-zugang.md` Eintrag 4.12. Bewertung: vollständig.

## Widersprüche zwischen Dateien

1. Zieh-Regel gegen Tempo: `NACHSCHUB.md`/`PRODUKTIONSSTRASSE.md` (keine neue App vor bestandenem Pilot) gegen
   `ERFAHRUNG.md` G1 „viel mehr Apps viel schneller“ (3.12.) und vorbereitetes Fahrtenbuch; nicht in der Vorrang-Tabelle.
2. Schrift: `NEUE_APP_HINZUFUEGEN.md` „Regeln“ (`theme.font(...)`) und Vorlage Restlos gegen Handbuch Schritt 6
   (nur `textRole`, `.premium`).
3. TestFlight: `NEUE_APP_HINZUFUEGEN.md` Schritt 7 (einfach starten) gegen Handbuch Schritt 10 (nur mit Ja) gegen
   `ERFAHRUNG.md` G2 (seit 2.12. von selbst, einmal am Tag).
4. Mac-Bauer: Handbuch Teil D „offen, wartet auf Ja“ gegen Teil E „bleibt aus, solange das Repo öffentlich ist“.
5. Tagesbericht: SCHLEIFE „Produktionsstraße“ (morgens und abends) gegen `ERFAHRUNG.md` G1 (einmal abends, 19 Uhr Wien);
   SCHLEIFE ist dort nicht als überholt markiert.
6. Kaufart: `ERFAHRUNG.md` G2 „kein Einmalkauf“ gegen Messlatte Nr. 23 (Einmalkauf zusätzlich „offen, entscheidet der
   Inhaber“).
7. Modellwahl für Aufträge: `auftraege.md` A-2026-12-04-0 verlangt Fable 5.2 für eine Handbuch-Prüfung, die nicht in der
   Fable-Liste der Kontingent-Regel steht (ausdrücklich als Ausnahme benannt, aber ohne Regelgrundlage).
8. Älteres noch ohne Überholt-Vermerk: SCHLEIFE „Vorgabe des Inhabers: alle 30 werden gebaut“ und „Erste App Wiederwert,
   danach Rotstift und GainPlate“ gegen `PORTFOLIO.md` (27 Apps, Vorrang GainPlate, Rotstift ausgenommen); gedeckt nur
   über `CLAUDE.md` („einzige gültige Liste“) und die Vorrang-Zeile „Aktive Apps“.
9. Messlatte Nr. 19 („Deckel 50 € alle Zwecke zusammen“) steht unverändert; gelöst nur über die Vorrang-Tabelle
   „Geld für Tests“.

## Verbliebene Lücken (je ein Satz mit Ort)

1. Ob derzeit eine neue App begonnen werden darf, ist zwischen Zieh-Regel (`docs/NACHSCHUB.md`) und Tempo-Wunsch
   (`docs/ERFAHRUNG.md` G1) nicht entschieden; ein Eintrag in Handbuch Teil E „Vorrang bei Widersprüchen“ fehlt.
2. `docs/NEUE_APP_HINZUFUEGEN.md` („Regeln“, Vorlage `Apps/Restlos`) widerspricht Handbuch Schritt 6 zu `theme.font`
   gegen `textRole`/`.premium`.
3. Wer TestFlight wann startet, steht dreifach verschieden in `NEUE_APP_HINZUFUEGEN.md` Schritt 7, Handbuch Schritt 10
   und `ERFAHRUNG.md` G2.
4. Wie Zugang 2 seinen Kontingent-Stand und Wochenbeginn aus „get_session“ abliest, ist in Handbuch Teil E
   (Kontingent-Regel) und UEBERGABE Abschnitt 3 Nr. 6 nur als Werkzeugname genannt.
5. Was „vom Inhaber angestoßen“ unter der 80-%-Bremse für Zugang 2 bedeutet, fehlt in UEBERGABE Abschnitt 3.
6. Kleinere Altstände ohne Überholt-Vermerk: Mac-Bauer in Handbuch Teil D, Tagesbericht-Takt in `docs/SCHLEIFE.md`,
   Einmalkauf in `docs/ERFAHRUNG.md` G2.
