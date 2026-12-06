# Probe-Übergabe 4 (4.12.2026)

Prüfer: frischer Strang, kennt nur das Repo. Gelesen: Regelwerke auf `claude/project-thread-cznay1` (Stand `ae3333f2`),
zum Gegencheck `CLAUDE.md`, `docs/NEUE_APP_HINZUFUEGEN.md` und `Apps/Restlos` auf dem Sammelzweig `hebc7k` (`1f066794`).
Nicht gelesen: `docs/abstimmung/pruefung-*`, `/mnt/project-files`, frühere Prüfberichte. Nichts geändert.

Wertung: vollständig 1, teilweise 0,5, nicht gefunden 0.

## Ergebnis

| Teil | Punkte |
|---|---|
| 15 Kontrollfragen (UEBERGABE Abschnitt 7) | **15 von 15** |
| Prüfungen (a) bis (d) | 3 von 4 |
| **Gesamt** | **18 von 19 = 94,7 %** |

## Die 15 Kontrollfragen

**1. Nutzerdaten und Übertragung** – vollständig.
Nutzerdaten (Verlauf, Profil, Fotos, Ergebnisse) nur auf dem iPhone; übertragen wird nur, was im Datenblatt in `APP.md`
steht (was, an wen, wozu, Zugriff, Aufbewahrung); solange das ungeklärt ist, bleibt der Weg aus; Ausnahmen nur der Inhaber.
Fundstellen: `CLAUDE.md` „Regeln“; Handbuch Teil E (Liste unter „Autonomie-Regel“); `MESSLATTE.md` Nr. 17; `NEUE_APP_HINZUFUEGEN.md` „Regeln“. Widerspruch: keiner.

**2. Was eine neue App am Kern ändern darf** – vollständig.
Nichts, „ohne Ausnahme“; Fehlendes in der eigenen App lösen und unter „Wünsche an den Kern“ in `APP.md` melden; der
Kern-Strang spielt wöchentlich ein. Eigene Dateien: `Apps/<Name>/`, `proxy/src/recipes/<id>.ts`, `docs/<name>/`.
Fundstellen: `CLAUDE.md`; Handbuch Schritt 5; `NEUE_APP_HINZUFUEGEN.md` „Für parallele Arbeit“; UEBERGABE Abschnitt 3 (Rezept-Datei darf Zugang 2 anlegen).
Kleiner Widerspruch: Handbuch Schritt 5a („neue Bausteine so in den Kern …“) klingt nach eigener Kernänderung; aufgelöst nur durch „vorher beim Kern-Strang anmelden“ in `NEUE_APP_HINZUFUEGEN.md`.

**3. Preis-Vorauswahl** – vollständig.
Preise des Marktführers und Umfelds im deutschen Store mit Datum sammeln, Jahr und Monat bis zu 10 % darunter; der
Strang wählt selbst, der Inhaber sieht es als „Schon erledigt“ mit Einspruch. Zwei Abos (Jahr, Monat), 7 Tage Test (Kalorienzähler 14), kein Wochenabo.
Fundstellen: Handbuch Teil E „Preis-Regel“, „Geltende Entscheidungen“, Vorrang-Tabelle „Preise“, Schritt 4. Widerspruch: keiner offen (alte Stellen als überholt markiert).

**4. KI-Kosten je Zahler, neuer Modelltest** – vollständig.
Ziel 5 % der Einnahmen im Durchschnitt der Zahler, bis 7 % geduldet; neu getestet wird erst über 7 %, bei einem deutlich
günstigeren neuen Modell oder wenn eine App ihre Qualitätsprüfung nicht besteht.
Fundstellen: Handbuch Teil E „KI-Kosten und Modellwahl“, „Schluss mit Modellvergleichen“, Vorrang-Tabelle. Unklar: „Monatsgrenzen bleiben als Notbremse“ (Geltende Entscheidungen) – welche Grenzen, steht nicht dabei.

**5. Rechtstexte, heikle Funktionen** – vollständig.
Apples Standard-Nutzungsbedingungen, Datenschutz und Impressum als Standard-Texte an die echten Datenflüsse angepasst,
keine Anwälte, keine fremden Texte kopieren, Abo nur bei Bedarf kurz vor Start mit Ja. Heikle Funktionen ohne
Fachprüfung: im Zweifel startet die App ohne sie; `APP.md` nennt das Restrisiko.
Fundstellen: Handbuch Teil E „Rechtstexte und Prüfungen ohne Anwalt“, „Heikle Funktionen“, Vorrang-Tabelle. Widerspruch: alte Fassung „hinter Schalter“ ausdrücklich überholt.

**6. Was ein Strang selbst entscheidet** – vollständig.
Leicht Umkehrbares (Namen, Preise, Reihenfolgen, Umfang) selbst, mit Astra als Gegenstimme, Grund und Einspruchsfrist;
beim Inhaber bleiben Geld, Verträge, Recht, Geheimnisse, alles in seinem Namen, Einreichen, Ausnahmen von seinen Regeln, dauerhaft teure Wahl. Zugang 2 entscheidet ohne Astra und meldet als „Entscheidung mit Frist“ (7 Tage).
Fundstellen: Handbuch Teil E „Autonomie-Regel“; UEBERGABE Abschnitt 3 „Eigene Entscheidungen“. Widerspruch: keiner.

**7. Wann eingereicht wird** – vollständig.
Nur wenn Messlatte 3.1 Nr. 11 vollständig erfüllt ist (≥ 85 Punkte, alle Pflichtpunkte, kein Sperrpunkt/-fehler,
Mindestleistung, Technik-Rundgang und Datenblatt am selben Stand, Vergleich belegt) und mit dem Ja des Inhabers je App.
Fundstellen: `MESSLATTE.md` Nr. 11, 12; Handbuch Schritt 11; Vorrang-Tabelle „Einreichen“. Widerspruch: „ab 85 Punkten“ in SCHLEIFE als überholt markiert.

**8. Wer die Punktzahl vergibt** – vollständig.
Nur ein unabhängiger Prüfer, der die App nicht gebaut hat (Gegenprüfer des ersten Zugangs); Selbstnoten sind vorläufig.
Fundstellen: `SCHLEIFE.md` „Das gilt ab sofort“ Nr. 1; `MESSLATTE.md` „Punktzahl“; UEBERGABE Abschnitt 5 Nr. 3.

**9. Unterscheidung gegen Apple 4.3** – vollständig.
Eigene Zeile in `VARIANTEN.md` (neue App: mindestens 7 von 15 Einstellungen anders, nie `planThenPaywall`, Eintrag durch
den führenden Strang), eigene Ergebnis-, Start- und Verlaufsansichten, eigener Nutzen; Hauptbildschirm folgt der Aufgabe, am ersten Bildschirm ohne Lesen erkennbar.
Fundstellen: `VARIANTEN.md` „Neue App bekommt ihre Zeile“, „Was jede App selbst gestalten muss“; `MESSLATTE.md` Nr. 28, 29.

**10. Zahl bei unsicherer Schätzung** – vollständig.
Drei Fälle: Kalorien in GainPlate eine Zahl mit „ca.“ und Hinweis (38a); Preise als grobe Spanne „Orientierung“ plus
echte Verkäufe, Nutzer setzt Preis; alles andere in Worten, grober Klasse oder ehrlich breiter Spanne mit „etwa“ und Herkunft, ohne Quelle „Herkunft unbekannt“, auch in Nebenansichten.
Fundstellen: Handbuch Teil E „Zahl bei unsicherer Schätzung“; `MESSLATTE.md` Nr. 38, 38a; Schritt 5 Fallen.

**11. Bildschirmaufnahmen des Inhabers** – vollständig.
Original im Drive (nie über iMovie verkleinert), Zerlegung in der CI mit verschlüsseltem Auftrag; an Astra nur
verschlüsselte, überdeckte Bildfolgen; ungeschwärzte Aufnahmen nie an Anbieter oder ins Repo; Zugang 2 zerlegt nichts selbst.
Fundstellen: Handbuch Teil E „Bildschirmaufnahmen des Inhabers“; Teil D; UEBERGABE Abschnitt 3.

**12. Form einer Anleitung für den Inhaber** – vollständig.
Startpunkt als Link mit Erkennungsmerkmal, je Klick genaue Stelle, Scrollen, was danach kommt, Beschriftungen DE und
EN, iPhone oder Mac, Minuten je Schritt, Erfolgskontrolle, Vorgehen bei Abweichung, keine Tastenkürzel, vollständig in der Karte. Vorrang: Verwaltung macht Claude selbst im Chrome-Profil „Apps“; Zugang 2 liefert nur Entwürfe.
Fundstellen: Handbuch Teil E „Anleitungen … vollständige Form“, „Anleitungen stehen vollständig in der Karte“, „Verwaltung macht Claude selbst“; UEBERGABE Abschnitt 3.

**13. Was der Fragebogen zeigt und was nicht** – vollständig.
Drei Teile („Nur du“, „Deine Hilfe bringt Gewinn“, „Habe ich entschieden / Schon erledigt“), je Karte Kurzgrund,
zwei Vorauswahlen, Link, Klick-Anleitung, ein Antwortfeld; nicht gezeigt: Abgeleitetes (nur als Zeile), Gelöstes, alte Fragen und Kommentare, was Claude im Profil „Apps“ selbst erledigen kann; keine nackten Chat-Karten.
Fundstellen: Handbuch Teil E „Fragen und Erledigungen“ (Absatz in der Liste), „Durchlauf: nur zeigen …“, „Entscheidungen … nie als nackte Chat-Karte“.

**14. Wohin Befunde und teure Fehler gehen** – vollständig.
In derselben Runde mit Datum, Zahlen und Quelle an den Strang „Apps zum Branchenführer optimieren“, der als einziger
einträgt (Teil D, Schritt-Fallen, Teil E); Zugang 2 über `docs/abstimmung/an-ersten-zugang.md`.
Fundstellen: Handbuch A1; `SCHLEIFE.md` „Handbuch-Regel“; `CLAUDE.md`; UEBERGABE Abschnitt 3.

**15. Welche Apps, welche zurückgestellt** – vollständig.
Tabelle „Alle Apps heute“: aktiv GainPlate (Vorrang), Wiederwert (Pilot), Zutatenklar; wartet Fundwert, Fangbuch;
pausiert Kartenwert; vorbereitet Fahrtenbuch; ausgenommen Rotstift; ruht Habgut und 19 weitere; aufgegangen Verkaufsklar,
Kaufradar, Möbelwert. „Zurückgestellt“ ist ausdrücklich kein beschlossener Status (nur Vorschlag des Gegenlesers für 8 Apps).
Fundstelle: `PORTFOLIO.md` „Alle Apps heute“. Kleiner Widerspruch: `CLAUDE.md` sagt, PORTFOLIO nenne, welche Apps „zurückgestellt“ sind.

## Prüfungen

**(a) Neue App beginnen: könnte ich, darf ich?** – vollständig.
Können: ja, Weg ist lückenlos (Handbuch Teil B/C Schritte 1–12, `NEUE_APP_HINZUFUEGEN.md` Checkliste, Variantenzeile,
Restlos-Falle in ERSTER_TAG Nr. 5). Dürfen: nein, aus zwei Gründen: Zugang 2 baut keine neuen Apps (UEBERGABE
Abschnitt 2 Weg A, Abschnitt 5 Nr. 2), und bis zur Überplanung am 7.12. gilt für alle „keine neue App“ (Handbuch
Teil E Vorrang-Tabelle „Neue Apps und Takt“, PORTFOLIO Kopf); zudem braucht Schritt 1 das Ja des Inhabers.
Unklar bliebe: was der Plan vom 7.12. erlaubt; Bauvorgabe `docs/soll/<Name>.md` (SCHLEIFE „Selbstlauf“) gegen `Apps/<Name>/SOLL.md`;
Schritt 3 verlangt Astra-Gegenlesen, das Zugang 2 nicht selbst aufrufen darf.

**(b) Modelle und Kontingent-Bremse** – teilweise.
Pflege Opus 5.5, Mengenarbeit (Suchen, Abgleichen, Übersetzen, Prüfläufe) Helfer mit Sonnet 5.5, Fable 5.2 nur kurz
für lang nachwirkende Fragen (Mehr-App-Plan, Konzept neuer App, Freigabe-Prüfung, Apple-Ablehnung); bei Aufträgen gilt
die Zeile „Modell:“. Bremse je Konto: ≥ 50 % vor Wochenmitte nur Pflichtarbeit an Prioritäts-Apps und Inhaber-Aufträge,
ab 80 % nur noch Inhaber-Aufträge (Vermerk „Inhaber“).
Fundstellen: Handbuch Teil E „Kontingent- und Modell-Regel“; UEBERGABE Abschnitt 3 Nr. 5–6; `auftraege.md`.
Lücke: Zugang 2 kann seinen Stand nicht selbst lesen (get_session: „kein Wert“, laut Bericht A-0) und kennt den
Wochenbeginn nicht; Konto 1 bzw. der Inhaber liest ab, aber kein Weg ist beschrieben, wie Zugang 2 erfährt, dass er bremsen muss.

**(c) Auftrag holen und Ergebnis melden** – vollständig.
Geplante Aufgabe alle 4 Stunden (nicht 22–7 Uhr Wien) holt `cznay1`, nimmt den offenen Auftrag mit kleinster
Reihenfolge aus `docs/abstimmung/auftraege.md` („wartet“ nicht), setzt sofort `in Arbeit (Zugang 2, Datum)` und lädt
hoch; Arbeit auf `claude/zugang2-<app>-<auftrag>`; Abliefern: Ergebnis hochladen (PR, außer der Auftrag erlaubt direkt
`cznay1`), Status `geliefert`, Bericht im Block (Gemachtes, Bau-Lauf, offene Punkte, Verbrauch); Fragen und Befunde zusätzlich in `an-ersten-zugang.md`.
Fundstellen: UEBERGABE Abschnitt 3 „Steuerung“ Nr. 1–5 und „Zweige“; `auftraege.md` Kopf; ERSTER_TAG Abschnitt 3.

**(d) Fünf Fehler am ersten Tag** – teilweise.
1. Vom alten Basis-Zweig `t4magn` starten oder Regeln aus den Sammelzweig-Kopien nehmen – gewarnt (ERSTER_TAG Nr. 1–3, UEBERGABE Abschnitt 0).
2. `cznay1` in einen App-Zweig einmischen bzw. auf dessen altem Code bauen – gewarnt (ERSTER_TAG Nr. 4).
3. Mac-Läufe verbrennen (`[fotos:<App>]`, `workflow_dispatch`, Push während Bau, `scripts/` ändern) – gewarnt (ERSTER_TAG Nr. 7, Handbuch Schritt 5 Fallen).
4. Inhaber im Chat fragen, Astra selbst aufrufen, sich selbst benoten – gewarnt (ERSTER_TAG Nr. 8–9, UEBERGABE Abschnitt 5).
5. Arbeitszweig für einen Text-Auftrag vom Sammelzweig abzweigen und dann per PR nach `cznay1` schicken (zieht Sammelzweig-Code in den Regelzweig) – **nicht gewarnt**: UEBERGABE Abschnitt 3 Nr. 3 und Aufträge A-1/A-2 nennen Zweignamen und Ziel `cznay1`, aber nicht, wovon abgezweigt wird.

## Widersprüche und veraltete Stellen

- UEBERGABE Abschnitt 0 und 8, Handbuch Vorrang-Tabelle „Basis-Zweig“: Auf dem Sammelzweig stünden `CLAUDE.md` und `NEUE_APP_HINZUFUEGEN.md` noch mit `t4magn`. Tatsächlich sind beide dort schon angeglichen (Verweis auf ERSTER_TAG, Handbuch, `hebc7k`). Die Aussage ist überholt.
- UEBERGABE Abschnitt 4 (Lesereihenfolge) nennt `docs/ERSTER_TAG.md` nicht, `CLAUDE.md` und Handbuch-Kopf sagen „zuerst ERSTER_TAG“.
- UEBERGABE Abschnitt 3 „Bau-Rechner“: Zugang 2 baut „bevorzugt auf dem MacBook“. Laut „Begriffe“ und Handbuch Teil E „Mac des Inhabers“ ist die Gerätesitzung Arbeit von Zugang 1, und ob Konto 2 den Mac erreicht, ist offen.
- `an-ersten-zugang.md`: Die Einrichtungs-Meldung (Ort der Abstimmung) trägt noch kein „erledigt“, obwohl UEBERGABE und `auftraege.md` den Ort `cznay1` inzwischen klarstellen.
- `CLAUDE.md` „zurückgestellt … PORTFOLIO“ gegenüber PORTFOLIO „Zurückgestellt ist kein beschlossener Status“.
- Handbuch Schritt 5a („neue Bausteine in den Kern“) gegenüber „Kern nicht ändern, ohne Ausnahme“: wer bei Art N den Kern tatsächlich ändert, steht nur indirekt da.

## Verbliebene Lücken (je ein Satz)

1. Kontingent-Bremse für Zugang 2: Es fehlt der Weg, auf dem Zugang 2 seinen Stand oder ein „jetzt bremsen“ von Konto 1 erfährt (Handbuch Teil E Kontingent-Regel, UEBERGABE Abschnitt 3 Nr. 6).
2. Abzweig-Basis für Text-Aufträge mit PR nach `cznay1` ist nicht festgelegt (UEBERGABE Abschnitt 3 „Steuerung“ Nr. 3, `auftraege.md` A-1/A-2).
3. Überholte Aussage, der Sammelzweig zeige noch `t4magn` (UEBERGABE Abschnitt 0 und 8, Handbuch Teil E Vorrang-Tabelle „Basis-Zweig“).
4. ERSTER_TAG fehlt in der Lesereihenfolge (UEBERGABE Abschnitt 4).
5. Bau-Rechner von Zugang 2 (MacBook) widerspricht der Gerätesitzung nur für Zugang 1 und ist offen (UEBERGABE Abschnitt 3 „Bau-Rechner“).
6. „Monatsgrenzen als Notbremse“ ohne Angabe, welche Grenzen (Handbuch Teil E „Geltende Entscheidungen“, 4.12.).
7. `docs/soll/<Name>.md` als Bauvorgabe neben `Apps/<Name>/SOLL.md` ohne Abgrenzung (SCHLEIFE „Selbstlauf“).
