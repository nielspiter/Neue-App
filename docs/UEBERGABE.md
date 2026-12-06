# Übergabe an einen zweiten Zugang

Auftrag des Inhabers (4.12.2026): Wenn ein zweites Abo dazukommt, muss es die gesammelte Erfahrung reibungslos und so
gut wie ohne Qualitätsverlust übernehmen. Diese Seite ist der Einstieg dafür. Geführt wird sie vom Strang, der auch
`docs/BAUHANDBUCH.md` führt (ein Schreiber).

Stand: Entwurf 4 vom 4.12.2026, nach Probe-Übergabe 3 und Schlussprüfung durch Zugang 2. Der zweite Zugang ist seit 4.12. eingerichtet
(`docs/abstimmung/an-ersten-zugang.md`); an einer echten App-Übergabe ist noch nichts gemessen.

## 0 Wo steht was (zuerst lesen)

Kurzfassung für den ersten Tag (Start-Zweig, Fallen als Checkliste, Form der Fragen, Begriffe): `docs/ERSTER_TAG.md`.

Standard-Zweig bei GitHub ist seit 4.12.2026 17:57 UTC der Sammelzweig `claude/project-thread-hebc7k` (auf Wunsch des
Inhabers umgestellt, per `gh api` geprüft). Einen eigenen Hauptzweig gibt es nicht. Es gilt:

| Was | Zweig |
|---|---|
| Regelwerke (diese Seite, Handbuch, Messlatte, Schleife, Portfolio, Lehren, Runden) | `claude/project-thread-cznay1` |
| Kern und alle Apps, gesammelt | `claude/project-thread-hebc7k` (Sammelzweig) |
| GainPlate-Neuaufbau (Code und lebende `Apps/GainPlate/AUFGABEN.md`) | `claude/project-thread-rszyxa`; Zugang 1 führt nach `hebc7k` zusammen |
| Sammelzweige von Zugang 2 bis zum gesammelten Zusammenführen durch Zugang 1 (Stand 6.12.) | `claude/zugang2-wiederwert-nah`, `claude/zugang2-habgut-nah`, `claude/zugang2-zutatenklar-nah` (je von `hebc7k`; `koordination/STATUS.md`) |
| Puls des Wächters (nur `[skip ci]`-Commits, nie einmischen) | `claude/puls-z1`, `claude/puls-z2` (Rückfall `claude/zugang2-puls`) |
| Start einer neuen App | eigener Zweig vom Sammelzweig; vor jedem Bau-Lauf den Sammelzweig einmischen, nie zurücksetzen |
| Regeln holen | vor jeder Runde nur lesen, nicht einmischen: `git fetch origin claude/project-thread-cznay1` und dann `git show FETCH_HEAD:docs/BAUHANDBUCH.md` (ebenso die anderen Regelwerke). Der Code auf `cznay1` ist alt und darf nicht in App-Zweige gelangen |

Die frühere Angabe „Basis-Zweig `t4magn`“ ist überholt. `CLAUDE.md` und `docs/NEUE_APP_HINZUFUEGEN.md` nennen seit
4.12. auf beiden Zweigen den Sammelzweig `hebc7k` (auf dem Sammelzweig eingemischt mit Commit 1f066794).
Gleichnamige Regelwerke auf dem Sammelzweig (`PORTFOLIO`, `MESSLATTE`, `SCHLEIFE`, `VARIANTEN`, `RUNDEN`) sind
ältere Fassungen; maßgeblich ist immer `cznay1`.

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
| Apps | führt die Apps, die er verantwortet (Spalte „Zugang“ in `docs/PORTFOLIO.md`), von Anfang bis Ende | ebenso; an Apps von Zugang 1 nur Pakete (Weg B) oder Aufträge mit neuen Dateien |
| Freigabe-Prüfung (Gegenprüfer, zweites Modell) | führt aus, auch für Apps des zweiten Zugangs | bereitet vor |
| Paketprüfung (Pull Request gegen die Abnahmekriterien des Pakets, `koordination/SOLL.md`) | prüft Pakete von Zugang 2 | prüft Pakete von Zugang 1 |
| Einreichen, Konten, Geld | nur mit Ja des Inhabers | nur mit Ja des Inhabers |

*Geschichte: Der folgende Absatz (Weg A, Wechsel mit der Test-Fassung) ist überholt durch „Ein Zugang je App von
Anfang bis Ende“ weiter unten (Inhaber 4.12.2026 abends). Weiter gilt daraus nur: eine App gehört genau einem Zugang.*
Grund für Weg A (Inhaber 4.12.2026 17:01 UTC): Eine App gehört zu jedem Zeitpunkt genau einem Zugang. So gibt es
keine zwei Schreiber an derselben Datei, und die Prüfung bleibt an einer Stelle, damit dieselbe Messlatte gilt. Mit
der Test-Fassung wechselt eine App vom ersten zum zweiten Zugang; der Wechsel steht in der Spalte „Zugang“ der
Tabelle „Alle Apps heute“ in `docs/PORTFOLIO.md`. Der zweite Zugang baut also keine neuen Apps; er verbessert fertige.
Stand 4.12.: Zugang 2 ist noch keine App zugeteilt (Spalte „Zugang“ überall 1); er arbeitet nur über Aufträge.

Ausnahme (4.12.2026): Aufträge an Zugang 2 zu einer App von Zugang 1 sind erlaubt, wenn sie nur neue Dateien erzeugen
(Abgleich mit dem Marktführer, Berichte, zum Beispiel unter `docs/branche/zugang2/`). Dateien der App selbst
(`Apps/<Name>/`, `SOLL.md`, Rezept) ändert dabei weiter nur Zugang 1.

**Ein Zugang je App von Anfang bis Ende (Inhaber 4.12.2026 abends, gemeldet vom Koordinator; ersetzt den Wechsel
bei der Test-Fassung).** Jede App hat einen hauptverantwortlichen Zugang, der sie beginnt oder neu aufbaut und bis zur
Einreichung und danach weiter führt. Grund: Kontext und Feinheiten gehen bei einer Übergabe verloren. Der andere Zugang
übernimmt nur abgegrenzte Pakete (Weg B) oder Aufträge mit neuen Dateien. Ein Wechsel kommt nur vor, wenn der
verantwortliche Zugang sein Kontingent-Limit erreicht hat, und nur vorübergehend: Der Vertreter arbeitet dann nach der
Aufgabenliste der App und gibt danach zurück. Stand 4.12.: GainPlate = Zugang 1 (Zugang 2 nur Pakete); Wiederwert ab
etwa 9.12. = Zugang 2; Habgut = der Zugang, der zuerst frei ist. Die Spalte „Zugang“ in `docs/PORTFOLIO.md` nennt den
verantwortlichen Zugang. Wo oben „mit der Test-Fassung wechselt eine App“ steht, gilt diese Regel.

### Weg B: beide Zugänge an derselben großen App (Inhaber 4.12.2026 17:01 UTC)

Nur für große Apps mit vielen unabhängigen Paketen (zum Beispiel GainPlate). Der erste Zugang entscheidet, wann Weg B
gilt, und trägt es in `docs/PORTFOLIO.md` ein.

1. **Gemeinsame Aufgabenliste im Code:** `Apps/<Name>/AUFGABEN.md` liegt beim Code der App auf deren Bau-Zweig
   (GainPlate: `rszyxa`, Abschnitt 0; sonst der Sammelzweig) und nicht auf `cznay1`, eine Zeile je Paket:
   `- [ ] P3 Wochenbilanz | frei` oder `| belegt: Zugang 2, seit 2026-12-08`. Zugang 2 lädt nie direkt auf den
   Sammelzweig: Er schlägt die Belegung als Eintrag in `docs/abstimmung/an-ersten-zugang.md` vor, Zugang 1 trägt sie
   in `AUFGABEN.md` ein. Erst mit diesem Eintrag ist das Paket belegt. Ein belegtes Paket fasst der andere Zugang nicht an.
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
   Hochladen, gilt als frei, nachdem der andere Zugang in `docs/abstimmung/` nachgefragt hat. „Erledigt“ setzt Zugang 1.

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
Zugang einmischt. Auf den Sammelzweig lädt er nie direkt hoch. Ausnahmen, die er direkt auf `claude/project-thread-cznay1` schreibt und hochlädt (das geht, am 4.12. erprobt):
`docs/abstimmung/an-ersten-zugang.md` (anhängen), `docs/abstimmung/zugang2-takt.md`, unter `koordination/` sein
Lebenszeichen und die Paketdateien, die er nimmt oder abschließt. Eine Ergebnis-Datei direkt auf `cznay1` nur, wenn
das Paket das ausdrücklich sagt (Beispiel DA-0005). Regel für beide Zugänge (ergänzt `koordination/SOLL.md` „Jedes Paket
… endet als Pull Request“): Text und Koordination (`docs/abstimmung/`, `koordination/`, Berichte) direkt auf `cznay1`;
Code und alles unter `Apps/`, `Packages/`, `proxy/` immer auf eigenem Zweig mit Pull Request.

### Modell-Regel für beide Zugänge (Inhaber 4.12.2026 20:07 UTC, verbindlich)

Beide Zugänge wählen das Modell nach der Arbeit, nicht aus Gewohnheit, und zwar ohne den Inhaber zu fragen:

| Arbeit | Modell |
|---|---|
| Verwaltung, Routine, Mengenarbeit: Auftragsdatei lesen, Status setzen, Berichte abschreiben, Suchen, Abgleichen, Übertragen, Übersetzen, Prüflisten, Recherche-Sammlung | Sonnet 5.5 |
| Steuern, Abwägen, Bauen: Code, Pakete schneiden, Leitbild wählen, Befunde bewerten, Handbuch pflegen | Opus 5.5 |
| Schwierigste Entscheidungen mit langer Wirkung: großer Mehr-App-Plan, Konzept einer neuen App, Freigabe-Prüfung vor dem Einreichen, Apple-Ablehnung | Fable 5.2, als kurzer eigener Lauf, danach zurück |

Umsetzung: Jeder Auftrag in `docs/abstimmung/auftraege.md` hat eine Zeile „Modell: …“; der Hauptteil läuft auf dem
dort genannten Modell, Teilarbeit geht an Helfer mit dem kleineren Modell. Die geplante Runde selbst (Datei lesen,
Auftrag wählen, Status setzen) ist Verwaltung: Ist kein Paket offen, folgt die Dauer-Aufgabenliste in
`koordination/STATUS.md` (überholt 5.12.: „endet sie sofort“). Jeder Bericht nennt in einer
Zeile, auf welchem Modell die Runde lief und welche Helfer-Modelle benutzt wurden, damit Zugang 1 es prüfen kann.
Weicht das Modell der geplanten Runde ab, meldet Zugang 1 das dem Inhaber gebündelt mit einer Klick-Anleitung, nur als
Information (Dauerbetrieb 5.12.: keine Arbeit wartet darauf).

### Eigene Entscheidungen, zweites Modell, Rezepte, Warten

- **Eigene Entscheidungen** (leicht Umkehrbares an der eigenen App) trifft der zweite Zugang selbst, ohne Gegenstimme des zweiten Modells (die Gegenstimme holt der erste Zugang beim wöchentlichen Abgleich nach), und hängt sie als
  Art „Entscheidung mit Frist“ an `an-ersten-zugang.md` an (Grund, Einspruch bis Datum, sieben Tage). Der erste
  Zugang zeigt sie dem Inhaber gesammelt. Drei Fristen sind zu unterscheiden: sieben Tage Einspruch gegen eine
  Entscheidung von Zugang 2; ein bis drei Tage, bis eine Frage über den Fragebogen beantwortet ist; die Frist einer
  Karte, nach der die Empfehlung gilt (außer Geld, Recht, Sicherheit). Form aller Einträge: `docs/ERSTER_TAG.md` Abschnitt 3.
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

*Seit 5.12.2026 20:10 UTC (Soll-Konzept):* Neue Arbeit kommt nur noch als Paketdatei in
`koordination/aufgaben/offen/` (Format `koordination/aufgaben/VORLAGE.md`); genommen wird sie durch Verschieben nach
`in-arbeit/` in einem Commit, fertig ist sie in `fertig/` mit Ergebnis, Modell und Prüfer. Die Punkte 1 bis 5 unten
sind Geschichte: `docs/abstimmung/auftraege.md` hält nur noch die Dauerbetrieb-Regeln und die älteren Aufträge.
Das Wort für eine Arbeitseinheit ist „Paket“.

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
2. **Abholen** *(überholt 5.12.2026, Dauerbetrieb)*: Takt und Verhalten bei leerer Liste stehen nur noch in
   `koordination/STATUS.md` („Wachsein“, „Dauer-Aufgabenliste“) und `koordination/SOLL.md` „Selbststeuerung“:
   eigener Wecker am Anfang jeder Runde, stündliche geplante Aufgabe als Netz, rund um die Uhr; ist
   `koordination/aufgaben/offen/` leer, folgt die Dauer-Aufgabenliste. Früher: alle 4 Stunden, nicht nachts, ohne
   Auftrag Ende der Runde.
3. **Abarbeiten:** auf eigenem Zweig `claude/zugang2-<app>-<auftrag>`, nach Handbuch und dieser Seite. Abzweigen:
   Liefert der Auftrag nur Text (Bericht, Abgleich, Prüfung unter `docs/`), zweigt der Zweig von `cznay1` ab und der
   Pull Request geht nach `cznay1`. Ändert der Auftrag Code oder `Apps/`, zweigt er vom Sammelzweig `hebc7k` ab und
   der Pull Request geht nach `hebc7k`. Nie Code vom Sammelzweig nach `cznay1` bringen und umgekehrt.
4. **Abliefern:** Ergebnis hochladen, Status auf `geliefert` setzen und unten im Block den Bericht anhängen (was
   gemacht, Bau-Lauf, offene Punkte, Verbrauch geschätzt). Fragen an den Inhaber oder Befunde zusätzlich in
   `an-ersten-zugang.md`.
5. **Prüfen und Zusammenführen:** Der erste Zugang liest die Steuerdatei in seiner täglichen Runde, prüft
   (gebündelt, Handbuch Teil E), führt zusammen, setzt `erledigt` oder `zurück: Grund` und plant die nächsten
   Aufträge. Höchstens 5 offene Aufträge gleichzeitig, damit der zweite Zugang nie Veraltetes abarbeitet. Den Status
   „wartet“ auf „offen“ setzt nur Zugang 1. Prüfung und Freigabetest fordert Zugang 2 nicht eigens an: Status „geliefert“
   oder eine Fertigmeldung in `an-ersten-zugang.md` reicht.
6. **Kontingent** *(überholt 5.12.2026: Bremse und Ablesen)*: Es gilt der Kontingent-Ausgleich unten („Dauerbetrieb
   ohne Inhaber“) und `koordination/SOLL.md` „Auslastung der Wochenlimits“. Zugang 2 schreibt in sein Lebenszeichen,
   was get_session zeigt (Stand 5.12.: nur die 5-Stunden-Grenze), sonst „kein Wert“.

### Einmalige Einrichtung des zweiten Kontos durch den Inhaber (etwa 20 Minuten; erledigt am 4.12.2026, Geschichte)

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

## Soll-Konzept Zwei-Zugang-Betrieb (Inhaber 5.12.2026 20:10 UTC)

Jede Sitzung beider Zugänge liest zuerst `koordination/SOLL.md` und `koordination/STATUS.md` (Zweig `claude/project-thread-cznay1`), schreibt ihr Lebenszeichen und nimmt dann ohne Rückfrage das oberste passende Paket aus `koordination/aufgaben/offen/` (Datei in einem Commit nach `in-arbeit/` verschieben, Bearbeiter eintragen). Das Konzept ergänzt diese Übergabe; `docs/abstimmung/` bleibt für Meldungen (`an-ersten-zugang.md`), Taktbuch und Dauerbetrieb-Regeln. Neue Pakete legt Zugang 1 nur noch in `koordination/aufgaben/offen/` an.

## Dauerbetrieb ohne Inhaber (Inhaber 5.12.2026 16:25 UTC, gilt für beide Zugänge, vor allen anderen Regeln)

1. Der Inhaber ist nicht Teil des Betriebs. Er überwacht nichts, muss nichts öffnen und nichts bestätigen, damit gearbeitet wird. Er kann sich einmischen, muss aber nicht.
2. Jeder Arbeits-Strang und jede Sitzung von Zugang 2 setzt am Ende jeder Runde selbst einen Wecker (`send_later`, 1 Min bei Zugang 1, 2 Min bei Zugang 2), solange Arbeit da ist. Warten auf Bau oder Prüfung wird mit der nächsten Aufgabe gefüllt.
3. Wird der Vorrat knapp, füllt der Strang ihn selbst auf (eigene Aufgaben ohne Ja, dann pausierte Apps vorziehen, zuerst Wiederwert, dann Zutatenklar) und arbeitet weiter. Kontrolle und Verantwortung liegen allein bei Claude (Koordinator-Prüfung, stündliches Netz), zusammen mit Zugang 2 und Astra nach den Kosten-Regeln.
4. Meldungen an den Inhaber sind nur Information (Tagesbericht). Keine Meldung darf auf seine Antwort warten oder Arbeit anhalten. Nur der einzelne Schritt mit Geld, Recht, Geheimnissen, Einreichen oder Handeln in seinem Namen wartet; alles andere läuft weiter.
5. Zugang 2: Fehlt ein Recht, das nur der Inhaber geben kann (z. B. fester Stundenplan in der Hauptsitzung), arbeitet Zugang 2 mit dem, was geht (eigene Weiter-Kette), und vermerkt die Lücke in `docs/abstimmung/an-ersten-zugang.md`, ohne den Inhaber zu drängen.

**Auffangnetz und Kontingent-Ausgleich (Inhaber 5.12.2026 19:06–19:09 UTC):**
- Auffangnetz: Der Wächter `.github/workflows/waechter.yml` auf `hebc7k` läuft alle 5 Min (GitHub verspätet bis ca. 15 Min), ohne KI. Jeder Zugang hält einen Puls-Zweig (`claude/puls-z1`, `claude/puls-z2`, Commit mit `[skip ci]`) und hat eine Weckruf-PR (6 für Zugang 1, 7 für Zugang 2; nie zusammenführen). Ist der Puls älter als 5 bzw. 8 Min, kommentiert github-actions in der PR und weckt so die abonnierte Sitzung. Nur Bot-Kommentare wecken, Kommentare unter dem Konto des Inhabers nicht. Den Wecker immer am ANFANG einer Runde setzen. Vor dem Privat-Schalten des Repos den Wächter auf */15 stellen (Freiminuten).
- Kontingent-Ausgleich: Konto 1 wird mittwochs 11:00 Wien zurückgesetzt, Konto 2 samstags 09:00 Wien. Ziel: beide Kontingente gleichmäßig bis zum jeweiligen Zurücksetzen aufbrauchen, durch mehr Arbeit, nicht durch teurere Modelle. Ist ein Konto fast leer, macht es nur noch, was nur es kann (Zugang 1: Zusammenführen, Kern, gemeinsame Dateien, CI-Fehler, knapper Koordinator); alle anderen Pakete, auch von GainPlate (Vertretungsregel Abschnitt 2), gehen als Aufträge an das andere Konto, Vorrat dort mindestens 5, eher 8. Danach Arbeit nach der verbleibenden Zeit bis zum jeweiligen Zurücksetzen verteilen. Claude kann Kontingente nicht ablesen; Anzeichen „Grenze erreicht“: Sitzungen enden mit Limit-Fehler, dann wechselt alle Arbeit zum anderen Konto.
- Stand 5.12. abends: Konto 1 fast leer (bis Mi 9.12. 11:00 Wien nur Zugang-1-Eigenes), Konto 2 trägt die übrige Arbeit.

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
| Sol, Kimi, Ergo | weitere Modelle: Sol wird nie benutzt; Kimi taugt als günstige Ergänzung zum Gegenlesen, nicht als Ersatz für Astra; Ergo (Amazon) ist unbeurteilt (`docs/ERFAHRUNG.md` G3) |
| Kalorienzähler | dieselbe App wie GainPlate (Arbeitsname) |
| Gerätesitzung | Arbeit von Zugang 1 am Mac des Inhabers über den freigegebenen Ordner, nur bei Bedarf (Handbuch Teil E „Mac des Inhabers“) |
| Wochenmitte | Hälfte der Zeit bis zur Erneuerung des Wochenkontingents (Handbuch Teil E, Kontingent-Regel) |
| Steckbrief, Datenblatt | Steckbrief ist `Apps/<Name>/APP.md`; das Datenblatt (was das Gerät verlässt) steht darin |
| N2, F1, G4 und ähnliche Kürzel der Messlatte | Erlebnis-Kennzahlen, erklärt in `docs/ERLEBNIS_KENNZAHLEN.md` |
| Erster Tag | Kurzfassung für Neue: `docs/ERSTER_TAG.md` |
| Kürzel wie `cznay1`, `hebc7k`, `3eas0q` | Endungen von Zweignamen `claude/project-thread-…`; maßgeblich sind nur die in Abschnitt 0 |
| `/mnt/project-files/…` | Ablage des ersten Projekts, für den zweiten Zugang nicht lesbar; was er braucht, muss ins Repo |

## 4 Lesereihenfolge am ersten Tag

Gleiche Reihenfolge wie Handbuch A3, ergänzt um diese Seite und die Rundenliste. Davor liest jede Sitzung
`koordination/SOLL.md` und `koordination/STATUS.md` (Zweig `cznay1`, Abschnitt „Soll-Konzept“ oben).

1. `CLAUDE.md`
2. `docs/ERSTER_TAG.md`
3. diese Seite
4. `docs/BAUHANDBUCH.md`, zuerst Teil E „Geltende Entscheidungen“, dann Teil C
5. `docs/ERFAHRUNG.md` (Erfahrungswissen, Teil G)
6. `docs/LEHREN.md`
7. `docs/SCHLEIFE.md`, `docs/MESSLATTE.md`
8. `docs/design/PREMIUM_LEITFADEN.md`, `docs/design/VORBILDER.md`
9. `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md`, `docs/PORTFOLIO.md`
10. die zugeteilte App: `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`, `docs/branche/funktionen/<Name>.md`
11. `docs/RUNDEN.md`, nur die letzten zwei Wochen

## 5 Sicherungen gegen Qualitätsverlust

1. **Probe-Übergabe vor dem Start.** Ein frischer Strang, der nur das Repo kennt, beantwortet die Kontrollfragen aus
   Abschnitt 7. Jede falsche oder fehlende Antwort ist eine Lücke im Handbuch und wird dort geschlossen, nicht im
   Gedächtnis. Erst bei 100 % startet der zweite Zugang. Ausnahme (Inhaber, 4.12.2026): Zugang 2 läuft auf seinen
   Wunsch schon vor 100 %, mit kleinen Aufträgen über `docs/abstimmung/auftraege.md`. Eine App übernimmt er erst nach
   dieser Regel.
2. **Erste App als Probe.** Die erste App, die Zugang 2 verantwortet, ist Wiederwert (Neuaufbau ab etwa 9.12.,
   Abschnitt 2 „Ein Zugang je App“); sie ist zugleich der Pilot der ersten Einreichung (`docs/PORTFOLIO.md`). Der erste
   Zugang prüft sie mit derselben Messlatte und demselben Gegenprüfer. *Überholt 4.12. abends:* „übernimmt zuerst eine
   einzige fertige App (Test-Fassung)“ und „Neue Apps baut er nicht“. Welche weiteren Apps Zugang 2 verantwortet, steht
   in der Spalte „Zugang“ von `docs/PORTFOLIO.md`.
3. **Eine Messlatte, ein Prüfer.** Punktzahl und Freigabe vergibt nur der unabhängige Gegenprüfer des ersten Zugangs.
   Der zweite Zugang bewertet seine Apps nicht selbst. Davon getrennt ist die Paketprüfung (`koordination/SOLL.md`
   „Qualitätssicherung“): Jeden Pull Request prüft der jeweils andere Zugang gegen die Abnahmekriterien des Pakets
   (Tests, Bau, Texte). Das ist weder Punktzahl noch Freigabe; Zugang 2 prüft also auch Pakete von Zugang 1.
   Ist das Kontingent von Zugang 1 fast leer, warten die Pakete von Zugang 2 auf seine Prüfung; bis dahin stapelt
   Zugang 2 sie auf einem eigenen Sammelzweig (Beispiel `claude/zugang2-wiederwert-nah`, `koordination/STATUS.md`).
   Punktzahl, Freigabe und Zusammenführen in den Sammelzweig `hebc7k` warten auf Zugang 1.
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
  `NEUE_APP_HINZUFUEGEN.md`, `VARIANTEN.md`, Fundorte in Abschnitt 7. Probe 3 (4.12.2026): 17 von 18 (94 %).
- Schlussprüfung Zugang 2 (Fable) 4.12.: Schätzung 75 %, Befunde eingearbeitet.
- Standard-Zweig ist seit 4.12. der Sammelzweig `hebc7k` (Abschnitt 0). `CLAUDE.md` und
  `docs/NEUE_APP_HINZUFUEGEN.md` auf dem Sammelzweig warten auf das Einmischen der angeglichenen Fassung.
- Modellwahl „Erkennen und Einordnen“ nach dem 12.12. als Tabelle in Handbuch Teil D.
- Konkurrenz-Erfassungen der Apps des zweiten Zugangs von der Projekt-Ablage nach `docs/branche/` übertragen.

- Ob zwei Zugänge am selben Repo ohne Reibung bauen (CI-Minuten, gleichzeitige Pushes), ist noch nicht gemessen.
