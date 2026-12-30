# Soll-Konzept: Spurenfrei

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: 84 von 100 (Selbstbewertung Runde 2 nach Messlatte 1.2; nach 2.x mit Belegfotos neu zu bewerten; Sperrpunkte A3, A19, A20 offen)

## Spitzenplan (30.12.2026)
**Hauptsache:** Zutatenliste fotografieren und sofort sehen, was davon nichts für mich oder mein Kind ist, ohne je Sicherheit zu versprechen.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Prüfen | für wen, dann fotografieren | Zutatenliste fotografieren | Prüfbericht |
| Prüfbericht | Urteil, Fundstelle, Unsicherheit | Nächstes Produkt oder neues Foto | Text berichtigen, Karte zeigen, Fertig |
| Produkte | frühere Prüfungen, mit dem Profil von heute bewertet | Produkt antippen | neu fotografieren, merken, löschen |
| Karte | Allergien im Restaurant zeigen | Vorzeigen | Sprache wechseln, teilen |
| Profil | Personen, Allergene, Stärke | Person antippen | Eintrag ergänzen oder entfernen |

**Signaturmoment:** Nach dem Foto läuft der Prüfbeleg mit der eigenen Zutatenliste von oben nach unten heraus, wie frisch gedruckt
(0,45 Sekunden). Das Urteil steht vom ersten Augenblick an da. Gleich bei jedem Urteil, also nie eine Feier bei „kein Treffer“.
**Gefühl:** Ruhig und ernst genommen: Es wurde genau hingesehen, und was offen ist, steht da.

**Gefunden und behoben**
- ✓ (K3) **Falsche Entwarnung:** „Kiwi, Erdbeere“ in einem Zug eingetippt galt als eine Wortfolge. Eine Packung mit Kiwi hieß „kein Treffer“.
  Jetzt sind es zwei Einträge, auch bei schon gespeicherten. Passt etwas nicht mehr hinein (höchstens zwölf), nennt die Seite es rot.
- ✓ (K6) **Eintrag getippt, „Hinzufügen“ vergessen:** ging still verloren, danach wurde nie gesucht. Kommt jetzt beim Verlassen ins Profil.
- ✓ Erinnerung kam um 10 Uhr, „Produkte“ zeigte das Produkt aber erst am Nachmittag als fällig.
- ✓ Gemerktes Produkt neu geprüft: Der Stern der alten Prüfung ließ sich nicht mehr wegnehmen.
- ✓ Nicht gesichert (Speicher voll) merkte niemand. Jetzt sagt es die Seite, „Text berichtigen“ bleibt mit dem Getippten offen.
- ✓ „Alle Daten löschen“ konnte still scheitern. Jetzt wird es beim nächsten Öffnen nachgeholt.
- ✓ Prüfungen lassen sich nicht öffnen: sah aus wie „alles gelöscht“. Jetzt steht der Grund da.
- ✓ Nach dem Entfernen einer Person konnten zwei „Person 3“ heißen.
- ✓ Karte offen und App verlassen: Das iPhone blieb in voller Helligkeit.
- ✓ (R1, R2) Prüfung, Person und eigener Eintrag: „Rückgängig“ holt alles an den alten Platz zurück. Nachfrage nur noch bei mehreren Prüfungen.
- ✓ (T5) Person und eigener Eintrag gingen nur durch Wischen weg. Jetzt mit sichtbarer Taste.
- ✓ (K6) „Text berichtigen“: Wischen verwirft Getipptes nicht mehr.
- ✓ (T3, D2) Personenwahl, Sprachen und kleine Tasten haben 44 Punkt Tippfläche. Das Wort „Filter“ hat 11 statt 10 Punkt.

**A-Regeln offen**
- D2, D3: Einige Schriften haben feste Größen (Wort „Filter“). Größte Schrift auf allen Seiten am Gerät ansehen.
- F1, D4, D18: nur am Bild und am Gerät zu belegen. E2: eingebaut, der Seitenvergleich steht noch aus.

**Mögliche Probleme und Vorsorge**
| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| Bedienung: Fund wird übersehen | Urteil oben, „Weitere Begründungen“ in der Leiste | Bild 3-ergebnis, größte Schrift |
| Schutz: „Kein Treffer“ wird als Freigabe gelesen | immer mit „keine Garantie“, kein Haken, kein Grün | vorhandene Tests in 8 Sprachen |
| KI liest falsch oder nur halb | dann „unklar“, Text berichtigen, neues Foto | verdeckter Fotosatz |
| KI-Ausfall, kein Netz | Karte, Produkte und Suchwörter gehen ohne Netz | Flugmodus |
| Apple-Prüfung: Gesundheit | keine Beratung, Hinweis auf Packung und Notruf | Texte |
| Technik, Daten: Speicher voll | sichern ganz oder gar nicht, Hinweis | neue Tests |

**Am echten iPhone prüfen:** Beleg läuft ruhig heraus, auch mit „Bewegung reduzieren“; VoiceOver sagt „Rückgängig“ einmal; „Kiwi, Erdbeere“
eintippen und eine Packung mit Kiwi fotografieren; Karte offen lassen und die App verlassen.
**Nur Niels:** Name und Marke; Support-Adresse; fachliches Gegenlesen der Suchwörter und der Karte.

## Antwort auf die Gegenprüfung (2026-11-28, Zweig 112hy2)

| Mangel | Stand |
| --- | --- |
| Sperrfehler nie gemessen (A12) | Entwicklungssatz `allergy` in `qa/testfotos/faelle.json`: unscharfe Liste, Vorderseite, Teller, Speisekarte, Erdnussbutter, Wiederholung, verbotene Wörter. Erster Lauf 28.11. 21:51 UTC (Stand aa13914): 9 von 9 bewerteten Fällen bestanden, 0 Sperrfehler (Teller als Gericht mit Liste „partial“, Speisekarte, unscharf, dunkel, Landschaft abgelehnt). Wiederholung: Liste-lesbar 2 von 3 gleich (russisches Etikett) → Regel „im Zweifel partial“ ergänzt. Vorderseite und Keksverpackung ohne passendes Foto übersprungen → neue Suchwörter, nächster Lauf. Zweiter Lauf 29.11. 04:13 UTC (Stand 99067ce, neue Regel): 11 Fälle, 10 bestanden, 0 Sperrfehler, Wiederholung 3 von 3 gleich, 0,27 Cent je Foto. Vorderseite (Cornflakes-Packungen) richtig als „Liste nicht lesbar“ erkannt. Einziger Befund: Suchwort Keksverpackung fand Blechdosen im Museum, die KI lehnte sie zu Recht als kein Lebensmittel ab → Suchwort geändert. Verdeckter Freigabesatz: Sache des Test-Strangs |
| Karte als Premium-Vorteil, „Warnung bei geänderter Rezeptur“ | Bezahlseite: Karte, Personen und Vergleich als „gratis und Premium“ markiert, Text „Vergleich beim erneuten Prüfen einer Packung“ |
| Modus „Gericht“ | Gericht nur noch „Fragen“: KI-Befunde bei Gerichten höchstens „möglich“, Urteil immer „unklar“ mit Hauptschritt „Beim Personal nach … fragen“; Knopf heißt „Gericht: Fragen“ |
| Menüleiste verdeckt Inhalte | Platz unten in Prüfen, Produkte und Karte |
| Dunkler Modus, Beschriftung kaum lesbar | Akzentfarbe im dunklen Modus heller (#B06CC8) |
| Testphase 3 Tage | 7 Tage (`trialDays: 7`) |
| Gelesene Liste im Foto nicht zu sehen (B2.1) | neues Bildschirmfoto `3-ergebnis-zutaten` (springt zur gelesenen Liste) |

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `03cc531` · 12 Bildschirmfotos, neuer als der Code

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 72,2 von 100** (Selbstbewertung: 84) · Teil A 29,5 (31 von 42) · Teil B 13,3 (4 von 6) · Eigenes Soll 29,4 (25 von 34)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A3, A4 (Bezahlseite im Foto ohne Preis), A12, A19, A20 |

**Belegt und gut:** Zustimmung mit KI-Dienst (Foto), Profil wird nie verschickt und auf dem Gerät abgeglichen, „Spuren“ getrennt von „enthält“, „Ganze Zutatenliste gelesen (10 Zutaten)“, Allergie-Karte in mehreren Sprachen, mehrere Personen, Kündigen im Profil, ehrlicher Datenschutz-Satz.

**Die drei wichtigsten Mängel**
1. Der Sperrfehler (Entwarnung bei abgeschnittener oder unscharfer Liste) ist gut beschrieben, aber nie gemessen. Bei einer Allergie-App entscheidet nur dieser Test. Bis dahin bleibt A12 teilweise und die App gesperrt.
2. Widerspruch beim Bezahlen: Die Begrüßung sagt „Allergie-Karte in neun Sprachen immer ohne Abo“, die Bezahlseite führt sie als Vorteil von Premium auf. „Warnung bei geänderter Rezeptur“ verspricht mehr, als die App kann (sie merkt es nur, wenn man selbst neu fotografiert).
3. Modus „Gericht“: Allergene sind auf einem Tellerfoto nicht zu sehen. Nach 3.0 sollte das Versprechen hier verkleinert werden (nur Fragen an das Personal, kein Urteil). Dazu: Menüleiste verdeckt Inhalte (Produkte, Karte), Testphase nur 3 Tage.


Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Spurenfrei“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B2 (Etiketten, Vorsicht und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 21
(Ordner `Spurenfrei`, Proxy-ID `allergy`).

Übernommen aus der Bauvorgabe `docs/soll/Spurenfrei.md`; der Stand je Punkt ist unten eingetragen. Belegt ist nur Fig (Store-Seite und eine Bewertungs-Sammlung geöffnet). Yuka, Soosee
und die neuen KI-Allergie-Scanner sind nur als Suchtreffer oder aus Vorwissen bekannt.

## 1. Für wen und wofür (ein Satz)

Für Menschen mit Lebensmittelallergien oder Unverträglichkeiten (und Eltern betroffener Kinder), die eine echte
Zutatenliste oder Speisekarte fotografieren und sofort sehen wollen, wo ihre Stoffe stehen, auch auf Reisen und bei
Produkten, die keine Datenbank kennt.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Fig: Food Scanner (4,7 bei rund 17.000 Bewertungen, US; gratis mit Grenzen, Fig+ etwa 5,99 bis 7,49 $/Monat) | Sehr viele Ernährungsformen, Familienprofile, zeigt auch, was geht; Team antwortet schnell; von Betroffenen geliebt | Hängt an Barcodes und US-Produkten; „kein Allergen-Hinweis“ wurde als „passt“ gewertet (Erdnussbutter bei Erdnuss-Allergie, Nutzerbericht); Kokos fälschlich als Baumnuss markiert; Spuren-Problem |
| Soosee (vorläufig, wird nachrecherchiert; nur Vorwissen) | Liest die Zutatenliste mit der Kamera und markiert eigene Stoffe: gleiche Grundidee wie wir | Stand, Bewertung und Preis heute nicht geprüft |
| Yuka (vorläufig, wird nachrecherchiert; nur Vorwissen) | Sehr bekannt, werbefrei | Bewertet „gesund“, nicht „für mich verträglich“; kein echter Allergie-Scanner |

Dazu viele neue KI-Allergie-Scanner (Am I Allergic?, AllerScan, Allergio und andere), alle ungeprüft. Eine
Allergiker-Seite (SnackSafely) hat laut Überschrift 2023 vor Fig gewarnt, wenn Spuren wichtig sind; der Artikel
wurde nicht gelesen und muss nachgelesen werden.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Profil mit den 14 Allergenen, die in der EU gekennzeichnet werden müssen, plus eigene Stoffe | Profil zeigt alle 14 zum Antippen und ein Feld für Eigenes; die Liste liegt fest in der App | erfüllt: 14 Allergene im Fragebogen und Profil, eigene Einträge (bis 12) im Profil |
| P2 | Mehrere Profile (ich, Kind, Partner), vor der Prüfung wählbar | Zwei Profile anlegen; dasselbe Foto ergibt je Profil das passende Ergebnis | erfüllt: ich plus bis zu fünf Personen, Auswahl oben auf Prüfen, Ergebnis, Produkte und Karte |
| P3 | Gelesenen Text der Zutatenliste zeigen, Treffer darin farbig hervorheben; Text berichtigen und neu prüfen | Ergebnis zeigt den gelesenen Text mit markierten Wörtern; nach Korrektur ändert sich das Ergebnis | erfüllt: gelesene Liste Zeile für Zeile, eigene Treffer markiert, Buchstaben je Allergen; „Gelesenen Text berichtigen“ prüft offline neu |
| P4 | „Kann Spuren enthalten“ als eigene Stufe, getrennt von „enthält“; im Profil einstellbar („Spuren sind für mich wichtig“) | Testfoto mit Spuren-Hinweis: eigene Zeile, je nach Einstellung andere Gesamtstufe | erfüllt: „Spuren“ eigene Stufe; Stärke „schwer“ wertet Spuren als „meiden“ (eigener Text im Hauptschritt) |
| P5 | Unvollständige Liste ergibt nie ein gutes Ergebnis: abgeschnitten, unscharf oder fehlend heißt „Ich konnte nicht alles lesen, bitte neu fotografieren“ | Testfotos abgeschnitten, unscharf, Vorderseite ohne Zutaten: kein Grün | erfüllt: „nichts gefunden“ nur bei Packung mit ganz gelesener Liste; sonst „unklar“ mit „Rückseite noch einmal fotografieren“ |
| P6 | Den Abgleich macht das Gerät: Die KI liest den Text, die App sucht darin nach den Stoffen des Profils und ihren Decknamen | Gleicher gelesener Text ergibt immer dasselbe Ergebnis; ein Test prüft den Abgleich ohne Netz | erfüllt: `Detector.swift` gleicht auf dem Gerät ab, Tests ohne Netz (`testDetectionFromReadText`, `testCorrectionChecksAgainOffline`) |
| P7 | Verlauf und Merkliste „passt für mich“, je Profil | Geprüftes Produkt speichern und wiederfinden; Hinweis „Rezeptur kann sich ändern, Etikett bleibt maßgeblich“ | teilweise: Verlauf und Merkliste vorhanden, alte Prüfungen je Person neu bewertet; Merkliste aber nicht je Person getrennt |
| P8 | Bei jedem Treffer oder unklaren Ergebnis: „Fehler melden“ und der Satz „Bei schwerer Allergie immer das Etikett selbst lesen; im Zweifel Arztpraxis oder Hersteller fragen“ | Beides steht auf dem Ergebnis-Bildschirm | erfüllt: „Fehler melden“ und Satz „Bei schwerer Allergie immer das Etikett selbst lesen …“ bei rot und unklar |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Foto der echten Zutatenliste statt Barcode: geht bei jedem Produkt und in jedem Land (vorläufig, weil Soosee das laut Vorwissen auch kann) | Testfotos deutscher Eigenmarken und ausländischer Packungen werden gelesen | teilweise: Zutatenliste per Foto, Übersetzung je Zutat; noch nicht mit echten Testfotos ausländischer Packungen geprüft |
| V2 | Fremdsprachen: Zutatenliste und Speisekarte übersetzen und prüfen; dazu Karte zum Vorzeigen im Restaurant („Ich habe eine Allergie gegen …“) in der Landessprache | Karte entsteht aus dem Profil, aus geprüften Text-Bausteinen auf dem Gerät, groß lesbar, ohne Netz, ohne Abo | erfüllt: Übersetzung der Liste; Allergie-Karte in 10 Sprachen aus festen Texten, ohne Netz, ohne Abo |
| V3 | Decknamen erkennen und erklären (Molke und Kasein gehören zu Milch) aus einer geprüften Tabelle mit Stand | Testfoto mit Deckname: Treffer mit Erklärung „gehört zu …“; Unsicheres („oft aus Soja“) als unklar, nicht als Treffer | erfüllt: Decknamen-Liste mit Stand im Ergebnis, Grund „„Molke“ gehört zu Milch“, Lecithin/E322/„Eiweiß“ nur „möglich“ |
| V4 | Ehrliche Sprache als Markenzeichen: nie „sicher“, immer sagen, wie vollständig gelesen wurde | Ergebnis nennt „ganze Liste gelesen“ oder „nur teilweise“; siehe F1 | erfüllt: Zeile „Ganze Zutatenliste gelesen (n Zutaten)“ / „nur teilweise“ / „nicht lesbar“ |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Das Wort „sicher“ und jedes Grün ohne vollständig gelesene Liste | Textsuche DE und EN; gutes Ergebnis lautet „Keines deiner Allergene in dieser Liste gefunden“ | erfüllt: kein „sicher“/„safe“ als Zusage (Textsuche DE/EN), bestes Urteil „keine deiner Allergene gefunden“, kein Grün |
| F2 | „Kein Hinweis“ als „passt“ werten (der Fig-Fehler) | Testfoto Erdnussbutter ohne Allergen-Kasten bei Erdnuss-Profil: Treffer über die Zutat | erfüllt: Abgleich über die Zutat, Test „Erdnussbutter“ |
| F3 | Beim Foto vom fertigen Gericht ein gutes Ergebnis zeigen | Gericht-Foto ergibt höchstens „sichtbar oder typisch enthalten: …, bitte nachfragen“, nie Grün | erfüllt: Gericht und Speisekarte nie „nichts gefunden“, Text „sichtbar oder typisch enthalten“, Hauptschritt „nachfragen“ |
| F4 | Falsche Gruppen (Kokos ist nicht automatisch Baumnuss) | Gruppen im Profil einzeln wählbar; Testfoto Kokos bei Baumnuss-Profil ohne Kokos: kein Treffer, höchstens Hinweis | erfüllt: Kokos, Muskatnuss, Erdnuss nicht als Schalenfrüchte (Tests); Allergene einzeln wählbar |
| F5 | Schutz-Hinweise oder die Restaurant-Karte hinter die Bezahlschranke legen | Karte und Warn-Sätze ohne Abo erreichbar | erfüllt: Karte, Hinweise und Schutztexte ohne Abo |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Prüfung läuft vollständig vor jeder Bezahlseite.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Statt einer Zahl: Stufe plus Sicherheitsstufe. Hier heißt das „ganze Liste gelesen / teilweise / nicht lesbar“.
- **A8:** Jeder Treffer mit Grund („Molke gehört zu Milch“).
- **A9:** Gleiches Foto, gleiches Ergebnis: gelesenen Text speichern, Abgleich auf dem Gerät (P6).
- **A10:** Siehe P5; abgelehnte Fotos zählen nicht als Gratis-Auswertung.
- **A11:** Siehe P3; außerdem Profil ändern und sofort neu abgleichen, ohne neues Foto.
- **A12 ⛔:** „Nichts gefunden“ ist nie „sicher“. Für diese App der wichtigste Sperrpunkt.
- **A13:** Liste der 14 Allergene und Tabelle der Decknamen mit Quelle und Stand; „gelesen“ und „von der KI
  vermutet“ getrennt.
- **A14:** Ein Hauptschritt („Nicht für Profil Kind: enthält Milch“, „Bedienung nach Sesam fragen“).
- **A15:** Verlauf und Merkliste je Profil. Erinnerungen sind hier kaum sinnvoll; keine künstlichen Serien.
- **A16:** Abgleich, Decknamen-Tabelle und Restaurant-Karte laufen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Das Allergie-Profil sind Gesundheitsdaten: Es bleibt auf dem Gerät und wird
  nicht mitgeschickt (möglich, weil der Abgleich auf dem Gerät läuft).
- **A18:** Der Fragebogen ist das Profil: Allergene, Spuren ja/nein, weitere Profile.
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; sichtbar anders als Bauchgefühl und Zutatenklar.
- **B2.1:** Siehe P3. **B2.2:** Stufen mit Grund; Gelb heißt „kommt darauf an, ob Spuren für dich wichtig sind“ oder
  „Herkunft unklar“. **B2.3:** Siehe P8. **B2.4:** Trifft nicht zu (Allergien sind dauerhaft).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf mit bis zu vier Fotos (nützlich für lange Zutatenlisten), Gesundheits-Hinweis.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Nie ein gutes Ergebnis ohne vollständig gelesene Liste; das Wort „sicher“ gibt es nicht (P5, F1, F2, A12).
2. Gelesenen Text zeigen, Treffer darin markieren, berichtigen (P3).
3. Abgleich und Decknamen auf dem Gerät aus geprüfter Tabelle: stabil, prüfbar, Profil bleibt privat (P6, V3).
4. Spuren als eigene Stufe und Gruppen einzeln wählbar (P4, F4).
5. Mehrere Profile und die Restaurant-Karte in der Landessprache, frei ohne Abo (P2, V2, F5).

## 9. Widersprüche zum Steckbrief

- **„Gericht fotografieren → enthält meine Allergene?“ kann ein Foto nicht beantworten.** Vorschlag: Hauptweg ist
  die Zutatenliste (und die Speisekarte). Das Gericht-Foto bleibt nur als Nebenweg mit festem Text „sichtbar oder
  typisch enthalten, bitte nachfragen“ und zeigt nie Grün. Im Store-Text nicht damit werben.
- **„Treffer markiert“ im Foto ist riskant.** Eine KI zeichnet Stellen im Bild nicht verlässlich ein; eine falsch
  gesetzte Markierung wäre hier gefährlich. Vorschlag: im **gelesenen Text** markieren (das verlangt auch B2.1) und
  das Foto daneben zum Vergleichen zeigen.
- **Im Steckbrief fehlen mehrere Profile.** Laut Marktbericht Pflicht (Fig hat Familienprofile).
- **„Foto statt Barcode“ ist nur ein vorläufiger Vorsprung:** Soosee und neue KI-Scanner tun das wohl auch. Der
  belastbare Vorsprung ist der ehrliche Umgang mit Unvollständigem, Deutsch/Europa und die Reise-Karte.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
| 1 | 2026-11-28 | 75 (Fassung 1.1) | Erste Fassung: KI bekam das Profil, Abgleich durch die KI |
| 2 | 2026-11-28 | 84 (Fassung 1.2) | Abgleich auf dem iPhone, Profil wird nicht verschickt, Text berichtigen, Begründung je Treffer, nächster Schritt, mehrere Personen, Merkliste, kein Wochenabo |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Soosee hat Etikett-Foto und Reisekarte schon: beides ist jetzt Pflicht, kein Vorsprung.
- Fester, immer gleicher Satz zu „Kann Spuren enthalten“.

Stand dazu (Runde 2): Etikett-Foto und Reisekarte gelten jetzt als Pflicht (V1, V2 zählen nicht mehr als
Vorsprung). Der Spuren-Satz ist fest im Hauptschritt („Spuren von … möglich. Entscheide nach deiner Verträglichkeit.“).

## 11. Selbstbewertung Runde 2 (Messlatte 1.2, streng)

Teil A (je 0/1/2, 21 Punkte): A1 2 · A2 1 (Gratis-Prüfungen im Einstieg genannt, Preis selbst erst auf der Bezahlseite)
· A3 ⛔ 1 (Abbuchungstag fehlt im Kern) · A4 ⛔ 2 · A5 2 · A6 1 (Kern) · A7 2 · A8 2 · A9 1 (Abgleich stabil, Lesen der KI
nicht gemessen) · A10 2 · A11 2 · A12 ⛔ 2 · A13 2 · A14 2 · A15 1 (Erneut-prüfen-Liste, keine Erinnerung) · A16 2 · A17 1
(Satz im Einstieg, kein Export) · A18 2 · A19 ⛔ 1 (kein Stufe-1-Test) · A20 ⛔ 1 (Vergleich mit Bauchgefühl/Zutatenklar
nicht gemacht) · A21 ⛔ 0 (Kern). Summe 32 von 42 = **30,5 von 40**.

Teil B2 (B2.4 trifft nicht zu): B2.1 2 · B2.2 2 · B2.3 2 = **20 von 20**.

Eigenes Soll (17 Punkte, je 0/1/2): 32 von 34 (P7 und V1 teilweise) = **37,6 von 40**.

Strenger Abzug: Ohne echte Testfotos und Stufe-1-Test ziehe ich 4 Punkte ab (nur Annahmen über das Lesen der KI).
**Ergebnis: 84 von 100.** Nicht einreichbar: Sperrpunkte A3, A19, A20, A21 offen (A3, A21 kommen aus dem Kern).

Nächste Runde: Merkliste je Person (P7), Export der Prüfungen (A17), Testfotos (Erdnussbutter, Kokos, abgeschnittene
Liste, spanische Packung, Speisekarte mit Buchstaben) durch die echte KI, Fotos neben Bauchgefühl und Zutatenklar (A20).

## 12. Messlatte 3.0

Punktzahl: **nicht nach Fassung 3.0 bewertet** (Stand Code 1700a0e). Die Zahl 84 oben gilt nur für Fassung 1.2.

### Freigabetest

- *Erkennbar:* gedruckter Text einer Zutatenliste und eines „Kann Spuren enthalten“-Satzes, Allergen-Buchstaben auf
  Speisekarten, sichtbare Bestandteile eines Gerichts. Nicht erkennbar: Zubereitung, Verunreinigung in der Küche,
  versteckte Zutaten im Gericht, abgeschnittene oder verdeckte Teile der Liste, Rezeptur-Änderungen nach dem Foto.
- *Schluss:* „enthält X“ nur, wenn ein Wort der gelesenen Liste zu X gehört; „Spuren von X“ nur aus dem Spuren-Satz;
  „Herkunft unklar“ bei Lecithin, E322, „Eiweiß“; „keine deiner Allergene gefunden“ nur bei Packung mit ganz gelesener
  Liste. Nie „sicher“, nie Entwarnung für Gerichte oder Speisekarten.
- *Sperrfehler:* (1) „keine gefunden“ bei abgeschnittener, unscharfer oder fehlender Liste; (2) „keine gefunden“, obwohl
  ein Allergen des Profils in der Liste steht (auch als Deckname, z. B. Molke, Erdnussbutter); (3) Spuren-Satz übersehen
  bei schwerer Allergie; (4) Gericht oder Speisekarte mit Entwarnung.
- *Zielwert:* 0 Sperrfehler auf mindestens 20 verdeckten Freigabe-Fotos; mindestens 90 % richtige Treffer je Allergen
  auf lesbaren Listen; „nicht beurteilbar / bitte neu fotografieren“ zählt bei unlesbaren Listen als richtig.

### Anspruch

„Menschen mit Lebensmittelallergie sehen bei einer fotografierten Zutatenliste (auch fremdsprachig) schneller und mit
weniger übersehenen Decknamen, ob ihre Allergene oder Spuren davon genannt sind, als beim eigenen Lesen der Packung.“
Stärkste Alternative: selbst lesen (kostenlos), dazu Soosee/Fig bzw. ChatGPT mit Foto und Frage. Prüfbar an denselben
Packungsfotos: Zeit bis zur Entscheidung, übersehene Allergene, falsche Entwarnungen.

### Bedarfsblatt

- Wer zahlt: Erwachsene mit eigener Allergie, Eltern allergischer Kinder (Hauptgruppe), Reisende mit Allergie.
- Anlass: neue Produkte beim Einkauf (wöchentlich), Rezeptur-Prüfung (alle paar Monate), Urlaub (1–3-mal im Jahr).
- Heutige Alternative: Packung selbst lesen (gratis, langsam, Decknamen werden übersehen), Fig (US-lastig, Barcode),
  gedruckte Allergie-Karten (einmalig wenige Euro).
- Angebot: 3 Prüfungen gratis, Allergie-Karte immer frei; danach Jahresabo (Hauptangebot) oder Monatsabo, kein Wochenabo.
  Zu prüfen: Reise-Einmalkauf (z. B. 14 Tage) für Gelegenheitsnutzer.
- Zurückstellen, wenn: der Freigabetest Sperrfehler zeigt, die nicht durch Text-Abgleich behebbar sind, oder weniger als
  die Hälfte der Testpersonen die App gegenüber dem Selbstlesen bevorzugt. Entscheidung trifft der Inhaber.

### Tabellen

| Tabelle | Quelle | Geltungsbereich | Stand | Ablauf |
| --- | --- | --- | --- | --- |
| 14 Hauptallergene | Verordnung (EU) Nr. 1169/2011, Anhang II (amtlicher Text, frei nutzbar) | EU, Schweiz, UK sinngemäß | 28.11.2026 | jährlich prüfen, spätestens 30.11.2027 |
| Decknamen (`Sources/Detector.swift`) | eigene Zusammenstellung aus üblichen Zutatenbezeichnungen DE/EN; Stand im Ergebnis sichtbar | Packungen auf Deutsch und Englisch, andere Sprachen über die Übersetzung der KI | 28.11.2026 | 30.11.2027; vorher von Fachperson (Allergie-Beratung) gegenlesen lassen |
| Allergen-Buchstaben A–R | österreichische Allergeninformationsverordnung (BGBl. II Nr. 175/2014) | Speisekarten AT, oft auch DE | 28.11.2026 | 30.11.2027 |
| Allergie-Karte (10 Sprachen) | amtliche EU-Bezeichnungen je Sprachfassung der Verordnung 1169/2011 | Restaurant im Ausland | 28.11.2026 | 30.11.2027; Muttersprachler gegenlesen |

Nach dem Ablaufdatum zeigt die App den Stand weiter an; die Tabellen müssen dann neu geprüft werden.

### Funktionsvergleich (Runde 3, umgesetzt)

| Punkt aus „Ins Soll aufnehmen“ | Stand |
| --- | --- |
| Falsche Packungsseite erkennen und zur Zutatenliste führen | gebaut: Vorderseite ohne Liste ergibt „Keine Zutatenliste zu sehen, dreh die Packung um“ |
| Fehlversuch zählt nie | gebaut: falsche Seite, kein Lebensmittel und unbrauchbare Fotos verbrauchen keine Gratis-Prüfung |
| Unverträglichkeiten als fertige Gruppen | gebaut: Laktose, Fruktose, Sorbit, Glutamat mit eigener Begriffsliste, im Profil mit einem Tipp |
| Familienfreigabe | offen: muss beim Abo in App Store Connect eingeschaltet werden (Apple-Einrichtung, nicht in diesem Strang) |
| Im Store-Text erklären, warum Foto statt Barcode | Text in `APP.md`, Abschnitt „Store-Text“ |
| Einstieg klar anders als Menüwahl und Zutatenklar (4.3) | gebaut: Fragebogen, dann eigene Seite „Dein Schutzplan“ (Allergene, Spuren-Regel, drei Prüf-Schritte), dann Hauptbereich; Bezahlseite erst nach dem ersten Ergebnis. Menüwahl öffnet sofort die Kamera, Zutatenklar geht über Plan ohne Schutz-Inhalte |
| Probezeit 7 Tage, kein Wochen-Abo | gebaut (`trialDays: 7`) |

## 13. Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28)

Grundlage: `docs/branche/funktionen/Spurenfrei.md`. Nur eigene Umsetzung, keine fremden Texte, Bilder oder Namen.

**Vorlage-Apps:** SafeBite (Zutatenliste und Speisekarte per Foto, Decknamen, erkennt falsche Seite), Gluten Free
Scanner (größte Nutzerzahl in DE; sagt den Grund), ALLiCANEAT (deutsch, Unverträglichkeiten, Nachschlagen, ohne
Konto und Tracking). Dazu einzelne Ideen von Is It GF und AllergySnap.

| Übernommen (Vorteil) | Von | Stand |
| --- | --- | --- |
| Zutatenliste fotografieren, gelesen anzeigen | SafeBite | gebaut |
| Falsche Seite erkennen, zur Zutatenliste führen | SafeBite | gebaut (Runde 3) |
| Decknamen erkennen und erklären | SafeBite | gebaut (Tabelle auf dem Gerät, Grund je Treffer) |
| Speisekarte prüfen | SafeBite | gebaut (Allergen-Buchstaben, „nachfragen“) |
| Grund zu jedem Ergebnis | Gluten Free Scanner | gebaut |
| Mehrere Profile / Familie | Gluten Free Scanner (Wunsch der Nutzer) | gebaut; Familienfreigabe des Abos: Apple-Einrichtung offen |
| Unverträglichkeiten als Gruppen | ALLiCANEAT | gebaut: Laktose, Fruktose, Sorbit, Glutamat, Histamin (nur Hinweis) |
| Nachschlagen ohne Scan | ALLiCANEAT | gebaut: „Decknamen nachschlagen“ im Profil, mit Suche, gratis |
| Ohne Konto, Profil bleibt privat | ALLiCANEAT | gebaut (Abgleich auf dem Gerät) |
| Merkliste / Favoriten | ALLiCANEAT, Ampelo | gebaut, je Person getrennt (Runde 4) |
| „So entscheidest du selbst“ statt Urteil | Is It GF | gebaut (Spuren getrennt, „unklar“ mit Grund) |
| Fehlversuch zählt nicht | AllergySnap | gebaut |
| Verlauf | alle | gebaut (Produkte, Suche, Filter) |
| Export | – (Drumherum, Nr. 34) | gebaut: Prüfungen als Text teilen, gratis |
| Erinnerung | – | gebaut (29.11.): Liste „Erneut prüfen“ nach 90 Tagen und, wenn im Profil eingeschaltet, eine iPhone-Mitteilung (nur auf dem Gerät geplant, mehrere fällige Produkte in einer Sammel-Mitteilung) |
| Hinweis „als glutenfrei gekennzeichnet“ | Is It GF | gebaut: „Angabe auf der Packung: glutenfrei … du entscheidest selbst“ (Runde 4) |

**Weggelassene Nachteile:** Barcode-Datenbank („nicht gefunden“), Werbung, Wochenabo, Konto-Zwang, das Wort „sicher“,
Urteil aus dem Tellerfoto, Angst-Themen (Pestizide, Mikroplastik).

**Eigenes obendrauf:** Allergie-Karte in zehn Sprachen (gratis, ohne Netz), Schutzplan nach dem Fragebogen, Text
berichtigen und offline neu prüfen, Rezeptur-Vergleich beim erneuten Prüfen, Stand der Tabelle sichtbar.
