# Probe-Übergabe 2 (4.12.2026): Kontrollfragen allein aus dem Repo

Prüfer: frischer Strang ohne Gedächtnis, nur `/home/user/neue-app` (ausgecheckt: `claude/project-thread-cznay1`).
Gelesen: `CLAUDE.md`, `docs/BAUHANDBUCH.md` (Fassung 0.2), `docs/UEBERGABE.md` (Entwurf 2), `docs/ERFAHRUNG.md`,
`docs/MESSLATTE.md` (Fassung 3.2, gezielt), `docs/SCHLEIFE.md`, `docs/VARIANTEN.md`, `docs/PORTFOLIO.md`,
`docs/NEUE_APP_HINZUFUEGEN.md` (Anfang), `docs/abstimmung/*`. Nichts verändert, kein Internet.

Bewertung: **V** = vollständig, **T** = teilweise (halber Punkt), **N** = nicht gefunden.

---

## Die 15 Kontrollfragen

### 1. Wo dürfen Nutzerdaten gespeichert werden, und was darf zur Auswertung übertragen werden?
Nutzerdaten (Verlauf, Profil, Fotos, Ergebnisse) nur auf dem iPhone, kein Konto. Zur Auswertung geht nur, was im
Datenblatt der App steht (`APP.md`, einzige Stelle; mit Empfänger, Zweck, Aufbewahrung); ist das ungeklärt, bleibt der
Weg aus. Ausnahmen entscheidet nur der Inhaber; „nur lokal“ gilt fürs Speichern, nicht fürs Übertragen.
- Fundstelle: `CLAUDE.md` „Regeln“; Handbuch Teil E (Liste nach „Heikle Funktionen“); `MESSLATTE.md` Nr. 17;
  `ERFAHRUNG.md` G2 „Recht und Apple-Schritte“ (A17-Satz, Werbesatz).
- Bewertung: **V**

### 2. Was darf eine neue App am Kern ändern?
Nichts. Neue Apps legen nur eigene Dateien an (`Apps/<Name>/…`, `proxy/src/recipes/<id>.ts`, `docs/<name>/…`);
Wünsche kommen in `APP.md` „Wünsche an den Kern“ und gehen gebündelt an den Kern-Strang (wöchentlich). Ausnahme Art N:
neue Bausteine nur nach Anmeldung beim Kern-Strang. Kern nie per `checkout` zurücksetzen, nur Sammelzweig einmischen.
- Fundstelle: `CLAUDE.md`; Handbuch Teil C Schritt 5 und „Art N, Schritt 5a“; `UEBERGABE.md` Abschnitt 2 und 3 (Rezepte).
- Bewertung: **V**
- Widerspruch: `NEUE_APP_HINZUFUEGEN.md` „Für parallele Arbeit“ erlaubt noch „Nur echte Fehler im Kern beheben, dann
  klein“; Handbuch Schritt 5 sagt „App-Stränge ändern den Kern nicht“.

### 3. Wie wird der Preis einer App vorausgewählt?
Nur nach Branchenpreisen: Preise des Marktführers (größter direkter Mitbewerber, gleiche Kernleistung) und seines
Umfelds im deutschen Store mit Datum sammeln, Jahr und Monat bis zu 10 % darunter. Karte nennt Marktführer, Preise,
Umfeld; weicht Astra ab, entscheidet der Inhaber. Nicht mehr „kleine Aufgabe, kleiner Preis“. Kaufart 7 Tage Test, dann
Abo (Kalorienzähler 14 Tage). Preis-Apps zeigen Preise nur als grobe Orientierung.
- Fundstelle: Handbuch Teil E „Preis-Regel“ und „Geltende Entscheidungen“; Schritt 4; Vorrang-Tabelle „Testdauer“.
- Bewertung: **V**
- Widerspruch: Autonomie-Regel zählt „Preise“ zu dem, was ein Strang selbst entscheidet; Schritt 4 „Abnahme: Preis und
  Grenze bestätigt der Inhaber“ und Preis-Regel (bei Uneinigkeit Inhaber). Unklar, ob bei Einigkeit Claude+Astra ohne
  Karte gilt. Außerdem „bis zu 10 %“ (Teil E) gegen „etwa 10 %“ (Schritt 4).

### 4. Wie hoch dürfen die KI-Kosten je zahlendem Kunden sein, und wann wird ein Modell neu getestet?
Ziel höchstens 5 % der Einnahmen im Durchschnitt der Zahler, bis 7 % geduldet, darüber neu testen oder begrenzen.
Neu getestet wird nur, wenn eine App ihre Qualitätsprüfung nicht besteht oder die Kostengrenze reißt; sonst gilt die
Modellwahl je Aufgabentyp (geschlossen 12.12.). Über 1 Cent je Foto fliegt ein Modell raus.
- Fundstelle: Handbuch Teil E „Vorrang bei Widersprüchen“, „Geltende Entscheidungen“, „KI-Kosten und Modellwahl“,
  „Schluss mit Modellvergleichen“; Schritt 7.
- Bewertung: **T**
- Widerspruch: Vorrang-Tabelle sagt „darüber [7 %] wird neu getestet“, „Schluss mit Modellvergleichen“ sagt „neu
  getestet … wenn die KI-Kosten 5 % … übersteigen“. Welche Schwelle den Test auslöst, ist nicht eindeutig. Dazu:
  Modell für „Erkennen und Einordnen“ ist noch offen (`UEBERGABE.md` Abschnitt 8).

### 5. Welche Rechtstexte bekommt eine App, und was geschieht mit heiklen Funktionen?
Nutzungsbedingungen: Apples Standard-EULA. Datenschutz und Impressum: Standard-Texte aus seriösem Generator, je App an
die echten Datenflüsse des Datenblatts angepasst, vor dem Einreichen Satz für Satz gegen den Code geprüft. Rechtstext-Abo
nur wenn nötig, kurz vor Veröffentlichung, mit Ja des Inhabers; keine Anwälte als Standard; fremde Texte nie kopieren.
Heikle Funktionen ohne Fachprüfung: im Zweifel startet die App ohne sie; `APP.md` nennt das Restrisiko.
- Fundstelle: Handbuch Teil E „Geltende Entscheidungen“, „Rechtstexte und Prüfungen ohne Anwalt“, „Heikle Funktionen
  ohne Fachprüfung“, Vorrang-Tabelle; Schritt 9; `ERFAHRUNG.md` G2.
- Bewertung: **V**
- Hinweis: Im Absatz „Rechtstexte … ohne Anwalt“ steht der überholte Satz („dürfen gebaut und wählbar sein … hinter
  einem Schalter“) noch mitten im Text, nur mit Klammer-Vermerk. Leicht falsch zu lesen.

### 6. Was entscheidet ein Strang selbst, was bleibt beim Inhaber?
Selbst: alles leicht Umkehrbare (Vorlieben, Namen, Preise, Reihenfolgen, Umfang einer ersten Fassung), mit eigener
Empfehlung plus Astra; bei Uneinigkeit die günstigere, umkehrbarere Wahl, außer der Inhaber hat sich geäußert; mit Grund
und Einspruchsfrist im Durchlauf. Beim Inhaber: Geld, Verträge, Recht, Geheimnisse, alles in seinem Namen, Einreichen,
Ausnahmen von seinen Regeln, teure dauerhafte Fehlentscheidungen. Zweiter Zugang: ohne Astra, als „Entscheidung mit
Frist“ (7 Tage) in `an-ersten-zugang.md`.
- Fundstelle: Handbuch Teil E „Autonomie-Regel“, „Verwaltung macht Claude selbst“; `UEBERGABE.md` Abschnitt 3 „Eigene
  Entscheidungen“; `ERFAHRUNG.md` G1 „Entscheidungen und Fragebogen“.
- Bewertung: **V**
- Widerspruch: siehe Frage 3 (Preise); Schritt 1 verlangt für jede Nische das Ja des Inhabers.

### 7. Wann darf eine App eingereicht werden?
Nur nach der Freigaberegel der Messlatte Fassung 3.1 Nr. 11 (mindestens 85 Punkte, alle Pflichtpunkte des Solls, kein
offener Sperrpunkt, kein Sperrfehler im Freigabetest, Mindestleistung, Rundgang und Datenblatt am selben Stand,
Vergleich mit der stärksten Alternative oder Ausnahme Nr. 12) und mit dem Ja des Inhabers je App. Takt: höchstens 1
neue App je Woche, 1 Foto-KI-App je Monat, ähnliche 3 Wochen auseinander; bei erster 4.3-Ablehnung Stopp. Vorher
Modellwahl mit Zahlen an den Inhaber.
- Fundstelle: `MESSLATTE.md` Fassung 3.1 Nr. 11, 12; Handbuch Schritt 11, Vorrang-Tabelle „Einreichen“.
- Bewertung: **V**
- Widerspruch (aufgelöst): `SCHLEIFE.md` „Reihenfolge“ Punkt 3 und „Über 85 hinaus“ sprechen noch von „ab 85 Punkten“
  als Einreich-Schwelle; ist im Handbuch als überholt markiert, in der Schleife selbst nicht.

### 8. Wer vergibt die Punktzahl?
Ein unabhängiger Prüfer-Strang, der die App nicht gebaut hat; Selbstnoten sind „vorläufig“. Für Apps des zweiten
Zugangs nur der Gegenprüfer des ersten Zugangs. Die Erlebnis-Zahl ebenfalls der Prüfer.
- Fundstelle: `SCHLEIFE.md` „Das gilt ab sofort“ Nr. 1; `MESSLATTE.md` „Punktzahl“; `UEBERGABE.md` Abschnitt 5 Nr. 3;
  `ERFAHRUNG.md` G5 (28.11., Selbstnoten 18 bis 28 Punkte zu hoch).
- Bewertung: **V**
- Hinweis: `SCHLEIFE.md` „Selbstlauf“ sagt „bewertet sich selbst streng“ – ist nur als vorläufig zu lesen.

### 9. Wie unterscheidet sich jede App von den anderen, damit Apple sie nicht als Serie ablehnt?
Eigener echter Nutzen (Zielgruppe, Aufgabe, Ergebnis), eigene Ansichten für Ergebnis, Start und Fortschritt, feste
Aufbau-Zeile in `VARIANTEN.md` (Menü, Einstieg, Bezahlseite, Analyse, Schrift …; Welle 2: mindestens 7 von 15
Einstellungen verschieden), eigene Farbe, eigene Texte. Übertragen wird das „Was“, nie das „Wie“. Hauptbildschirm folgt
der Aufgabe; Ähnlichkeit wird gemessen (Bilder unter 90 %, Sätze unter 15 %).
- Fundstelle: `VARIANTEN.md` „Feste Zuteilung“, „Was jede App selbst gestalten muss“; `MESSLATTE.md` Nr. 28;
  `SCHLEIFE.md` „Übertragen, aber nicht gleichmachen“, Kennzahlen; Handbuch Teil B (Art U), Vorrang „Design-Voreinstellung“.
- Bewertung: **T**
- Lücken: `VARIANTEN.md` nutzt alte Namen (Physique, Sammelkarten-Wert, Haustier-Gesundheit, Handwerker-Kosten,
  Inserat-Generator) ohne Zuordnung zu Formwerk, Kartenwert, Pfotencheck, Handfest, Verkaufsklar. Neue Apps (z. B.
  Fahrtenbuch) haben keine Zeile, und es fehlt ein Satz, wie eine neue Zeile vergeben wird (wer, Mindestabstand für
  Welle 1). Spurenfrei hat noch `planThenPaywall`, obwohl Welle 2 das ersetzt. `calm` fehlt in der Tabelle „Was man
  einstellen kann“. Offener Punkt steht schon in `UEBERGABE.md` Abschnitt 8.
- Widerspruch: Handbuch Schritt 6 „Systemschrift, `surface: .filled` für alle“ gegen `VARIANTEN.md` Schrift/Karten je
  App; die Vorrang-Tabelle löst es zugunsten `VARIANTEN.md`, Schritt 6 selbst ist nicht angepasst.

### 10. Wie wird eine Zahl am Ergebnis gezeigt, wenn die Schätzung unsicher ist?
Kalorien (GainPlate): eine gerundete Zahl mit „ca.“ und sichtbarem Hinweis, keine Spanne, keine Sicherheitsstufe;
Summen mit Schätzanteil tragen „ca.“; Menge berichtigbar. Preise: grobe Spanne als „Orientierung“ plus Link zu echten
Verkäufen, nur vom Nutzer gesetzte Preise zählen in Summen. Sonst (Messlatte Nr. 38): Worte, grobe Klasse oder ehrlich
breite Spanne mit „etwa“ und Herkunft; ohne Quelle „Herkunft unbekannt“; auch in Nebenansichten (Fangbuch-Falle).
- Fundstelle: Handbuch Teil D Zeile 2.12. „Spanne gegen eine Zahl mit ‚ca.‘“; Schritt 4 (Preis-Apps), Schritt 5
  („Herkunft unbekannt“, Falle Nebenansichten); `MESSLATTE.md` Nr. 38, 38a.
- Bewertung: **T**
- Widerspruch: Teil D verallgemeinert „eine Zahl mit ‚ca.‘“ auf „Schätz-Apps“, Messlatte Nr. 38a gilt ausdrücklich nur
  für GainPlate, Nr. 38 verlangt sonst Worte/Klasse/Spanne. Nach der Vorrang-Regel (Messlatte vor Handbuch) gilt für
  andere Apps Nr. 38 – das steht aber nirgends ausdrücklich. In Teil E (laut Kontrollfrage Fundort) steht nichts dazu.

### 11. Wie gehen Bildschirmaufnahmen des Inhabers in die Auswertung, und was ist dabei verboten?
Original-Aufnahme in den Drive-Ordner (Freigabe „Jeder mit dem Link“), dann über `qa/video/auftrag.enc` in der CI
zerlegen (dichte Bildfolgen, Privates überdecken, neu verschlüsseln). Verboten: iMovie oder sonstiges Verkleinern;
fremde Bildschirmfotos offen im Repo oder an neue Anbieter. Der zweite Zugang zerlegt nichts selbst, er bekommt die
fertige Auswertung unter `docs/branche/`.
- Fundstelle: Handbuch Teil E „Befunde und Regeln vom 4.12.2026“ (nicht Teil D, wie die Kontrollfrage sagt);
  Schritt 2; `ERFAHRUNG.md` G3 „Astra liest kein Video“, G5 (4.12. iMovie); `UEBERGABE.md` Abschnitt 3.
- Bewertung: **T**
- Widerspruch: Schritt 2 sagt „An Modell-Anbieter gehen nur öffentliche Videos, nie Aufnahmen des Inhabers“;
  `ERFAHRUNG.md` G3 beschreibt, dass Bildfolgen aus seinen Aufnahmen an Astra (OpenAI) gingen und daraus B-1 bis B-10
  entstanden; Schritt 10 und `ERFAHRUNG.md` G1 sprechen von „Google-Auswertung“ vor dem Filmen. Was genau verboten ist
  (Aufnahme als Video? Bildfolge nach Überdecken erlaubt?), ist unklar. Der Drive-Ordner ist nicht verlinkt.

### 12. Wie sieht eine Anleitung für den Inhaber aus?
Zuerst prüfen, ob Claude es selbst im Chrome-Profil „Apps“ erledigen kann. Wenn nicht: vollständig in der Karte
(kein Verweis auf andere Dokumente), Startpunkt als direkter Link mit Erkennungszeichen, je Klick die Stelle auf dem
Bildschirm (Leiste, Farbe, Form, Nachbarn), Scrollen ansagen, was danach zu sehen ist, Beschriftungen wörtlich DE und
EN, iPhone oder Mac nennen, Minuten je Schritt, Erfolgskontrolle „Geschafft, wenn …“, Rückfall „Bildschirmfoto
schicken“; nicht raten; Schlüssel trägt nur er ein; Schlüsselnamen vorher gegen die Workflow-Datei prüfen.
- Fundstelle: Handbuch Teil E „Befunde und Regeln vom 4.12.“ (vollständige Form), „Anleitungen stehen vollständig in
  der Karte selbst“, „Verwaltung macht Claude selbst“; Schritt 5 (Falle Geheimnis-Name); `ERFAHRUNG.md` G1 „Anleitungen“.
- Bewertung: **V**
- Hinweis: `ERFAHRUNG.md` G1 nennt zusätzlich „ein Schritt pro Nachricht im Chat“; „beide gelten je nach Ort“ – wann
  welcher Ort, bleibt offen.

### 13. Was zeigt der Fragebogen dem Inhaber und was nicht?
Zeigt: nur, was er selbst tun oder entscheiden muss, in drei Teilen („nur du“, „deine Hilfe bringt Gewinn“, „habe ich
entschieden“ mit Grund und Frist); je Karte Klartext ohne Fachwörter, warum jetzt, Vor-/Nachteile, zwei Vorauswahlen
(Claude und Astra), Link, Klick-Anleitung, „nebenbei“ oder „braucht Zeit“, „Hält den Plan auf“ nur bei echtem
Termin, genau ein Antwortfeld (Text, Diktat, Bildschirmfoto); Geld ohne Vorauswahl; Erledigungen mit „Noch offen,
bleibt stehen“; Anmelde-Runde höchstens wöchentlich; vollständige Aufgabenliste mit späteren Terminen. Zeigt nicht:
Gelöstes, alte Fragen und Kommentare, Abgeleitetes (nur als Zeile „Schon erledigt“), Hilfe-Bereich oder „Ich brauche
Hilfe“, was Claude selbst erledigen kann, nackte Chat-Karten.
- Fundstelle: Handbuch Teil E (Liste „Fragen und Erledigungen …“, „Entscheidungen an den Inhaber nie als nackte
  Chat-Karte“, „Durchlauf: nur zeigen …“, „Verwaltung macht Claude selbst“); Stand-Tabelle (drei Teile);
  `ERFAHRUNG.md` G1.
- Bewertung: **V**
- Hinweis: Die drei Teile stehen nur in der Stand-Tabelle, nicht im Regeltext von Teil E.

### 14. Wohin meldet ein Strang einen Befund oder einen teuren Fehler?
In derselben Runde an den führenden Strang „Apps zum Branchenführer optimieren“ (einziger Schreiber), mit Datum,
Zahlen, Quelle; er trägt Befunde ins Register (Teil D), Fallen in den Schritt (Teil C), Regeln in Teil E; ohne Quelle
nur „vorläufig“. Zweiter Zugang: Eintrag in `docs/abstimmung/an-ersten-zugang.md`.
- Fundstelle: Handbuch Teil A1; `SCHLEIFE.md` „Handbuch-Regel“; `CLAUDE.md`; `UEBERGABE.md` Abschnitt 3;
  `ERFAHRUNG.md` „Verweise“ (Sitzungs-Kennung des Strangs).
- Bewertung: **V**

### 15. Welche Apps gibt es, und welche ist zurückgestellt?
Laut Portfolio: 27 Apps (nach Zusammenlegung), aktiv seit 3.12. GainPlate, Wiederwert, Zutatenklar; alle übrigen ruhen;
Rotstift ausgenommen (Rechtsfrage Kinderarbeiten). Die Liste „zurückstellen“ (Grünteller, Restlos, Formwerk,
Pfotencheck, Haltungscheck, Entdeckerfuchs, Leichtraum, Lächelcheck) ist nur Vorschlag des Gegenlesers.
- Fundstelle: `PORTFOLIO.md` „Stand der Arbeit (3.12.)“, „Urteil des Gegenlesers“; `ERFAHRUNG.md` G4 „Portfolio und
  Familien“, „Weitere Apps“.
- Bewertung: **T**
- Lücken und Widersprüche: Kopf „Stand 2026-11-28“; keine einfache Liste mit Status und Spalte „Zugang“ (steht als
  offen in `UEBERGABE.md` Abschnitt 8). Fundwert und Fangbuch sind laut `ERFAHRUNG.md` seit 4.12. aktiv, fehlen im
  Portfolio-Abschnitt; Fahrtenbuch (Art N, im Handbuch mehrfach) steht gar nicht im Portfolio. Rangliste 4.12. 13:50
  („9 Plan oder fertig, 5 Funktion, 4 Backup, 9 raus“) nennt nicht, welche. Pilot: Portfolio sagt Wiederwert,
  `ERFAHRUNG.md` G4 überschreibt GainPlate mit „Pilot“. „Zurückgestellt“ als beschlossener Status ist nirgends belegt.

---

## Drei praktische Prüfungen

### (a) Könnte ich allein mit dem Repo eine neue App beginnen?
Im Wesentlichen ja: Art bestimmen (Teil B), Schritte 1 bis 12 (Teil C), Soll nach `SOLL_VORLAGE.md`, Technik nach
`NEUE_APP_HINZUFUEGEN.md` Checkliste, Zweig vom Sammelzweig `hebc7k`.
- Bewertung: **T**
- Unklar: (1) `NEUE_APP_HINZUFUEGEN.md` nennt noch Basis `t4magn`, Abo-ID `weekly` (Wochenabo ist abgeschafft) und
  `git pull --rebase` (laut `ERFAHRUNG.md` G3 Konflikte, stattdessen `fetch` + `merge`). (2) Welche Variante-Zeile eine
  neue App bekommt (siehe Frage 9). (3) Ob der zweite Zugang überhaupt neue Apps baut: `UEBERGABE.md` Abschnitt 2 Weg A
  sagt, er verbessert nur fertige Apps; Abschnitt 5 Nr. 2 sagt, er „baut zuerst eine einzige App“ als Pilot.
  (4) Welche App als nächste dran ist (Portfolio veraltet). (5) `scripts/aktive_apps.txt` enthält nur „GainPlate“ mit
  Kommentar „Pause des Inhabers 30.11.“; ob eine neue App sich dort eintragen darf, und wer (Anforderungs-Strang laut
  Portfolio) – fürs Repo unklar. (6) Konkurrenz-Erfassung liegt bisher unter `/mnt/project-files/…` (für Zugang 2
  unlesbar), Ziel `docs/branche/` ist erst Regel.

### (b) Welche Modelle für welche Arbeit, und wann bremse ich wegen Kontingent?
Laufende Pflege Opus 5.5; Mengenarbeit (Suchen, Abgleichen, Übertragen, Übersetzen, Prüfläufe) an Helfer mit
Sonnet 5.5; Fable 5.2 nur als kurzer eigener Strang für lange nachwirkende Fragen (großer Mehr-App-Plan, Konzept
neuer App, Freigabe vor Einreichen, Apple-Ablehnung), danach zurück auf Opus. Gegenlesen: Astra, aber der zweite
Zugang ruft es nicht selbst auf. App-KI: Terra für „Menge schätzen“, in der Testphase `gpt-5.4-mini`, „Erkennen und
Einordnen“ ab 12.12. Bremse je Konto: Wochenkontingent vor Wochenmitte ≥ 50 % → nur Pflichtarbeit an Prioritäts-Apps
und vom Inhaber Angestoßenes; ab 80 % nur Angestoßenes.
- Fundstelle: Handbuch Teil E „Kontingent- und Modell-Regel“, „Schluss mit Modellvergleichen“; `UEBERGABE.md`
  Abschnitt 3 (Kontingent-Bremse, get_session), Begriffe (Astra, Terra); `ERFAHRUNG.md` G3.
- Bewertung: **T**
- Unklar: Handbuch sagt, den Stand kann nur der Inhaber ablesen; `UEBERGABE.md` verlangt, der zweite Zugang schreibe
  „seinen Stand aus get_session“ in jeden Bericht. Wann die Woche beginnt („Wochenmitte“, „Erneuerung“), steht nicht da.
  „Prioritäts-Apps“ verweist auf das veraltete Portfolio. Auftrag A-2026-12-04-0 setzt Fable für eine Handbuch-Prüfung
  ein, was nicht in der Fable-Liste steht (Ausnahme durch Auftrag – vertretbar, aber nicht als Regel beschrieben).

### (c) Wie bekomme ich als zweiter Zugang einen Auftrag, und wohin melde ich das Ergebnis?
Geplante Aufgabe alle 4 Stunden (nicht 22 bis 7 Uhr Wien) holt `docs/abstimmung/auftraege.md` vom Zweig `cznay1`,
nimmt den offenen Auftrag mit der kleinsten Reihenfolge, setzt „in Arbeit (Zugang 2, Datum)“ und lädt sofort hoch.
Arbeit auf `claude/zugang2-<app>-<auftrag>`; Ablieferung: Ergebnis hochladen (in Dateien des ersten Zugangs per Pull
Request), Status „geliefert“, Bericht unten im Block (was, Bau-Lauf, offen, Verbrauch). Fragen und Befunde zusätzlich
in `an-ersten-zugang.md`. Status „wartet“ nicht abholen.
- Fundstelle: `UEBERGABE.md` Abschnitt 3 „Steuerung des zweiten Zugangs“; `docs/abstimmung/auftraege.md` Kopf.
- Bewertung: **V**
- Widerspruch: `UEBERGABE.md` Abschnitt 3 „Zweige“ sagt, der zweite Zugang schreibt in Dateien des ersten nur per Pull
  Request, Ausnahme nur `an-ersten-zugang.md` – `auftraege.md` (Status, Bericht) und Auftrag A-0 („direkt auf cznay1
  hochladen“) sind weitere Ausnahmen, die dort nicht stehen. Weg B legt die Aufgabenliste auf den Sammelzweig, die
  Abstimmung liegt auf `cznay1`.

---

## Weitere Widersprüche zwischen Dateien (nicht an eine Frage gebunden)

1. `CLAUDE.md`: Proxy-Anbieter „openai | anthropic“; `ERFAHRUNG.md` G3: „openai, anthropic, google“.
2. Lesereihenfolge: Handbuch A3 nennt `ERFAHRUNG.md` nicht in der Liste (nur A5), `UEBERGABE.md` Abschnitt 4 schiebt
   es nach Punkt 3 ein; Nummerierung A3, A5, A4 im Handbuch durcheinander.
3. Kontrollfragen-Fundorte in `UEBERGABE.md` Abschnitt 7 stimmen teils nicht: Frage 11 steht in Teil E, nicht D;
   Frage 10 steht nicht in Teil E; Frage 2 steht nicht nur in `CLAUDE.md`.
4. Laufzeit gezielter Foto-Läufe: Handbuch Teil D „15 bis 17 Minuten“, `ERFAHRUNG.md` G3 „10 bis 12 Minuten“ (dort selbst
   vermerkt).
5. `SCHLEIFE.md` „Zuständigkeiten (Stand 28.11.)“ und „Selbstlauf alle zwei Stunden“ gegen `ERFAHRUNG.md` Verweise
   (Schleifen-Takt 7:21 und 13:21 Wien); `SCHLEIFE.md` nicht als überholt markiert.
6. `SCHLEIFE.md` „Zweite KI“: 50 € „für alle OpenAI-Zwecke“ und `docs/qualitaet/kosten.md`; Handbuch: Buch in
   `docs/RUNDEN.md`. Zwei Kostenbücher.

---

## Gesamtzahl

| Nr. | Bewertung | Punkte |
|---|---|---|
| 1 | V | 1 |
| 2 | V | 1 |
| 3 | V | 1 |
| 4 | T | 0,5 |
| 5 | V | 1 |
| 6 | V | 1 |
| 7 | V | 1 |
| 8 | V | 1 |
| 9 | T | 0,5 |
| 10 | T | 0,5 |
| 11 | T | 0,5 |
| 12 | V | 1 |
| 13 | V | 1 |
| 14 | V | 1 |
| 15 | T | 0,5 |
| (a) | T | 0,5 |
| (b) | T | 0,5 |
| (c) | V | 1 |
| **Summe** | 11 V, 7 T, 0 N | **14,5 von 18 = 81 %** |

Nur die 15 Kontrollfragen: 12,5 von 15 = 83 % (Probe 1: 10 voll, 5 teilweise = 83 % nach derselben Rechnung, aber jetzt
mit mehr vollständigen Kernregeln; die Restlücken liegen fast nur noch in Widersprüchen und veralteten Nebendateien).
Die Freigabe „100 %“ aus `UEBERGABE.md` Abschnitt 5 Nr. 1 ist damit nicht erreicht.

## Die 5 wichtigsten Lücken und wohin der fehlende Satz gehört

1. **Portfolio veraltet (Frage 15, a, b).** `docs/PORTFOLIO.md` ganz oben eine Tabelle „Alle Apps heute“: App, Status
   (aktiv / ruht / zurückgestellt / ausgenommen / raus / Funktion), Datum des Beschlusses, Zugang, Pilot ja/nein. Dabei
   Fundwert, Fangbuch, Fahrtenbuch aufnehmen, Pilot eindeutig setzen (Wiederwert oder GainPlate) und `ERFAHRUNG.md` G4
   angleichen; Kopf-Datum erneuern.
2. **Schwelle für neuen Modelltest (Frage 4).** In Handbuch Teil E „Schluss mit Modellvergleichen“ „5 %“ durch
   „7 % (Duldungsgrenze laut Vorrang-Tabelle)“ ersetzen oder umgekehrt die Tabelle angleichen; ein Satz, welche Zahl
   den Test auslöst.
3. **Bildschirmaufnahmen an Modell-Anbieter (Frage 11).** Handbuch Schritt 2 und Teil E „Befunde 4.12.“ in einem Satz
   abgleichen: Was darf an Astra/Google (überdeckte Bildfolgen ja/nein), was nie (Rohvideo, Privates). Drive-Ordner und
   Ablauf `qa/video/` mit Datei-Verweis nennen; die Regel nach Teil D/E verschieben, wo die Kontrollfrage sie sucht.
4. **Unsichere Zahl außerhalb Kalorien und Preise (Frage 10).** In Handbuch Teil D die Zeile 2.12. auf „GainPlate
   (Kalorien)“ einschränken und in Teil E eine Regel: „Kalorien: eine Zahl mit ca. (38a); Preise: Orientierungs-Spanne
   plus echte Verkäufe; alles andere: Worte, Klasse oder gemessene Spanne mit Herkunft (Nr. 38)“.
5. **Veraltete Bauanleitung und Varianten (Frage 9, a).** `docs/NEUE_APP_HINZUFUEGEN.md`: Basis `hebc7k` statt
   `t4magn`, Abo-IDs ohne `weekly`, `fetch` + `merge` statt `pull --rebase`, Kern-Ausnahme streichen. `docs/VARIANTEN.md`:
   alte Namen auf heutige umstellen, Zeilen für Fahrtenbuch u. a., ein Satz „Neue App: freie Kombination mit mindestens
   7 von 15 Unterschieden zu jeder Zeile, vom führenden Strang eingetragen“. Zusätzlich in `UEBERGABE.md` Abschnitt 2
   klären, ob der zweite Zugang neue Apps baut (Weg A) oder zuerst eine Pilot-App (Abschnitt 5 Nr. 2).
