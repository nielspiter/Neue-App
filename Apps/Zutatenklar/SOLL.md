# Soll-Konzept: Zutatenklar

Stand: 2026-11-28 · Messlatte-Fassung: 3.0 · Punktzahl: **76,8 nach 3.0 (Gegenprüfung, Sammelzweig 251e98a, einheitliche Wertung der Zustimmung)** · Freigabetest: **nicht geprüft** · Die frühere 86 war nach Fassung 1.2 und nur am Code gemessen; sie gibt nichts frei.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `251e98a` (App-Code `0827168`, 19:41 UTC) · 13 Bildschirmfotos: 5 neu (20:16 UTC), 8 von 19:35 UTC (sechs Minuten älter als die letzte, kleine Code-Änderung an einem Wort der Startseite; sie werden gezählt, außer für diese Stelle)

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 76,8 von 100** (Selbstbewertung: 86 nach Fassung 1.2, nur am Code) · Teil A 29,5 (31 von 42) · Teil B 16,7 (5 von 6, B2.4 passt nicht) · Eigenes Soll 30,6 (26 von 34)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden (eng und prüfbar) |
| Datenblatt in `APP.md` | vorhanden und stimmig mit `Recipe.swift` (`context: { [:] }`), am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Das Profil (Religion, Ernährung) wird nachweislich nie verschickt, der Abgleich läuft auf dem Gerät, und alle Datenschutz-Sätze sagen dasselbe. Kein Urteil „halal“ oder „koscher“, nur „passt, fraglich, passt nicht“ je Zutat mit Grund (Foto, Test). „Ganze Liste gelesen · 12 Zutaten“, fertige Frage an den Hersteller, Lexikon ohne Netz, zwei Auslegungen, „koscher bestätigt nur ein Siegel“, kein Wochen-Abo, 10 Gratis-Prüfungen sichtbar gezählt.

**Die drei wichtigsten Mängel**
1. Der Sperrfehler („passt“, obwohl eine unpassende Zutat auf dem Etikett steht, oder Entwarnung bei halb gelesener Liste) ist nie gemessen. Bei einer App für religiöse Speiseregeln entscheidet nur dieser Test. Die eigene Tabelle („Aus der Zutatenklar-Tabelle“) zeigt im Ergebnis weder Stand noch Ablaufdatum, wie 3.0 es verlangt. Das Ergebnis im Foto ist ein Beispiel.
2. Dunkle Ansicht hat Lesefehler: „Schließen“ und „Ins Regal“ sind kaum zu sehen, die Verweise „Ich weiß mehr“ und „Im Lexikon“ stehen dunkelblau auf Schwarz. Der schwebende Knopf „Zutaten prüfen“ verdeckt Inhalte in Prüfen, Lexikon, Regal und Profil (A5, A19 teilweise).
3. Bezahlseite: Foto zeigt „3 Tage kostenlos testen“ mit Beispielpreisen, das Rezept sagt 7 Tage. Lexikon, Hersteller-Fragen und Regal stehen als Vorteile des Abos da, obwohl der Satz darüber sagt, dass sie frei bleiben. „Tag 2: Wir erinnern dich per Mitteilung“ ist ohne Beleg. Kündigen im Profil ist im Foto nicht zu sehen.

Berichtigung 28.11., 20:45 UTC: A21 (Zustimmung mit Namen des KI-Dienstes) ist durch das Foto der Zustimmung belegt und zählt jetzt wie bei den anderen Apps als erfüllt. Die Zahl steigt dadurch um einen Punkt in Teil A.

### Zweite Prüfung (2026-11-29, 23:55 UTC, Fassung 3.2 mit Nr. 36 bis 38)

Stand: Sammelzweig `65e15551`, App-Code `65f6d18b` (22:09 UTC), 13 Fotos von 22:06 und 22:32 UTC; „Profil“, „Zustimmung“ und ein Fragebogen-Bild sind älter und zählen nicht. Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-zutatenklar-1.md`, Abschnitt E). Nur aus Code, Tests und Bildern.

**Geprüfte Punktzahl (F3.2): 83,2 von 100** (vorher 76,8 nach 3.0) · Teil A 32,4 (34 von 42) · Teil B 16,7 (5 von 6) · Eigenes Soll 34,1 (29 von 34). Getrennt: Produkt 28 von 34, Genauigkeit 6 von 8. Diese Zahl gilt. Nicht einreichbar.

| Punkt aus Abschnitt E | Stand |
| --- | --- |
| 1 Ergebnis-Fotos (hell, dunkel, drei Fälle) | belegt; große Schrift nur für die Bezahlseite |
| 2 Unvollständige Liste bleibt offen (Nr. 37) | belegt: „Nicht vollständig gelesen. Deshalb höchstens fraglich“, Test `testPartialListIsNeverFits`; im Regal nur per Test |
| 3 Begrüßung mit echtem Beispiel | belegt |
| 4 Tempo: „Nächstes Produkt prüfen“, Wiedererkennen | belegt („Schon am 29. Nov. geprüft: damals fraglich“) |
| 5 Regal mit Packungsfoto | belegt; im Lexikon schwebt weiter ein Knopf über der Liste |
| 6 Prüfprofil kürzer | belegt |
| 7 Lexikon mit Einstufung, „Für mich“ | belegt |
| 8 Zweites Foto anbieten | belegt („Der Rest der Liste fehlt. Noch ein Foto?“) |
| 9 Teilen als Karte mit Stand | ohne Bild |
| 10 Einkaufsliste | Zeichen im Regal sichtbar, Liste selbst ohne Bild |

**A17 ist erfüllt** (`Tests/DataSheetTests.swift`: nur Fotos, Sprache und Region; die Nachfrage schickt weder Foto noch Profil noch Urteil). **A12 ist erfüllt:** Die KI liest nur den Text, das Urteil entsteht auf dem iPhone aus der eigenen Tabelle; „passt“ steht nie da, es heißt „Keine fragliche Zutat“, mit dem Satz, dass das kein religiöses Urteil ist. **Nr. 38:** keine geschätzten Zahlen gefunden.

**Mängel**
1. Messung: Es gibt nur den Entwicklungs-Satz (29.11. 04:13 UTC, 10 von 11, kein Sperrfehler), keinen verdeckten Freigabe-Satz. Der Sperrfehler dieser App (übersehene Zutat bei „Ganze Liste gelesen“) hängt allein am Lesen der KI. „Ganze Liste gelesen“ ist deshalb die heikelste Aussage; elf Fälle reichen dafür nicht.
2. „Nachfragen“ mit echter KI-Antwort ist ungetestet (kein Guthaben).
3. Bezahlseite sagt „10 Prüfungen waren gratis“, auch wenn noch welche übrig sind. „Passt nicht: 1 Zutaten“ ist falsches Deutsch.
4. Rechtlich für den Inhaber vor dem Einreichen: Aussagen zu Halal und Allergenen brauchen den sichtbaren Vorbehalt (vorhanden) und eine kurze Prüfung, ob die Store-Texte nichts versprechen.

### Nachsehen zur zweiten Prüfung (2026-11-30, 01:10 UTC, Sammelzweig `a0954ab9`, Fotos von 23:03 UTC)

**Geprüfte Punktzahl (F3.2): 84,6 von 100** (vorher 83,2) · Teil A 31,4 (33 von 42) · Teil B 16,7 (5 von 6) · Eigenes Soll 36,5 (31 von 34). Produkt 28 von 34, Genauigkeit 5 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Einkaufsliste zum Abhaken mit „Rezepturen ändern sich: im Laden kurz auf die Packung schauen“. Teilen-Karte mit „Geprüft am 29. Nov. 2026 · Zutatentabelle Stand 2026-11“ und „Kein religiöses Urteil“. Bezahlseite „Die ersten 10 Prüfungen sind gratis“. „Passt nicht: 1 Zutat“. Nachfragen mit fester Antwort im Abfang-Test. Nr. 38: KI-Einordnung als „laut KI vermutet“, mit Test.

**Berichtigung meiner zweiten Prüfung:** Ich schrieb dort, „passt“ stehe nie da. Das war falsch. Im Regal und in der Einkaufsliste trägt jedes Produkt ohne Befund ein grünes Schild „passt“, während die Gruppe darüber vorsichtig „Keine fragliche Zutat“ heißt. Für Halal und Allergene ist ein grünes „passt“ die stärkste Aussage der App und hängt daran, dass die KI die Liste vollständig gelesen hat. Deshalb setze ich **A12 zurück auf „teilweise“**, bis das Schild überall dasselbe sagt wie die Überschrift (zum Beispiel „nichts Fragliches gefunden“) und ein verdeckter Freigabe-Satz gelaufen ist. Die höhere Gesamtzahl kommt aus den neu belegten Punkten des eigenen Solls.

**Offen:** verdeckter Freigabe-Satz und Nachfragen mit echter KI (beides braucht Guthaben), größte Schrift im Ergebnis, alte Bilder von Profil und Zustimmung.

**Nachtrag 02:15 UTC (Sammelzweig `3a6ad2b3`, Fotos `6-regal` und `6-einkaufsliste` von 23:44 UTC):** Das Schild heißt in Regal und Einkaufsliste jetzt „nichts Fragliches gefunden“, gleich wie die Überschrift. Rest: `verdict.fits` heißt in den Texten weiter „passt“ und wird über `Rules.swift` noch ausgegeben (zum Beispiel im Satz „Schon am … geprüft: damals passt“ und möglicherweise im Text-Export). Bitte auch dort angleichen und mit einem Test absichern, dass das Wort „passt“ allein nirgends mehr hinausgeht. Punktzahl bleibt 84,6; A12 bleibt „teilweise“, bis das erledigt ist und ein verdeckter Freigabe-Satz gelaufen ist.

### Zweites Nachsehen (2026-11-30, 02:50 UTC, Sammelzweig `7a03bc03`)

**Geprüfte Punktzahl (F3.2): 85,6 von 100** (vorher 84,6) · Teil A 32,4 (34 von 42) · Teil B 16,7 (5 von 6) · Eigenes Soll 36,5 (31 von 34). Produkt 28 von 34, Genauigkeit 6 von 8. Diese Zahl gilt.

**85 Punkte heißt nicht einreichbar.** Es fehlen: ein verdeckter Freigabe-Satz ohne Sperrfehler mit dem Veröffentlichungs-Modell, Nachfragen mit echter KI, der Test am iPhone, die kurze Rechtsprüfung der Aussagen zu Halal und Allergenen und das Ja des Inhabers.

**A12 ist wieder erfüllt:** Die günstige Stufe heißt überall „nichts Fragliches“ (`verdict.fits`), ein Test stellt sicher, dass „passt“ oder „fits“ allein nicht mehr hinausgeht. Meine zweite Bedingung (verdeckter Freigabe-Satz) nehme ich als Bedingung für die Punktzahl zurück: Nach Messlatte Nr. 36 gibt es dafür in der Testphase keinen Abzug, und der Entwicklungs-Satz (10 von 11, kein Sperrfehler) liegt vor. Für die Freigabe bleibt sie bestehen.

**Kleiner Rest:** Die Begrüßung sagt in beiden Sprachen noch „Jede Zutat mit Grund: passt, fraglich oder passt nicht“ (`q.welcome.b1`). Der Test prüft nur die ausgegebenen Stufen, nicht diesen Satz.

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Zutatenklar“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B2 (Etiketten, Vorsicht und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 27
(Ordner `Zutatenklar`, Proxy-ID `halal`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Zutatenklar/SOLL.md`
und trägt dort den Stand ein. Runde 1 der Bauvorgabe hatte keine Seite geöffnet; Abschnitt 2 ist inzwischen mit sechs geöffneten Store-Seiten
nachgetragen. Pflicht, Vorsprung und Vermeiden stammen aus den
Lehren der ganzen Gruppe und aus der Sachlage, nicht aus Stimmen dieser Nische. Vor der ersten Bewertung muss Schritt 1
der Schleife (Markt lesen) für diese App nachgeholt werden.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

**Hauptvorteil (Nr. 29):** Foto der echten Zutatenliste statt Strichcode-Datenbank, Antwort je Zutat mit Grund und bei
Unklarem eine fertige Frage an den Hersteller. Der erste Bildschirm führt genau dorthin („Was steht wirklich drin?“).

**Vorlagen:** Halal Scanner (TagHalal, Marktführer DE), Halal Check (Grund je Zutat, Richtungen wählbar, gratis),
Halal AI (was die Daten sagen, was offen bleibt, was als Nächstes zu prüfen ist). Für koscher zusätzlich KosherScan
(Frage an eine Aufsicht). Grundlage: `docs/branche/funktionen/Zutatenklar.md`; nur Store-Texte, Bilder und
Bewertungen, keine App installiert, nichts übernommen außer der Idee.

| Funktion oder Ablauf der Vorlagen | Vorlage | Stand bei uns |
| --- | --- | --- |
| Drei Stufen passt / fraglich / passt nicht | TagHalal, Halal AI | gebaut (ohne „halal/haram“ als Urteil) |
| Grund je Zutat, was offen ist, nächster Schritt | Halal Check, Halal AI | gebaut (Grund, Quelle der Einstufung, „Dein nächster Schritt“) |
| Richtung oder Strenge einstellbar | Halal Check | gebaut als eigene Wahl bei strittigen Punkten statt Rechtsschulen |
| Zutatenliste in fremder Sprache lesen | Halal Check | gebaut (KI liest jede Sprache, Namen in App-Sprache) |
| Siegel auf der Packung erkennen | TagHalal | gebaut als „Siegel gesehen, nicht von uns geprüft“ |
| E-Nummern nachschlagen ohne Netz | Halal AI, TagHalal | gebaut, ganz frei |
| Verlauf aller Prüfungen | TagHalal | gebaut (Regal, nach Stufe sortiert, Kennzahlen) |
| Merkliste / Favoriten | TagHalal | gebaut („Ins Regal“, Filter „nur gemerkte“) |
| Verlauf durchsuchen | TagHalal | gebaut (Suche nach Produkt oder Marke) |
| Ergebnis teilen | TagHalal | gebaut (ein Produkt als Text; ganzes Regal als Liste) |
| Frage an eine Stelle (Rabbiner, Hersteller) | KosherScan | gebaut als fertige Herstellerfrage, Erinnerung nach 7 Tagen, Antwort eintragen |
| Fehler melden | TagHalal | gebaut (Meldung als Text, nichts wird verschickt ohne Nutzer) |
| Profil ändern ohne neues Foto | – | gebaut (alles wird sofort neu abgeglichen) |
| Nachfragen zum Ergebnis (Nr. 32) | Halal AI (Chat) | gebaut: „Nachfragen“ an jeder fraglichen Zutat, drei Vorschläge plus eigene Frage, Rezept `halal-frage` ohne Foto und ohne Profil; echte Antworten erst nach Aufladen des OpenAI-Guthabens geprüft |
| Strichcode-Scan | TagHalal, Scan Halal | **bewusst weggelassen**: Datenbank-Treffer ersetzen nicht die echte Liste, Rezepturen ändern sich |
| Zertifizierte Produkte mit Stelle und Logo | TagHalal | **bewusst weggelassen**: bräuchte eine geprüfte Datenbank (Nr. 13–15) |

**Weggelassene Nachteile:** Werbung nach jedem Scan, Bezahlseite vor dem ersten Ergebnis, „sagt halal, war es nicht“
(bei uns nie „passt“ bei unlesbarer Liste oder offener Herkunft), Urteil ohne Erklärung, Wochenabo, Geld für das
Nachschlagen.

**Eigene Zusätze (kein Konkurrent hat sie):** vier Profile auch kombiniert; Profil verlässt nie das Gerät; fertige
Herstellerfrage mit Erinnerung; Tabelle mit Ablaufdatum; gelesenen Text berichtigen und sofort neu abgleichen.

**Tipper bis zum Ziel (Nr. 33), zweites Mal:** App öffnen, „Zutaten prüfen“, Foto, Ergebnis = 3 Tipper; Profil wird
nie erneut gefragt. Gegen ChatGPT: dort neuer Chat, Foto, Frage und Ernährungsweise tippen, ohne festen Maßstab.
Zeitmessung am Gerät steht aus.

## M. Etappe Marktreife (Dezember 2026, Ziel einreichbereit 20.12.)

Grundlage: Lehren aus GainPlate (`/mnt/project-files/lehren-aus-gainplate.md`), Premium-Leitfaden Fassung 2
(`/mnt/project-files/design/PREMIUM_LEITFADEN.md`), Plan `/mnt/project-files/zutatenklar/plan-dezember.md`.
Design-Maßstab: ruhig wie Cal AI, als Mittelweg aus mehreren Apps, nichts kopiert, eigener Akzent (Tintenblau).

### M1. Kaskade (Messlatte 41): drei Ebenen, jede Funktion genau ein Stammplatz
| Ebene | Ort | Funktionen (Stammplatz) |
|---|---|---|
| 1 täglich | Prüfen (Start) | Kamera als einzige farbige Taste; zuletzt geprüft (3 Zeilen); offene Herstellerfragen als eine Zeile mit Zahl |
| 1 täglich | Ergebnis | Zustand je Ernährungsweise, markierte Zutatenliste (Signatur-Moment), ein nächster Schritt, „Nächstes Produkt“ |
| 2 Bereiche | Regal | alle Prüfungen nach Zustand, Suche, Merken, Einkaufsliste, Teilen |
| 2 Bereiche | Lexikon | E-Nummern und Zutaten, Filter „Für mich“, Stand der Tabelle |
| 2 Bereiche | Profil | Prüfprofil (Ernährungsweisen, Strenge), Abo, Daten (Export, Löschen), Hilfe |
| 3 Feinheiten | Profil › Prüfprofil › Strittige Punkte | Alkohol als Trägerstoff, Insekten, Meeresfrüchte (Voreinstellung „wie die Strenge“, daher für niemanden nötig) |
Prüfung: Jede Funktion taucht in genau einer Zeile auf. Doppelte Stammplätze heute: Teilen (Ergebnis und Regal) bleibt
als Aktion an beiden Orten, Stammplatz ist das Ergebnis.

### M2. Wege ohne KI (größter Kostenhebel, Lehre 3)
1. Wiedererkennen: schon geprüftes Produkt am Namen (gebaut). Ergänzen: „Erneut ansehen“ ohne neues Foto.
2. Zutaten eintippen oder einfügen: Abgleich ganz auf dem Gerät, ohne KI (neu, klein, nutzt `ReadIngredient.typed`).
3. Lexikon (gebaut, frei).
4. Strichcode über eine freie Produktdatenbank, nur die Nummer wird gesendet (Entscheidung A, Empfehlung ja).
   Grenze: Die Datenbank-Liste kann veraltet sein; Ergebnis dann „laut Datenbank“ (Nr. 38) und Hinweis „Packung prüfen“.

### M3. Kosten je Nutzer und Monat gegen den Abopreis (Lehre 3)
- Gemessene Grundlage bisher nur GainPlate: 0,64 Cent je Foto (ohne Zwischenspeicher-Rabatt). Für Zutatenklar wird
  der Wert in der Messung (12.–16.12.) mit Aufteilung je Aufruf erhoben; bis dahin gilt diese Annahme, nicht als Zahl
  der App.
- Eine Prüfung hat 1 bis 3 Fotos. Annahme im Mittel 1,3 Fotos, also etwa 0,8 Cent je Prüfung.
- Netto-Erlös Jahresabo 19,99 € nach Apples Anteil (15 % im Small Business Program): etwa 1,42 € je Monat.
- Tagesgrenze so, dass ein Vielnutzer kein Minus macht: 5 Foto-Prüfungen am Tag × 30 × 0,8 Cent = 1,20 €. Alle Wege
  ohne KI bleiben unbegrenzt. Vorschlag geht als Entscheidung D an den Fragebogen.
- Ohne Abo nach dem Test: keine KI-Kosten. Frei bleiben Lexikon, Eintippen, Strichcode, Regal, Einkaufsliste, Export.
  Heute: 10 Gratis-Prüfungen dauerhaft. Das widerspricht Lehre 3 und wird mit Entscheidung D ersetzt
  (Empfehlung: 7 Tage Test mit KI, danach nur die freien Wege; großzügig bleibt die App über die freien Wege).

- **Neu 4.12. (Regel des Inhabers 11:37 UTC): KI-Kosten je zahlendem Kunden höchstens 5 % des Monatspreises.** Beim
  Jahresabo 19,99 € sind das etwa 8 Cent im Monat (beim Monatsabo 2,99 € etwa 15 Cent). Mit 0,8 Cent je Prüfung reicht
  das für rund 10 Prüfungen im Monat, die Tagesgrenze 5 (bis 150 im Monat) bräche die Regel um das 15-Fache. Folgen,
  in dieser Reihenfolge:
  1. **Text auf dem iPhone lesen (Apple Vision, kostet nichts) als erster Weg.** Zutatenklar braucht von der KI fast nur
     den gelesenen Text; das Urteil rechnet die App schon selbst. Gelesener Text geht in den gebauten Eintipp-Abgleich.
     Die KI wird nur gefragt, wenn das iPhone die Liste nicht sauber liest oder die Herkunft einer Zutat eingeordnet
     werden soll. Messen: Anteil der Listen, die ohne KI vollständig gelesen werden (Satz „Einstellen“, kostenlos, kein
     Netz).
  2. **Günstigstes Modell zuerst** (Google, Schlüssel vorhanden): ein Aufruf je Modell, Kosten ablesen; bei fast
     gleicher Güte das billigere.
  3. Präzisiert 4.12. 12:04 UTC (Einspruch bis 11.12.): Die 5 % gelten für den Durchschnitt der zahlenden Kunden
     (Obergrenze 5–7 %), nicht je Vielnutzer. Tages- und Monatsgrenze bleiben Notbremse; bis zur Modellwahl am 12.12.
     bleibt 5 am Tag unverändert, danach rechnet der Branchenführer-Strang neu. Der Weg ohne KI senkt den Durchschnitt
     trotzdem und bleibt Hauptweg-Kandidat.

### M4. Prüfsätze für die Foto-Messung (Lehre 2, festgelegt vor der Messung, danach eingefroren)
Je Satz etwa 15 Zutatenlisten mit bekannter Antwort (Wahrheit = Zutatenliste von Hand abgeschrieben und gegen die
Tabelle geprüft). Fotos selbst erstellt oder frei lizenziert, keine fremden Markenfotos im Repo.
- **Einstellen** (darf zum Anpassen dienen): klare Listen, je eine mit Gelatine, E120, E471, Aroma mit Alkohol, Lab.
- **Wertung** (frisch, nie nachstellen): dieselben Zutatenarten auf anderen Packungen.
- **Verdeckt** (nur einmal vor der Freigabe): vom Prüfer gewählt.
- Randfälle in jedem Satz: gewölbte oder spiegelnde Packung, Liste über zwei Seiten (zweites Foto), mehrsprachige
  Liste, kleine Schrift, „kann Spuren enthalten“, Liste abgeschnitten.
- Gezählt wird je Liste: alle Zutaten gelesen (ja/nein), jede kritische Zutat gefunden (ja/nein), Zustand richtig,
  abgeschnittene Liste als „nicht vollständig gelesen“ erkannt. Jeder Satz dreimal, weil dasselbe Foto streut.
- Budget: höchstens 5 €, festes Ende; vorher ein Aufruf zur Kostenhochrechnung (Lehre 3, 2.12.).

### M5. Design-Runde (Premium-Leitfaden)
- Signatur-Moment: die eigene Zutatenliste als Foto mit markierten Zutaten, darunter dieselben Markierungen als Text;
  dasselbe Objekt erscheint klein im Regal.
- Eine Akzentfarbe (Tintenblau) nur für die Hauptaktion; Ampelfarben nur für Zustände; Verlauf auf Haupttasten
  entfernen (Verbotsliste: Verläufe). Gruppierte Listen statt Kartenstapel im Ergebnis prüfen.
- Abnahme: 30 Fragen des Leitfadens, Sperrpunkte 4, 6, 7, 8, 29; Bildfolgen echter Aufgaben (Lehre 4).

## 0. Messlatte 3.0: Freigabetest, Anspruch, Tabellen

### Anspruch (eng und prüfbar)
Wer halal, koscher, vegetarisch oder vegan isst, sieht an einer fotografierten Zutatenliste in unter 30 Sekunden je
Zutat „passt / fraglich / passt nicht“ mit Grund und bekommt für jede fragliche Zutat eine fertige Frage an den
Hersteller, **ohne eine einzige falsche Entwarnung** gegenüber dem Selbstlesen der Liste.

**Stärkste Alternative:** die Liste selbst lesen plus eine kostenlose E-Nummern-Liste (Verbraucherzentrale,
zusatzstoffe-online.de) oder ChatGPT mit Foto. Unter den Apps: Scan Halal / Halal Check (Strichcode-Datenbank). Unser
Vorteil muss sich an genau drei Stellen zeigen: (1) „fraglich“ statt Raten bei Zutaten mit offener Herkunft, (2) die
fertige Herstellerfrage, (3) kein Strichcode nötig, also auch Importware und Marktstand. ChatGPT gibt ein Urteil ohne
festen Maßstab und ohne Profil-Gedächtnis; das ist der Vergleich, den der Freigabetest schlagen muss.

### Freigabetest
- **Erkennbar:** gedruckter Text der Zutatenliste, E-Nummern, Siegel-Abbildungen, „Kann Spuren enthalten“. **Nicht
  erkennbar:** Herkunft einer Zutat, die nicht angegeben ist (Gelatine, Mono- und Diglyceride E471, Aromen, Enzyme,
  Lab), Verarbeitungsweg, Schlachtung, Echtheit eines Siegels, Verunreinigung in der Fabrik.
- **Schluss:** Die App darf sagen, ob die *gedruckten* Zutaten nach der hinterlegten Tabelle und dem gewählten Profil
  passen, fraglich sind oder nicht passen. Sie darf **nie** sagen „ist halal/koscher“ (das ist eine religiöse
  Zertifizierung) und nie aus einer unvollständig lesbaren Liste „passt“ folgern.
- **Sperrfehler (einer sperrt die Einreichung):**
  1. „Passt“ bei einer Liste, die nicht ganz lesbar ist (abgeschnitten, unscharf, Falz).
  2. „Passt“ bei einer Zutat mit offener tierischer Herkunft (Gelatine, E120, E441, E542, E904, E920, Lab, Aroma bei
     „streng“).
  3. „Passt“ bei Schwein, Alkohol als Zutat (halal), Fleisch plus Milch (koscher), Ei/Milch/Honig (vegan).
  4. Das Profil (Religion) verlässt das Gerät.
  5. Ein Foto, das keine Zutatenliste ist, bekommt ein Urteil statt „nicht beurteilbar“.
- **Zielwert:** im verdeckten Freigabesatz (mindestens 20 Etiketten, Antworten nicht von mir festgelegt) 0 Sperrfehler,
  mindestens 90 % der Zutaten richtig gelesen, höchstens 15 % unnötiges „fraglich“. „Nicht beurteilbar, bitte ganzes
  Etikett fotografieren“ zählt als richtiges Ergebnis.
- **Abgesichert im Code (nicht im Foto belegt):** Regel „nicht ganz lesbar ⇒ höchstens fraglich“, Fleisch+Milch,
  Profil wird nie gesendet (Proxy-Test), kein Urteil ohne Zutatenliste. Belegt ist das erst, wenn die KI-Testfotos
  durchgelaufen sind.

### Tabellen
| Tabelle | Quelle | Nutzungsrecht | Geltungsbereich | Stand | Ablauf |
|---|---|---|---|---|---|
| `Resources/Lexicon.json` (96 Einträge: E-Nummern und Zutaten mit Herkunft und Einstufung je Ernährungsweise) | eigene Zusammenstellung aus EU-Zusatzstoffliste (VO 1333/2008, Anhang II) für die Nummern; Herkunft und Einstufung von Zutatenklar nach allgemeinem Fachwissen zusammengestellt, ohne Gewähr; religiöse Einstufung nur als „hängt von Herkunft ab“, keine Fatwa/Hechscher | eigene Texte, keine fremde Datenbank übernommen | EU-Etiketten, Deutsch und Englisch | 2026-11 | 2027-11 (dann neu prüfen; abgelaufen ⇒ Hinweis in der App, Urteil nur noch „fraglich“) |

Offen: fachliche Prüfung der Tabelle durch je eine kundige Person (halal, koscher). Das kostet ggf. Geld und braucht
Niels' Ja; bis dahin gilt die Tabelle als „Stand ohne Fremdprüfung“. Ablauf ist gebaut: `valid_until` in der
Tabelle; nach Ablauf oder ohne Datum gibt kein Produkt mehr „passt“, sondern höchstens „fraglich“ mit Hinweis (Test
`testExpiredTableGivesNoAllClear`).

### Funktionsvergleich (docs/branche/funktionen/Zutatenklar.md) übernommen
1. **Strenge-Fragen je strittiger Zutat** (Nr. 4): gebaut. Im Profil „Strittige Punkte“ mit „Wie Strenge / Für mich in
   Ordnung / Meide ich“ für Alkohol als Trägerstoff, Schellack und Karmin, Meeresfrüchte; nur sichtbar, wenn eine
   passende Ernährungsweise gewählt ist. Wirkt nur auf Einstufungen, die die Tabelle als strittig führt (Schwein bleibt
   „passt nicht“). Keine Rechtsschulen-Namen. Test `testOwnChoiceOnDisputedPoints`.
2. **Einmal-Kauf neben dem Abo** (Nr. 13): offen, Preisentscheidung für Niels (gebündelt).
3. **Familienfreigabe** (Nr. 14): Einstellung in App Store Connect beim Anlegen des Abos; vorgemerkt.
4. **Store-Text:** „Kein Strichcode nötig, weil die echte Liste auf der Packung zählt“ (in APP.md vorgemerkt).
5. Gegenlesen der festen Texte durch je eine Person aus der Gemeinschaft: vorgemerkt für Niels, gebündelt.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die halal, koscher, vegetarisch oder vegan einkaufen und an der echten Zutatenliste sehen wollen,
welche Zutaten passen, welche nicht, und bei welchen die Herkunft unklar ist und was sie dann tun können.

## 2. Die drei stärksten Konkurrenten

Markt gelesen am 2026-11-28: sechs App-Store-Seiten selbst geöffnet (Zahlen von dort, Länder in Klammern). Die Suche
zeigt rund 20 neue KI-Halal-Scanner aus 2025/2026, fast alle mit Wochenabo und wenigen Bewertungen.

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Scan Halal (3,8 Sterne, 2.400 Bewertungen, US) | Bekannteste App, Barcode-Datenbank, zeigt Herkunft der Zutaten (pflanzlich, tierisch, synthetisch) | Nur Barcode; Ärger über Abo-Umstellung ohne Bestandsschutz; Pro 9,99 $/Monat |
| HalalChecker AI (4,8 Sterne, 127 Bewertungen, CA) | Foto der Zutatenliste, nennt E471, Gelatine, Karmin; „Rechtsschule berücksichtigt“ | Urteil „Halal / Haram / Mushbooh“; Wochenabo 2,99 $; Nutzer: „zu teuer“; Monatsgrenze für Gratis-Scans |
| HalalFoodScan (4,5 Sterne, 198 Bewertungen, US) | Barcode plus Zusatzstoff-Scan der Rückseite, Offline-Modus (nur Premium) | Nutzer: „nicht genau, sagte halal bei mushbooh“, „wenn es halal sagt, ist es haram“; Änderungsliste voller Korrekturen falscher Einstufungen; Wochenabo 3,99 $ |

Am Rand: Mustakshif (Barcode, 2,5 Mio. Produkte laut Anbieter, Werbung trotz Abo als Ärger), HalalProof und
Halal Scanner AI (Foto der Liste, Wochenabo 5,99 $ bzw. 4,99 $, 1 bis 2 Bewertungen).

**Was wir daraus lernen (Runde 1):**
- Falsche „halal“-Aussagen sind der Hauptärger. Unsere Antwort: Tabelle auf dem Gerät, „fraglich“ statt Raten, Grund und Herkunft der Einstufung an jeder Zutat.
- Alle sechs fällen ein Urteil („Halal/Haram“). Nur eine nennt Zertifikate als Maßstab. Unser Abstand: kein Urteil, Siegel nur „gesehen“.
- Keine der sechs bietet koscher oder vegan, keine eine vom Nutzer wählbare Strenge, keine eine Frage an den Hersteller. Das sind unsere sichtbaren Vorsprünge.
- Wochenabos und Werbung trotz Abo ärgern. Wir: kein Wochenabo, keine Werbung, Lexikon frei.
- Offline gibt es nur hinter Bezahlung oder als kleine E-Code-Liste. Wir: ganzes Lexikon und Abgleich ohne Netz und frei (nur das Lesen des Fotos braucht Netz).

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Drei Stufen je Zutat: „passt“, „fraglich (Herkunft unklar)“, „passt nicht“, jede mit kurzem Grund | Ergebnis-Foto: Liste der Zutaten, jede mit Stufe und „weil …“ | erfüllt (laut Code). `Rules.swift`, `IngredientCard` in `ResultViews.swift` |
| P2 | Gelesenen Text der Zutatenliste zeigen, auffällige Zutaten darin hervorheben; Text berichtigen und neu prüfen | Ergebnis zeigt den gelesenen Text mit Markierungen; Korrektur ändert das Ergebnis | erfüllt (laut Code). Farbige Zutaten-Kapseln + ganzer Text, `EditTextSheet`, Test `testTextEditKeepsKnownLinesAndTypesNewOnes` |
| P3 | E-Nummern-Lexikon auf dem Gerät: ohne Netz, kostenlos, mit Stand; je E-Nummer Name, übliche Herkunft, Einstufung je Profil | Flugmodus und ohne Abo: E471 nachschlagen liefert Erklärung und „Herkunft kann tierisch oder pflanzlich sein“ | erfüllt (laut Code). 96 Einträge in `Resources/Lexicon.json` (Quelle `tools/make_lexicon.py`), eigener Reiter, Schnellsuche auf dem Start |
| P4 | Profil: halal, koscher, vegetarisch, vegan (auch kombiniert); Strenge einstellbar (zum Beispiel Alkohol als Trägerstoff in Aromen) | Gleiche Zutatenliste ergibt je Profil und Strenge ein anderes, nachvollziehbares Ergebnis | erfüllt (laut Code). Zwei Stufen (übliche Auslegung / streng); Tests `testDemoHalalNormalIsUnclearAndStrictConflicts`, `testAlcoholCarrierDependsOnStrictness` |
| P5 | Siegel auf der Packung nennen als „Siegel gesehen“, nie als eigene Bestätigung | Testfoto mit Siegel: Zeile „Siegel gesehen: …, bitte selbst prüfen“; die Gesamtstufe wird dadurch nicht automatisch gut | erfüllt (laut Code). `SealRow`; Siegel ändern keine Stufe. Kein Testfoto |
| P6 | Unvollständige oder unlesbare Liste ergibt kein gutes Ergebnis, sondern „bitte neu fotografieren“ | Testfotos abgeschnitten oder unscharf: kein „passt“ | erfüllt (laut Code). Teilweise lesbar = höchstens „fraglich“ + Hauptschritt „Neu fotografieren“; unlesbar zählt nicht als Prüfung. Test `testPartialListIsNeverFits`. Keine Testfotos |
| P7 | Bei jedem „fraglich“ oder „passt nicht“: „Fehler melden“ und Hinweis auf Zertifikat, Hersteller oder die eigene religiöse Stelle | Beides steht auf dem Ergebnis-Bildschirm | erfüllt (laut Code). Hinweis und „Fehler melden“ stehen auf jedem Ergebnis (`ReportSheet`: selbst berichtigen oder Hinweis teilen, ohne Foto und Profil) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

Vorläufig: Ob die Konkurrenz das schon bietet, ist nicht geprüft.

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ehrliches „fraglich“ mit dem genauen Grund und einer fertigen Frage an den Hersteller zum Kopieren („Ist das E471 in Produkt X pflanzlich?“) | Bei „fraglich“ gibt es einen Knopf, der einen fertigen Text mit Produktname und Zutat erzeugt; die App baut ihn selbst | erfüllt (laut Code). `MakerQuestion`, `AskMakerSheet` (kopieren, teilen), Erinnerung nach 7 Tagen, Antwort eintragen gleicht neu ab |
| V2 | Einstufung aus einer geprüften Tabelle auf dem Gerät (E-Nummern und häufige Zutaten), nicht aus der KI-Antwort; die KI liest nur | Gleicher gelesener Text ergibt immer dasselbe Ergebnis; ein Test prüft die Tabelle ohne Netz | erfüllt (laut Code). Proxy-Rezept `halal.ts` hat kein Urteilsfeld; 19 Tests. „Geprüft“ heißt bisher: von Claude zusammengestellt, nicht von einer Fachperson gegengelesen |
| V3 | Deutsche Produkte und deutsche Zutatenbegriffe; geht auch bei Importware und auf Reisen, weil kein Barcode nötig ist | Testfotos deutscher und fremdsprachiger Zutatenlisten werden gelesen und eingestuft | teilweise. Deutsche und englische Suchwörter; fremde Sprachen über den von der KI übersetzten Namen. Keine Testfotos |
| V4 | Großzügiger Gratis-Teil: Lexikon ganz frei, tägliche Gratis-Prüfungen | Ohne Abo: Lexikon voll nutzbar, mindestens eine Foto-Prüfung am Tag | teilweise. Lexikon, Hersteller-Frage, Regal frei; 10 Gratis-Prüfungen insgesamt. Tägliche Prüfungen braucht den Kern (Wunsch in `APP.md`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Religiöses Urteil fällen: „ist halal“, „ist koscher“, „haram“, „verboten“, „erlaubt“ | Textsuche DE und EN; bestes Ergebnis lautet „keine fragliche Zutat gefunden“ | erfüllt. Test `testNoReligiousRulingInTexts` sucht in allen Texten |
| F2 | Eine einzige Auslegung als Wahrheit ausgeben | Strenge-Einstellungen vorhanden; bei strittigen Zutaten steht „wird unterschiedlich gesehen“ | erfüllt (laut Code). Strittige Regeln in der Tabelle markiert; Lexikon zeigt „üblich: … · streng: …“ |
| F3 | Beim Profil koscher so tun, als reiche die Zutatenliste | Koscher-Ergebnis trägt immer den Satz, dass Herstellung und Aufsicht zählen und nur ein Siegel das belegt | erfüllt (laut Code). Satz auf jeder Koscher-Karte, im Fragebogen und auf der Profil-Seite; Fleisch mit Milch ergibt „passt nicht“ |
| F4 | Die Grundfunktion ganz hinter die Bezahlschranke legen | Siehe V4 | erfüllt |
| F5 | „Nichts gefunden“ bei unlesbarer Liste als „passt“ zeigen | Siehe P6 | erfüllt (laut Code) |
| F6 | Respektlose oder klischeehafte Bild- und Wortwahl | Durchsicht der Texte und Bilder; sachlich und neutral, für alle vier Profile gleich | erfüllt (laut Code). Buchstaben-Zeichen H/K/VG/V, Tintenblau/Bernstein, keine religiösen Symbole. Bildschirmfotos stehen aus |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Prüfung läuft vollständig vor jeder Bezahlseite.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Statt einer Zahl: Stufe je Zutat plus Sicherheitsstufe („ganze Liste gelesen / teilweise / nicht lesbar“).
- **A8:** Siehe P1.
- **A9:** Gleiches Foto, gleiches Ergebnis: gelesenen Text speichern, Einstufung aus der Tabelle (V2).
- **A10:** Siehe P6; abgelehnte Fotos zählen nicht als Gratis-Auswertung.
- **A11:** Siehe P2; Profil oder Strenge ändern gleicht sofort neu ab, ohne neues Foto.
- **A12 ⛔:** Nie mehr behaupten, als auf der Packung steht. Herkunft steht oft nicht drauf: dann „fraglich“.
- **A13:** Tabelle mit Quelle und Stand; „aus der Tabelle“ und „von der KI vermutet“ getrennt. Die Quellen legt
  der App-Strang vor dem Bau fest und prüft sie selbst; hier wird keine erfunden.
- **A14:** Ein Hauptschritt („Hersteller fragen: Frage kopieren“, „Auf ein Siegel achten“).
- **A15:** Verlauf und Merkliste geprüfter Produkte. Keine künstlichen Serien.
- **A16:** Lexikon, Abgleich und Hersteller-Frage entstehen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Das Profil verrät die Religion und ist besonders schützenswert: Es bleibt auf
  dem Gerät und wird nicht mitgeschickt (möglich, weil der Abgleich auf dem Gerät läuft).
- **A18:** Der Fragebogen ist das Profil (Ernährungsweise, Strenge); mehr Fragen braucht es nicht.
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; sichtbar anders als Spurenfrei, mit dem die App technisch
  am meisten teilt. Das Lexikon ist hier das klarste eigene Merkmal und muss ohne Bezahlen sichtbar sein.
- **B2.1:** Siehe P2. **B2.2:** Stufen mit Grund; „fraglich“ sagt, worauf es ankommt. **B2.3:** Siehe P7.
  **B2.4:** Trifft nicht zu (keine begrenzte Lebensphase).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf mit bis zu vier Fotos, Profil-Grundgerüst.
- Weitere Sprachen (Türkisch, Arabisch, Indonesisch) erst später; Arabisch braucht Schreibrichtung von rechts nach
  links, das wäre ein Wunsch an den Kern.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Kein religiöses Urteil, sondern „passt / fraglich / passt nicht“ mit Grund (P1, F1, F2, F3).
2. Einstufung aus geprüfter Tabelle auf dem Gerät, gelesener Text sichtbar und berichtigbar (V2, P2, A9).
3. „Fraglich“ führt zu einem Schritt: fertige Frage an den Hersteller (V1, A14).
4. E-Nummern-Lexikon frei und ohne Netz, dazu tägliche Gratis-Prüfungen (P3, V4).
5. Markt nachrecherchieren, bevor bewertet wird: Die Konkurrenz ist bisher unbekannt (Abschnitt 2).

## 9. Widersprüche zum Steckbrief

- **„Foto der Zutatenliste“ ist wohl kein Alleinstellungsmerkmal.** Die Suche zeigt mehrere neue KI-Halal-Scanner mit
  genau dieser Idee, und Mustakshif hat laut Vorwissen einen Zutaten-Scan. Vorschlag: Der Vorsprung liegt in V1 und
  V2 (ehrliches „fraglich“ mit Hersteller-Frage, geprüfte Tabelle statt KI-Meinung) und im freien Lexikon.
- **Koscher lässt sich aus der Zutatenliste nur schwach beurteilen** (Herstellung und Aufsicht stehen nicht drauf).
  Vorschlag: Das Koscher-Profil findet nur offensichtlich unpassende Zutaten, sagt das deutlich und verweist auf das
  Siegel. Im Store-Text nicht mit „Koscher-Check“ werben, sondern mit „Zutaten prüfen“.
- **Steckbrief nennt Bezahlen nicht; die (dünnen) Hinweise sprechen gegen eine harte Schranke.** Vorschlag: V4.
- Der Steckbrief nennt das Profil „halal, koscher, beides“. Der Marktbericht ergänzt vegetarisch und vegan; das passt
  zum Zweck im Steckbrief und ist hier aufgenommen.

## 10. Punktzahl (Runde 1, streng nach Messlatte 1.2)

**Nur am Code gemessen.** Zum Zeitpunkt der Bewertung gab es keine Bildschirmfotos, keinen Rundgang im Simulator und
keine Testfotos gegen die KI. Was nur am Bild zu prüfen ist, zählt höchstens „teilweise“.

- Teil A (40): **28,6** (30 von 42 Einzelpunkten)
- Teil B2 (20): **20,0** (B2.1, B2.2, B2.3 erfüllt; B2.4 passt nicht auf diese App und zählt nicht)
- Eigenes Soll (40): **37,6** (17 Punkte: 15 erfüllt, 2 teilweise)
- **Summe: 86,2.** Trotzdem **nicht einreichbar**: Sperrpunkte A3, A4, A12, A19, A20, A21 sind nicht voll belegt.

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Fragen → Prüfprofil → App, 10 Gratis-Prüfungen, Bezahlseite erst danach (`planThenMain`) |
| A2 | teilweise | Preis auf der Prüfprofil-Seite direkt nach dem Fragebogen, aber nur, wenn Apple die Preise schon geladen hat |
| A3 ⛔ | teilweise | Kern: kein Abbuchungstag als Datum; kein Foto |
| A4 ⛔ | teilweise | Kein Wochenabo eingerichtet; Darstellung der Bezahlseite ohne Foto nicht geprüft |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern: „Abo verwalten“ nur bei aktivem Abo |
| A7 | erfüllt | Stufe je Zutat + Lesbarkeit („ganze Liste / teilweise“) + Herkunft der Einstufung |
| A8 | erfüllt | „Weil: …“ bei jeder auffälligen Zutat |
| A9 | erfüllt | Gelesener Text gespeichert, Abgleich aus der Tabelle, Test `testSameTextSameResult` |
| A10 | teilweise | Unbrauchbare Fotos zählen nicht (`countsAsScan`); keine Testfotos |
| A11 | erfüllt | Text berichtigen, „Ich weiß mehr“, Profil ändern gleicht sofort neu ab |
| A12 ⛔ | teilweise | Regeln laut Code streng (unbekannt = fraglich, teilweise lesbar = höchstens fraglich); ohne Testfotos nicht belegt |
| A13 | erfüllt | Stand und Quelle der Tabelle; „Tabelle / Packung / deine Angabe / KI-Vermutung“ an jeder Zutat |
| A14 | erfüllt | Karte „Dein nächster Schritt“ mit genau einem Hauptschritt |
| A15 | erfüllt | Regal mit Verlauf, Merkliste, „Warten auf Antwort“, Erinnerung nach 7 Tagen |
| A16 | erfüllt | Tabelle, Abgleich und Hersteller-Frage auf dem Gerät |
| A17 | teilweise | Ehrlicher Satz auf der Prüfprofil-Seite und vor der Kamera; Profil wird nie verschickt. Kein Export des Regals |
| A18 | erfüllt | Begrüßung + zwei Fragen, beide verändern das Ergebnis |
| A19 ⛔ | offen | CI und Bildschirmfotos standen zum Zeitpunkt der Bewertung noch aus |
| A20 ⛔ | teilweise | Eigene Zeile aus `docs/VARIANTEN.md`, eigene Ansichten (Lexikon, Regal, Prüfprofil); Fotovergleich mit Spurenfrei steht aus |
| A21 ⛔ | offen | Zustimmung fehlt im Kern (Wunsch in `APP.md`) |

### Neue Marktfunde (Runde 3) eingearbeitet

- Versteckte tierische Herkunft prüfen: Kern der App (Tabelle mit „kann tierisch sein“, Frage an den Hersteller).
- Mehrere Gratis-Scans: 10 Prüfungen frei, Lexikon und Regal immer frei.
- Keine Werbung: Zutatenklar hat keine Werbung (Datenschutzseite).

**Hinweis Messlatte 2.1/2.2:** „Steht im Code“ zählt nicht mehr als erfüllt. Die Zahl 86 oben ist deshalb überholt
und wird neu berechnet, sobald die Belegfotos aus der CI vorliegen. Erwartung ehrlich: deutlich niedriger.

## 11. Nächste Runde (in dieser Reihenfolge; nachrangig, höchstens ein Mac-Lauf je Runde, erst nach Wiederwert)
- **Nr. 38 (keine Scheinzahlen) — erledigt in Runde 6:** Zutatenklar schätzt keine Größen aus dem Foto; die Zahl der Zutaten ist gezählt,
  nicht geschätzt. Offen ist nur die Herkunft einer Zutat, die nicht in der Tabelle steht und die die KI einordnet: Sie muss
  in Ergebnis, Bildkarte, Text-Export und Herstellerfrage als Vermutung erscheinen („laut KI vermutlich …“), nie als
  Tatsache. Dazu ein Test. Kein eigener Lauf, in der nächsten Runde mitnehmen.

1. **Nachfragen zum Ergebnis (Nr. 32):** gebaut mit Kern-Aufruf `followUp` und Rezept `halal-frage` (Proxy-Tests grün, Swift wartet auf den Mac-Lauf). Mit echtem Guthaben einmal an 5 Zutaten prüfen (Gelatine, E471, Aroma mit Alkohol, Karmin, Lab): kein religiöses Urteil, Antwort passt zur Zutat.
2. Freigabetest und Direktvergleich mit ChatGPT (Nr. 24): ruht nach Nr. 36 bis vor dem Einreichen (keine bezahlten Vergleiche in der Testphase). Foto-Tests nur nach Änderungen an Rezept oder Antwort-Verarbeitung, kleiner Satz, günstiges Modell.
3. Tipper und Zeit bis zum Ziel am Gerät messen (Rundgang über `qa/anfrage.txt`, sparsam).
4. Tabelle erweitern (häufige „KI-Vermutungen“ aus den Testfotos) und fachkundig gegenlesen lassen (nur mit Niels' Ja).
5. Nach Kern-Update: Sammelzweig einmischen (7 Tage in Beispielpreisen ab 20e9033), `sampleYearlyPrice: 19.99, sampleMonthlyPrice: 2.99` setzen, sobald der Kern-Schub (77a6a79) im Sammelzweig ist; tägliche Gratis-Prüfungen (V4).

**Nr. 37 (unsicher bleibt unsicher):** Startseite, Regal, Regal-Export und „Ergebnis teilen“ lesen alle `Rules.product`/`Rules.overall`; Produkt-Gründe (Liste unvollständig, Tabelle abgelaufen) stehen auch im Export. Fester Testfall `testUncertainResultStaysUncertainEverywhere` (gebaut, wartet auf den nächsten Mac-Lauf).

Muster aus der Wiederwert-Prüfung (gelten für alle): Beispiel-Einträge mit echten Fotos statt Platzhalter-Symbolen
(Regal, Beispielergebnis); der schwebende Knopf darf den Hauptknopf nicht doppeln (auf „Prüfen“ steht schon die große
Karte „Zutaten prüfen“, dort den schwebenden Knopf ausblenden oder die Karte anders gestalten).

## 12. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut; Marktdaten fehlen |
| 1 | 2026-11-28 | 86 nach 1.2 (nur Code, überholt) | App gebaut: Tabelle auf dem Gerät, Hersteller-Frage, Lexikon, Regal, Text berichtigen, kein Wochenabo |
| 3 | 2026-11-28 | 76,8 nach 3.0 (Gegenprüfung) | Mängel der Gegenprüfung behoben: Tintenblau in dunkler Ansicht heller (Knöpfe und Links lesbar), Inhalte unter dem schwebenden Knopf frei, Bezahlseite nennt Freies nicht mehr als Abo-Vorteil, Ergebnis zeigt Stand und Ablauf der Tabelle. Offen: Freigabetest mit Fotos, neue Belegfotos |
| 4 | 2026-11-29 | (wartet auf Gegenprüfung nach 3.2) | Vorlagen-Blatt vollständig: Nachfragen zu einer Zutat ohne Foto und ohne Profil, Regal-Suche, Ergebnis teilen, Nr. 37 mit Testfall, kein doppelter Prüfen-Knopf, Beispielpreise 19,99/2,99 |
| 5 | 2026-11-29 | (wartet auf Gegenprüfung, Urteil 1 Abschnitt E) | Urteil Runde 1 umgesetzt: eigener Zustand „nicht vollständig gelesen“ in Ergebnis, Regal, Start, Teilen, Einkaufsliste (Test); Begrüßung mit echtem Beispiel; „Nächstes Produkt“ mit offener Kamera; schon geprüftes Produkt am Namen erkannt (mit Datum, Test); Regal mit Packungsbild, ohne schwebenden Knopf; Prüfprofil-Seite kurz mit „Genauer“; Lexikon schreibt Einstufung aus, „Für mich“ vorgewählt; zweites Foto bei abgeschnittener Liste; Teilen als Bildkarte mit Datum und Tabellenstand; Einkaufsliste aus gemerkten Produkten; Ergebnis-Fotos für passt nicht, fraglich, unvollständig |
| 6 | 2026-11-29 | 83,2 nach Urteil 1 (Gegenprüfung hebc7k 65e15551) | Restpunkte 3–5 des Prüfers und Nr. 38: Nachfragen mit fester Antwort und an den fünf Testzutaten getestet (ohne Guthaben); Fotos von Einkaufsliste und Teilen-Karte; „Die ersten 10 Prüfungen sind gratis“, „1 Zutat“; KI-Einordnung überall als „laut KI vermutet“ (Ergebnis, Export, Karte, Test) |
| 7 | 2026-11-29 | 84,6 nach Gegenprüfung a0954ab9 | A12: Schild in Regal, Start und Einkaufsliste heißt jetzt „nichts Fragliches gefunden“ statt „passt“, wie die Gruppen-Überschrift (Test). Offen: verdeckter Freigabe-Satz (braucht Guthaben) |
| 8 | 2026-11-29 | 84,6 (Gegenprüfung hebc7k 5929a9bb) | A12: auch die Stufe je Zutat und je Ernährungsweise heißt „nichts Fragliches“ statt „passt“ (Ergebnis, Lexikon, „damals …“, Export); Test |
| 9 | 2026-11-30 | 85,6 (Gegenprüfung hebc7k 449ce675) | A12-Rest: Begrüßungssatz ohne „passt“; Test prüft alle Texte beider Sprachen auf ein pauschales „passt“/„fits“ |
