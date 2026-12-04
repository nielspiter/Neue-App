# Übergabe an einen zweiten Zugang

Auftrag des Inhabers (4.12.2026): Wenn ein zweites Abo dazukommt, muss es die gesammelte Erfahrung reibungslos und so
gut wie ohne Qualitätsverlust übernehmen. Diese Seite ist der Einstieg dafür. Geführt wird sie vom Strang, der auch
`docs/BAUHANDBUCH.md` führt (ein Schreiber).

Stand: Entwurf 3 vom 4.12.2026, nach Probe-Übergabe 2. Der zweite Zugang ist seit 4.12. eingerichtet
(`docs/abstimmung/an-ersten-zugang.md`); an einer echten App-Übergabe ist noch nichts gemessen.

## 0 Wo steht was (zuerst lesen)

Das Repo hat keinen gepflegten Hauptzweig. Der Standard-Zweig zeigt einen alten Stand vom 27.11.2026 und ist nicht
maßgeblich. Es gilt:

| Was | Zweig |
|---|---|
| Regelwerke (diese Seite, Handbuch, Messlatte, Schleife, Portfolio, Lehren, Runden) | `claude/project-thread-cznay1` |
| Kern und alle Apps, gesammelt | `claude/project-thread-hebc7k` (Sammelzweig) |
| Start einer neuen App | eigener Zweig vom Sammelzweig; vor jedem Bau-Lauf den Sammelzweig einmischen, nie zurücksetzen |
| Regeln holen | vor jeder Runde nur lesen, nicht einmischen: `git fetch origin claude/project-thread-cznay1` und dann `git show FETCH_HEAD:docs/BAUHANDBUCH.md` (ebenso die anderen Regelwerke). Der Code auf `cznay1` ist alt und darf nicht in App-Zweige gelangen |

Die frühere Angabe „Basis-Zweig `t4magn`“ ist überholt; `CLAUDE.md` und `docs/NEUE_APP_HINZUFUEGEN.md` nennen seit 4.12.
den Sammelzweig `hebc7k`. Offen (Abschnitt 8): einen Hauptzweig anlegen und
als Standard setzen, damit ein frischer Zugang ohne diese Tabelle richtig landet.

## 1 Was getrennt ist und was geteilt wird

Ein zweiter Zugang ist ein eigenes Projekt mit eigenem Gedächtnis, eigenen Strängen und eigenem Kontingent. Er sieht
weder die Chats noch das Gedächtnis noch die Projekt-Dateien des ersten Zugangs.

Geteilt wird nur dieses Repo. Deshalb gilt:

- **Alles, was eine App braucht, steht im Repo.** Das Gedächtnis ist Abkürzung, nie einzige Quelle (Handbuch A3).
- **Jede Regel des Inhabers für mehr als eine App steht im Handbuch Teil E**, Tabelle „Geltende Entscheidungen“.
- **Was nicht ins öffentliche Repo darf** (Persönliches, Kontodaten, Schlüssel), steht nie hier. Der Inhaber gibt dem
  zweiten Zugang die nötigen Vorgaben über die Projekt-Anweisungen (Abschnitt 6).

## 2 Arbeitsteilung

| | Erster Zugang | Zweiter Zugang |
|---|---|---|
| Kern `Packages/PhotoCore`, `proxy/` (außer dem Rezept der eigenen App, siehe Abschnitt 3), CI | führt und ändert | ändert nichts, meldet Wünsche |
| Handbuch, Messlatte, Schleife, Portfolio, Lehren | schreibt | liest, meldet Befunde |
| Fragebogen und Plan für den Inhaber | führt | liefert Fragen als Datei zu |
| Apps (Weg A, Regelfall) | baut neue Apps bis zur Test-Fassung | verbessert fertige Apps: Branchenvergleich, Nachbessern, Updates; laut `docs/PORTFOLIO.md`, Spalte „Zugang“ |
| Freigabe-Prüfung (Gegenprüfer, zweites Modell) | führt aus, auch für Apps des zweiten Zugangs | bereitet vor |
| Einreichen, Konten, Geld | nur mit Ja des Inhabers | nur mit Ja des Inhabers |

Grund für Weg A (Inhaber 4.12.2026 17:01 UTC): Eine App gehört zu jedem Zeitpunkt genau einem Zugang. So gibt es
keine zwei Schreiber an derselben Datei, und die Prüfung bleibt an einer Stelle, damit dieselbe Messlatte gilt. Mit
der Test-Fassung wechselt eine App vom ersten zum zweiten Zugang; der Wechsel steht in der Spalte „Zugang“ der
Tabelle „Alle Apps heute“ in `docs/PORTFOLIO.md`. Der zweite Zugang baut also keine neuen Apps; er verbessert fertige.

### Weg B: beide Zugänge an derselben großen App (Inhaber 4.12.2026 17:01 UTC)

Nur für große Apps mit vielen unabhängigen Paketen (zum Beispiel GainPlate). Der erste Zugang entscheidet, wann Weg B
gilt, und trägt es in `docs/PORTFOLIO.md` ein.

1. **Gemeinsame Aufgabenliste im Code:** `Apps/<Name>/AUFGABEN.md` liegt beim Code der App auf dem Sammelzweig (anders
   als die Abstimmung, die auf `cznay1` liegt), eine Zeile je Paket:
   `- [ ] P3 Wochenbilanz | frei` oder `| belegt: Zugang 2, seit 2026-12-08`. Ein Paket wird belegt, indem genau diese
   Zeile auf dem Sammelzweig geändert und hochgeladen wird; wer zuerst hochlädt, hat es. Ein belegtes Paket fasst der
   andere Zugang nicht an.
2. **Pakete schneiden:** Pakete berühren möglichst verschiedene Dateien. Gemeinsame Dateien der App
   (`Sources/Recipe.swift`, Texte, `project.yml`) ändert nur der erste Zugang; der zweite meldet Bedarf in
   `docs/abstimmung/an-ersten-zugang.md`. Der Kern bleibt beim ersten Zugang.
3. **Eigene Arbeitskopie je Zugang:** jeder auf seinem eigenen Zweig je Paket
   (`claude/<zugang>-<app>-<paket>`), nie direkt auf dem Sammelzweig.
4. **Zusammenführen:** Der erste Zugang führt fertige Pakete in den Sammelzweig, eines nach dem anderen, und lässt
   danach den Bau laufen. Bei einem Konflikt entscheidet der erste Zugang.
5. **Gemeinsam prüfen:** gebündelt nach Handbuch Teil E „Prüfschleifen bündeln“; die Endprüfung vor der
   Test-Fassung macht der Prüfer-Strang des ersten Zugangs für die ganze App.
6. **Erledigt:** `- [x] P3 … | fertig, zusammengeführt 2026-12-10`. Ein Paket, das länger als 3 Tage belegt ist ohne
   Hochladen, gilt als frei, nachdem der andere Zugang in `docs/abstimmung/` nachgefragt hat.

## 3 Absprache nur über Dateien

Die beiden Zugänge können sich nicht schreiben. Die Absprache läuft über den Ordner `docs/abstimmung/`:

- `docs/abstimmung/an-ersten-zugang.md`: Der zweite Zugang hängt unten an (Datum, App, Art: Befund, Kern-Wunsch, Frage
  an den Inhaber, Fertigmeldung). Der erste Zugang liest die Datei in jeder Schleifen-Runde und schreibt „erledigt“ mit
  Datum und Verweis dahinter.
- `docs/abstimmung/an-zweiten-zugang.md`: umgekehrt. Hier stehen neue Regeln des Inhabers, Kern-Änderungen, die Apps
  betreffen, und Rückgaben aus der Prüfung.
- Einträge werden nur angehängt, nie umgeschrieben. Jeder Eintrag hat eine Zeile „Was sich dadurch ändert“.

Zweige: Der zweite Zugang arbeitet auf eigenen Zweigen und mischt den Kern-Sammelzweig nur ein (nie zurücksetzen, siehe
`docs/SAMMELZWEIG_NEU.md`). In die Dateien des ersten Zugangs schreibt er nur über einen Pull Request, den der erste
Zugang einmischt. Ausnahmen, die er direkt auf `claude/project-thread-cznay1` schreibt und hochlädt:
`docs/abstimmung/an-ersten-zugang.md` (anhängen) und in `docs/abstimmung/auftraege.md` nur Status und Bericht seines
Auftrags. Eine Ergebnis-Datei direkt auf `cznay1` nur, wenn der Auftrag das ausdrücklich sagt (Beispiel A-2026-12-04-0).

### Eigene Entscheidungen, zweites Modell, Rezepte, Warten

- **Eigene Entscheidungen** (leicht Umkehrbares an der eigenen App) trifft der zweite Zugang selbst, ohne Gegenstimme des zweiten Modells (die Gegenstimme holt der erste Zugang beim wöchentlichen Abgleich nach), und hängt sie als
  Art „Entscheidung mit Frist“ an `an-ersten-zugang.md` an (Grund, Einspruch bis Datum, sieben Tage). Der erste
  Zugang zeigt sie dem Inhaber gesammelt.
- **Zweites Modell (Gegenlesen):** Der zweite Zugang ruft es nicht selbst auf. Er hängt eine Bitte an; der erste
  Zugang bündelt die Anfragen, weil das Konto einen gemeinsamen Deckel von 50 € im Monat hat.
- **KI-Rezepte:** Die Datei `proxy/src/recipes/<id>.ts` gehört zur App und darf vom zweiten Zugang angelegt werden.
  Alles andere unter `proxy/` und die Veröffentlichung des Proxys bleiben beim ersten Zugang.
- **Entscheidungen des Inhabers** nie als Karte im Chat. Immer als Datei-Eintrag an den ersten Zugang, mit Klartext, Grund, Vor- und Nachteilen und Empfehlung (Form: Handbuch Teil E).
- **Fragen an den Inhaber** brauchen über den Fragebogen ein bis drei Tage. Bis zur Antwort arbeitet der zweite
  Zugang mit der eigenen, umkehrbaren Empfehlung weiter. Bei Geld, Recht und Einreichen wartet nur dieser eine Schritt.
- **Bau-Rechner (Inhaber 4.12.2026 17:07 UTC):** Der erste Zugang baut auf den Mac-Rechnern von GitHub. Der zweite
  Zugang baut bevorzugt auf dem MacBook des Inhabers, wenn es an ist, und weicht sonst auf GitHub aus. GitHub lässt
  höchstens 5 Macs gleichzeitig laufen: Bauläufe bündeln, nur Geändertes bauen, höchstens zwei Läufe gleichzeitig je
  Zugang; bei Stau hat die App Vorrang, die näher an der Freigabe ist. Häufen sich Warteschlangen, bekommt der
  Inhaber eine Fragebogen-Karte zum Mac mini. Offen: ob das zweite Konto das MacBook erreicht, während die
  Claude-App dort mit Konto 1 angemeldet ist; wird bei der Einrichtung geprüft.
- **Bildschirmaufnahmen und Konkurrenz-Erfassung:** Der zweite Zugang zerlegt keine Videos selbst. Er bekommt die
  fertige Auswertung als Datei unter `docs/branche/` (kein Bildmaterial fremder Apps offen im Repo).
- **Anleitungen für den Inhaber** schreibt der zweite Zugang nicht direkt. Er liefert den Entwurf als Datei; die Form
  steht im Handbuch Teil E.

### Steuerung des zweiten Zugangs durch den ersten (Inhaber 4.12.2026 17:03 UTC)

Der erste Zugang (Hauptabo) steuert den zweiten indirekt über eine Steuerdatei. Die Zugänge sprechen nie direkt
miteinander.

1. **Steuerdatei** `docs/abstimmung/auftraege.md` auf `claude/project-thread-cznay1` (wie der ganze Ordner
   `docs/abstimmung/`; Klarstellung 4.12., vorher stand hier „Sammelzweig“). Nur der erste Zugang schreibt neue Aufträge.
   Je Auftrag ein Block:
   ```
   ## A-2026-12-08-1 | Wiederwert | offen
   Aufgabe: Bezahlseite an Messlatte 3.1 Nr. 4 angleichen
   Reihenfolge: 1 (kleinste Zahl zuerst)
   Fertig, wenn: Bau grün, Bildschirmfotos DE und EN, Bericht angehängt
   Modell: Opus 5.5
   ```
2. **Abholen:** Im zweiten Konto läuft eine geplante Aufgabe alle 4 Stunden (nicht nachts 22 bis 7 Uhr Wien). Sie
   holt `cznay1`, nimmt den offenen Auftrag mit der kleinsten Reihenfolge, setzt ihn auf
   `in Arbeit (Zugang 2, Datum)` und lädt das sofort hoch. Gibt es keinen offenen Auftrag, endet die Runde ohne
   Arbeit (spart Kontingent).
3. **Abarbeiten:** auf eigenem Zweig `claude/zugang2-<app>-<auftrag>`, nach Handbuch und dieser Seite.
4. **Abliefern:** Ergebnis hochladen, Status auf `geliefert` setzen und unten im Block den Bericht anhängen (was
   gemacht, Bau-Lauf, offene Punkte, Verbrauch geschätzt). Fragen an den Inhaber oder Befunde zusätzlich in
   `an-ersten-zugang.md`.
5. **Prüfen und Zusammenführen:** Der erste Zugang liest die Steuerdatei in seiner täglichen Runde, prüft
   (gebündelt, Handbuch Teil E), führt zusammen, setzt `erledigt` oder `zurück: Grund` und plant die nächsten
   Aufträge. Höchstens 5 offene Aufträge gleichzeitig, damit der zweite Zugang nie Veraltetes abarbeitet.
6. **Kontingent-Bremse** (Handbuch Teil E, Kontingent-Regel) gilt für jedes Konto getrennt. Konto 1 liest seinen
   Stand selbst im Chrome-Profil „Apps“ ab; der zweite Zugang schreibt seinen Stand aus get_session in jeden Bericht.

### Einmalige Einrichtung des zweiten Kontos durch den Inhaber (etwa 20 Minuten)

Der Inhaber muss nur das Konto anlegen und dem neuen Projekt den Bauplan geben; die geplante Aufgabe legt der zweite
Zugang beim ersten Start selbst an. Die genaue Klick-Anleitung mit Links und Bildschirmstellen liefert der erste Zugang
im Fragebogen, sobald der Inhaber das zweite Abo bucht (die Oberfläche ändert sich; vorher nachsehen, nicht raten).
Schritte:
1. Zweites Claude-Konto mit eigener E-Mail anlegen und das Abo buchen (Geld: sein Schritt).
2. Im zweiten Konto GitHub verbinden und das Projekt „Neue-App“ freigeben.
3. Neues Projekt anlegen, den Bauplan `nielspiter/Neue-App` hinzufügen, den Text aus Abschnitt 6 (liefert der erste
   Zugang fertig) in die Projekt-Anweisungen einfügen.
4. Erste Nachricht: „Lies docs/UEBERGABE.md und richte dich ein.“ Der zweite Zugang legt dann die geplante Aufgabe
   aus Schritt 2 oben selbst an und meldet sich in `an-ersten-zugang.md`.
5. Geschafft, wenn dort ein Eintrag „Zugang 2 eingerichtet“ steht; das prüft der erste Zugang.

## Begriffe

| Begriff | Bedeutung |
|---|---|
| Strang | ein Arbeitsfaden im Projekt mit eigener Aufgabe; alle unten genannten gehören zum ersten Zugang |
| Führender Strang, Schleifen-Strang, Fragebogen-Strang, „Apps zum Branchenführer optimieren“ | derselbe Strang: führt Handbuch, Messlatte, Fragebogen, Kostenbuch |
| Kern-Strang | ändert `Packages/PhotoCore` |
| Test-Strang, Anforderungs-Strang | bauen und starten Mess-Läufe mit Testfotos |
| Prüfer, Gegenprüfer | Strang, der eine App bewertet, die er nicht gebaut hat |
| Plan-Strang | führt den Zeitplan des Inhabers |
| Astra | das zweite Modell zum Gegenlesen (`gpt-6.2-astra`, über `docs/qualitaet/gegenlesen/anfrage.txt`) |
| Terra | `gpt-6.1-terra`: das für den Kalorienzähler gemessene und für den Start vorgesehene Modell. Im Proxy (`proxy/wrangler.toml`) steht während der Testphase noch das günstige Testmodell; `MODELS` bleibt leer, bis der Inhaber die Modellwahl vor dem Einreichen bestätigt hat. Eine neue App ändert daran nichts |
| Durchlauf n | n-te Fassung des Fragebogens für den Inhaber |
| Lauf n | n-ter Aufruf des zweiten Modells oder eine CI-Lauf-Nummer |
| Kürzel wie `cznay1`, `hebc7k`, `3eas0q` | Endungen von Zweignamen `claude/project-thread-…`; maßgeblich sind nur die in Abschnitt 0 |
| `/mnt/project-files/…` | Ablage des ersten Projekts, für den zweiten Zugang nicht lesbar; was er braucht, muss ins Repo |

## 4 Lesereihenfolge am ersten Tag

Gleiche Reihenfolge wie Handbuch A3, ergänzt um diese Seite und die Rundenliste.

1. `CLAUDE.md`
2. diese Seite
3. `docs/BAUHANDBUCH.md`, zuerst Teil E „Geltende Entscheidungen“, dann Teil C
4. `docs/ERFAHRUNG.md` (Erfahrungswissen, Teil G)
5. `docs/LEHREN.md`
6. `docs/SCHLEIFE.md`, `docs/MESSLATTE.md`
7. `docs/design/PREMIUM_LEITFADEN.md`, `docs/design/VORBILDER.md`
8. `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md`, `docs/PORTFOLIO.md`
9. die zugeteilte App: `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`, `docs/branche/funktionen/<Name>.md`
10. `docs/RUNDEN.md`, nur die letzten zwei Wochen

## 5 Sicherungen gegen Qualitätsverlust

1. **Probe-Übergabe vor dem Start.** Ein frischer Strang, der nur das Repo kennt, beantwortet die Kontrollfragen aus
   Abschnitt 7. Jede falsche oder fehlende Antwort ist eine Lücke im Handbuch und wird dort geschlossen, nicht im
   Gedächtnis. Erst bei 100 % startet der zweite Zugang.
2. **Erste App als Probe (Weg A).** Der zweite Zugang übernimmt zuerst eine einzige fertige App (Test-Fassung,
   Abschnitt 2) und verbessert sie bis „bereit zum Einreichen“. Der erste Zugang prüft sie mit derselben Messlatte und
   demselben Gegenprüfer. Erst wenn sie die Freigaberegel besteht, übernimmt der zweite Zugang mehrere Apps
   nebeneinander. Neue Apps baut er nicht. (Nicht zu verwechseln mit dem Piloten der ersten Einreichung, Wiederwert,
   `docs/PORTFOLIO.md`.)
3. **Eine Messlatte, ein Prüfer.** Punktzahl und Freigabe vergibt nur der unabhängige Gegenprüfer des ersten Zugangs.
   Der zweite Zugang bewertet seine Apps nicht selbst.
4. **Keine eigenen Regeln.** Der zweite Zugang entscheidet nichts, was mehr als seine App betrifft. Er meldet es.
5. **Kein zweiter Modellvergleich.** Die Modellwahl je Aufgabentyp steht im Handbuch und wird übernommen.
6. **Wöchentlicher Abgleich.** Einmal je Woche vergleicht der erste Zugang die Abstimmungs-Dateien, trägt Befunde ins
   Handbuch ein und meldet dem Inhaber im Wochenbericht eine Zeile zur Übergabe (was fehlte, was geschlossen wurde).
7. **Messung.** Verglichen werden je App: Punktzahl des Gegenprüfers, Zahl der Rückgaben aus der Prüfung, Tage bis
   „bereit zum Einreichen“. Liegt der zweite Zugang bei zwei Apps hintereinander schlechter als der Durchschnitt des
   ersten, wird die Ursache gesucht und ins Handbuch geschrieben, bevor er weitere Apps beginnt.

## 6 Projekt-Anweisungen für den zweiten Zugang

Der Inhaber trägt beim Einrichten einen kurzen Text in die Projekt-Anweisungen des zweiten Projekts ein. Der erste
Zugang legt ihm diesen Text fertig vor (nicht im Repo, weil er Persönliches enthalten kann). Er enthält:

- Sprache und Ton gegenüber dem Inhaber, keine Zwischenfragen, Fragen nur über die Abstimmungs-Datei
- die Grenzen: Geld, Verträge und Recht, Geheimnisse, alles im Namen des Inhabers und Einreichen nur mit seinem Ja
- den Zweig `claude/project-thread-cznay1` als Ort der Regelwerke (bis es einen Hauptzweig gibt), den Verweis auf diese Seite und die Lesereihenfolge
- die zugeteilten Apps

Schlüssel und Passwörter trägt nur der Inhaber selbst ein, nie in einen Chat und nie ins Repo.

## 7 Kontrollfragen für die Probe-Übergabe

Die Antworten müssen sich allein aus dem Repo ergeben. Hinter jeder Frage steht, wo die Antwort stehen muss.

1. Wo dürfen Nutzerdaten gespeichert werden, und was darf zur Auswertung übertragen werden? (`CLAUDE.md`, Handbuch
   Teil E, `docs/MESSLATTE.md` Nr. 17)
2. Was darf eine neue App am Kern ändern? (`CLAUDE.md`, Handbuch Schritt 5, `docs/NEUE_APP_HINZUFUEGEN.md`)
3. Wie wird der Preis einer App vorausgewählt? (Handbuch Teil E „Preis-Regel“, Schritt 4)
4. Wie hoch dürfen die KI-Kosten je zahlendem Kunden sein, und wann wird ein Modell neu getestet? (Handbuch Teil E
   „KI-Kosten und Modellwahl“)
5. Welche Rechtstexte bekommt eine App, und was geschieht mit heiklen Funktionen? (Handbuch Teil E)
6. Was entscheidet ein Strang selbst, was bleibt beim Inhaber? (Handbuch Teil E)
7. Wann darf eine App eingereicht werden? (`docs/MESSLATTE.md` Fassung 3.1 Nr. 11, Handbuch Schritt 11)
8. Wer vergibt die Punktzahl? (`docs/SCHLEIFE.md` „Das gilt ab sofort“ Nr. 1, `docs/MESSLATTE.md` „Punktzahl“)
9. Wie unterscheidet sich jede App von den anderen, damit Apple sie nicht als Serie ablehnt? (`docs/VARIANTEN.md`,
   `docs/MESSLATTE.md` Nr. 28)
10. Wie wird eine Zahl am Ergebnis gezeigt, wenn die Schätzung unsicher ist? (Handbuch Teil E „Zahl bei unsicherer
    Schätzung“, `docs/MESSLATTE.md` Nr. 38 und 38a)
11. Wie gehen Bildschirmaufnahmen des Inhabers in die Auswertung, und was ist dabei verboten? (Handbuch Teil E
    „Bildschirmaufnahmen des Inhabers“)
12. Wie sieht eine Anleitung für den Inhaber aus? (Handbuch Teil E)
13. Was zeigt der Fragebogen dem Inhaber und was nicht? (Handbuch Teil E, Absatz „Fragen und Erledigungen“ mit den drei
    Teilen)
14. Wohin meldet ein Strang einen Befund oder einen teuren Fehler? (Handbuch Teil A1, `docs/SCHLEIFE.md` „Handbuch-Regel“)
15. Welche Apps gibt es, und welche ist zurückgestellt? (`docs/PORTFOLIO.md`, Tabelle „Alle Apps heute“)

## 8 Offene Punkte

- Probe-Übergabe 1 (4.12.2026): 10 von 15 Fragen voll, 5 teilweise. Daraufhin ergänzt: Abschnitt 0, Begriffe, eigene
  Entscheidungen, Rezepte, Warten; im Handbuch „Vorrang bei Widersprüchen“ und die vollständige Form der Anleitungen.
  Probe 2 (4.12.2026): 11 voll, 7 teilweise von 18 (81 %). Daraufhin am selben Tag geschlossen: Portfolio-Tabelle mit
  Status und Zugang, eine Regel je für KI-Kosten, Bildschirmaufnahmen und unsichere Zahlen, Preise, Kontingent-Stand,
  `NEUE_APP_HINZUFUEGEN.md`, `VARIANTEN.md`, Fundorte in Abschnitt 7. Probe 3 folgt.
- Hauptzweig fehlt (siehe Abschnitt 0).
- Modellwahl „Erkennen und Einordnen“ nach dem 12.12. als Tabelle in Handbuch Teil D.
- Konkurrenz-Erfassungen der Apps des zweiten Zugangs von der Projekt-Ablage nach `docs/branche/` übertragen.

- Ob zwei Zugänge am selben Repo ohne Reibung bauen (CI-Minuten, gleichzeitige Pushes), ist noch nicht gemessen.
