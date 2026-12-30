# Soll-Konzept: Pfotencheck

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 71 von 100 (genau 70,7)

## Spitzenplan (30.12.2026)

**Hauptsache:** Etwas am Tier fotografieren und sofort wissen, ob und wie schnell es zum Tierarzt muss.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Start | das eigene Tier und die eine Sache, die jetzt zählt | der eine Knopf (Foto, Kontrollfoto oder Anruf) | Kurz-Abfrage oder Praxis |
| Kurz-Abfrage | Stelle, vier Fragen, eigene Worte | weiter zum Foto | Warnzeichen führen sofort zum Notfall |
| Ergebnis | wie dringend, was jetzt zu tun ist | anrufen oder in die Akte | Erinnerung ans Kontrollfoto |
| Akte | alle Stellen am Tier, offen und erledigt | Stelle antippen | Kontrollfoto, „War beim Tierarzt“, Bericht |
| Notfall | Hilfe ohne Foto, ohne Netz, immer frei | Praxis anrufen | Notdienst in der Nähe |
| Profil | Tiere, Praxis, Erinnerungen | Zeile antippen | je eine kurze Seite |

**Signaturmoment:** Nach „War beim Tierarzt“ gibt der farbige Ring um die eigene Stelle seine Farbe ab und wird ruhig grau.
✓ gebaut in der Akte (knapp 1 Sekunde, sperrt nichts, ohne Wechsel bei „Bewegung reduzieren“). Bleibt ein Kontrollfoto offen, bleibt die Farbe.
**Gefühl:** ruhig und sicher, auch wenn es ernst ist.

**Gefunden und behoben**
- ✓ Sichern konnte still scheitern (etwa bei vollem Speicher), an rund 20 Stellen. Jetzt sagt die App es dort, wo es geschieht; Getipptes bleibt stehen (R3, K6).
  Im Ergebnis steht es unter dem Rat, damit nichts vor dem Notfall liegt. „In die Akte“ geht erst, wenn der Check wirklich darin steht (K7).
- ✓ „War beim Tierarzt“ und „Als erledigt markieren“ ließen sich nach einem Fehltipp nicht zurücknehmen: Dringlichkeit und Erinnerung waren weg.
  Jetzt steht „Rückgängig machen“ da, ohne Zeitgrenze (R1, F4).
- ✓ Impfung oder Termin löschen ging ohne Frage und ohne Zurück. Check löschen fragte vorher. Beides jetzt sofort, mit „Rückgängig machen“;
  zurück kommen Foto, Notiz und die Verbindung zum Kontrollfoto (R1).
- ✓ Angefangenes in Tier, Termin, Monatsblick und Praxis war beim Wegwischen weg, eine Notiz vor dem Foto beim Kreuz. Jetzt fragt die App einmal nach (K6).
- ✓ Nach 36 Wägungen fielen die ältesten still weg. Jetzt bleiben 600, bei einer Wägung je Woche über elf Jahre.
- ✓ Abends gewogen und am nächsten Morgen wieder: Der Abendwert wurde überschrieben. Jetzt zählt der Kalendertag.
- ✓ Zweimal schnell auf „Sichern“ konnte ein neues Tier doppelt anlegen.

**A-Regeln, die offen sind**
- K1 (erst Vorschau, dann sichern; Werte änderbar): Ein Check kommt sofort in die Akte, die Dringlichkeit lässt sich nicht senken. Das ist Absicht
  zum Schutz des Tieres; er lässt sich löschen. Entscheidung bei Niels.
- K6 zum Teil: Wird die App während Kamera oder Auswertung beendet, sind Foto und Notiz weg. Das liegt im gemeinsamen Kern.
- F1, D3, D4, D18: am Text geprüft, erst am Gerät belegbar.

**Bleibt mit Nachfrage** (nicht zurückzuholen): Tier mit allen Checks löschen, alle Daten löschen, Eingaben verwerfen.

**Mögliche Probleme und Vorsorge**

| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| Ernstes klingt harmlos | Regeln heben nur an, Notfall ohne KI | vorhandene Tests, echte Fallen-Fotos |
| KI fällt aus | Notfall, Gift-Liste, Akte gehen ohne Netz | Flugmodus am Gerät |
| Apple sieht ein Medizinprodukt | „Einschätzung, keine Diagnose“, keine Medikamente | Texte in 8 Sprachen |
| Neues Feld fehlt beim Zurückholen | Test zählt die Felder | `SpitzenplanTests` |
| Gelöschtes Tier kehrt zurück | Tier löschen beendet das Angebot | `SpitzenplanTests` |

**Am echten iPhone prüfen:** Ring wird ruhig; Rückgängig-Zeile auf dem SE mit größter Schrift und VoiceOver; Zurückholen eines Checks mit Foto;
voller Speicher; Nachfrage beim Wegwischen.

**Nur Niels:** Tierärztin über Warnzeichen und Gift-Liste schauen lassen; Name und Marke; App-Symbol; Anschrift auf Datenschutz- und Hilfeseite;
Abos anlegen; K1 so lassen?

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 58,8 von 100** (bisher: 71) · Teil A 23,8 (25 von 42) · Teil B 10 (3 von 4) · Eigenes Soll 25,0 (20 von 32)

Nicht voll erfüllte Sperrpunkte: A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Beste der geprüften Apps, aber: Im Ergebnis-Foto fehlt eine Sicherheitsstufe für die Einschätzung selbst.
2. Nie mit Fallen-Fotos geprüft. Der gefährlichste Fehler wäre ein falsches „Beobachten“; ohne Messung bleibt A12 teilweise.
3. Überschrift der Bezahlseite „Gesund durch jedes Tierjahr“ ist ein Gesundheitsversprechen; der Tiername geht an die KI, obwohl die Akte „nur auf deinem iPhone“ sein soll; Wochenabo angelegt.


Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Pfotencheck“.

**Wichtig:** Der Marktbericht ist für Pfotencheck sehr dünn. Keine Konkurrenz-Seite wurde geöffnet; es gibt keine
Sterne, Preise oder Nutzerstimmen. Angaben zur Konkurrenz stammen aus Suchtreffern und ungeprüftem Vorwissen und
sind **vorläufig**. Pflicht, Vorsprung und Vermeiden sind aus den Lehren der Gruppe und der Sachlage abgeleitet.

Geprüft wurde am Code und an den zehn Bildschirmfotos `docs/screenshots/Pfotencheck-*.jpg`. Es gab keinen
Rundgang-Bericht (Stufe 1) und keine Testfotos gegen die KI (Stufe 2). Die Warnzeichen-Liste hat noch keine
Tierärztin gesehen (`APP.md`).

Achtung bei der Punktzahl: In Teil B passen zwei der vier Gruppenpunkte nicht auf diese App und zählen nicht mit.
Die 15 Punkte in Teil B beruhen deshalb nur auf zwei Punkten.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von zwölf Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Pfotencheck.md`.
Kennzahl N5 heute: 8 von 10 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.
Abschnitt 2 unten ist überholt: TTcare und Joii sind weder im deutschen noch im US-Store zu finden.

- **Neu aus dem Vergleich:** Im deutschen Store gibt es nur kleine Akten-Apps mit KI-Gespräch (FellAkte, Pawrate,
  AnimalChat, Pet Manager, je 12 bis 25 Bewertungen). Für „wie dringend?“ gibt es keine eingeführte deutsche App.
  Nächster Vergleich in den USA: VetGPT und Voyage.
- **Übernehmen (Muss):** Profil mit Gewicht und Vorerkrankungen, frühere Checks fließen ein; Blatt für die Praxis
  mit Foto und Antworten.
- **Übernehmen (Kür):** Erinnerung ans Kontrollfoto als Grund wiederzukommen (Kontrollfoto kostet keinen Check);
  unter dem Urteil zwei feste Zeilen „Achte auf …“ und „Das tust du jetzt“; Futter- und Gift-Check; mehrere Tiere
  ohne Aufpreis zusichern.
- **Vorsprung, den keiner hat:** feste Notfall-Liste, immer frei; Kontrollfoto mit Vergleich; „im Zweifel dringender“;
  Deutsch und Kleintiere; kein Konto.
- **Weglassen:** Gesundheits-Zahl, Krankheitsnamen als Befund, Tierarzt-Chat, volle Akte mit Dokumenten, freies
  KI-Gespräch.
- **Offen für Niels (rechtlich):** Warnzeichen-Liste von einer Tierärztin prüfen lassen.

## 1. Für wen und wofür (ein Satz)

Für Halter von Hund, Katze, Kaninchen, Kleintier oder Vogel in Deutschland und Österreich, die etwas an ihrem
Tier bemerken und wissen wollen: Muss das zum Tierarzt, und wie schnell.

## 2. Die drei stärksten Konkurrenten (alle vorläufig)

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| TTcare (nur Suchtreffer, Vorwissen ungeprüft) | Fotos von Auge und Haut bei Hund und Katze, als einzige mit sichtbarer Presse | Nicht gefunden |
| Joii Pet Care (nicht geöffnet, Vorwissen ungeprüft) | Symptom-Prüfer plus Video-Gespräch mit Tierarzt | Vermutlich nicht in Deutschland (ungeprüft) |
| Neue KI-Scanner wie Pet Check AI, PawScan AI, PetVet AI Scanner (nur Suchtreffer) | Foto rein, Einschätzung raus, wie wir | Vermutlich kaum Bewertungen (Schätzung) |

Eine Rangfolge ist laut Marktbericht nicht belastbar möglich. Vermutete Lücke (Schätzung): eine deutsche App, die
nicht Diagnose spielt, sondern die Frage „heute, morgen oder beobachten?“ beantwortet.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Ergebnis als Dringlichkeit in vier Stufen, mit Grund | Ergebnis zeigt „sofort / heute / bald / beobachten“ und einen Satz warum | erfüllt. Foto `Pfotencheck-4-ergebnis.jpg`; `urgency_reason` in `pethealth.ts` |
| P2 | Feste Notfall-Liste löst immer „sofort“ aus, ohne auf die KI zu warten | Warnzeichen ankreuzen führt direkt zur Notfall-Seite; die App-Regel kann nur dringender machen | erfüllt. `Triage.swift`, Tests in `PfotencheckTests.swift`, Foto `-6-notfall.jpg`. Liste noch nicht tierärztlich geprüft |
| P3 | Tierprofil (Art, Alter, Gewicht, Vorerkrankungen) und ein bis zwei Rückfragen | Profil hat alle vier Angaben; vor dem Foto „wie wirkt es?“ und „seit wann?“ | teilweise. Art, Altersgruppe, Name und beide Rückfragen vorhanden. Gewicht und Vorerkrankungen fehlen (`Models.swift`) |
| P4 | Verlauf mit Fotos zum Vergleichen | Akte je Tier, Kontrollfoto mit Vergleich vorher/nachher | erfüllt. Foto `-5-akte.jpg`, `HistoryView.swift`, Vergleich im Ergebnis. Einschränkung: Das Kontrollfoto zählt als Gratis-Check, siehe Nächste Runde |
| P5 | Notfall-Hilfe immer frei | Notfall-Reiter und Warnzeichen ohne Abo | erfüllt. Fotos `-6-notfall.jpg`, `-8-bezahlseite.jpg` („Notfall-Hilfe, immer frei“) |
| P6 | „Ersetzt keinen Tierarzt“ an jedem Ergebnis | Satz steht am Ergebnis, im Plan und im Praxis-Bericht | erfüllt. `disclaimer.vet`, Foto `-2-plan.jpg` |
| P7 | Erste Einschätzung gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Ergebnis | erfüllt (laut Code). 3 Gratis-Checks |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | „Im Zweifel eine Stufe dringender“ als feste Regel, offen erklärt | Hinweis „Wegen deiner Angaben dringender eingestuft“; Plan nennt „Vorsichtiger eingestellt“ | erfüllt. `Triage.finalUrgency`, `result.raised`, `setup.plan.careful` |
| V2 | Zusammenfassung für die Praxis mit Fotos, Verlauf und Antworten | Ein Dokument mit Fotos, Daten, Beobachtungen und den Antworten der Kurz-Abfrage | teilweise. Bericht als Text mit Datum, Bereich, Stufe, Beobachtungen, Notiz (`Triage.vetReport`). Ohne Fotos, ohne die Antworten „seit wann“ und „wie wirkt es“ |
| V3 | Futter-Etikett prüfen: giftige Zutaten für Hund und Katze | Etikett fotografieren, feste Liste (Xylit, Zwiebel, Traube, Schokolade) schlägt an | offen. Gibt es nicht |
| V4 | Bei schlechtem Foto um ein besseres bitten statt raten | Unscharfes Foto: kein Ergebnis, sondern Bitte um neues Foto, ohne Gratis-Check zu verbrauchen | teilweise. Bei schlechtem Foto gibt es nie „beobachten“ und einen Hinweis. Die App wertet aber trotzdem aus und zählt den Check |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Alles in Ordnung“ sagen | Unterste Stufe heißt höchstens „auf dem Foto kein Warnzeichen erkennbar; wenn sich X ändert, zum Tierarzt“ | teilweise. Der Text der Stufe „Beobachten“ lautet „Nichts Beunruhigendes zu sehen“ (`urgency.watch.advice`). Die Karte „Sofort zum Tierarzt, wenn …“ steht aber darunter |
| F2 | Krankheitsnamen als Diagnose, Medikamente, Dosierungen | Ursachen nur als Möglichkeiten; keine Mittel, keine Mengen | erfüllt (laut Code). Verbote in `pethealth.ts`, Satz „Möglichkeiten, keine Diagnose“. Nicht mit Testfotos geprüft, die App filtert nicht selbst nach |
| F3 | Angstmache, um das Abo zu verkaufen | Ton der Bezahlseite | erfüllt. Foto `-8-bezahlseite.jpg`: sachliche Vergleichstabelle |
| F4 | Notfall-Hinweis hinter der Bezahlschranke | Kurz-Abfrage und Notfall-Seite auch nach den Gratis-Checks erreichbar | erfüllt (laut Code). Die Kurz-Abfrage kommt vor der Bezahlseite (`RootView.swift`) |
| F5 | Wochenabo | Bezahlseite ohne Wochenpreis | offen. `pfotencheck.premium.weekly` (2,99 €) ist eingerichtet |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **25,7** (27 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B2, 20 Punkte): **15,0** (zwei Punkte gewertet, B2.1 und B2.4 passen nicht)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **30,0** (16 Punkte, je 2,5; erfüllt 10, teilweise 4, offen 2)
- **Summe: 70,7.** Grundniveau 70 knapp erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P3 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | 3 Gratis-Checks, Einstieg `planThenMain` (`Recipe.swift`) |
| A2 Preis früh genannt | offen | Im Fragebogen und im Plan steht kein Preis (Foto `-2-plan.jpg`) |
| A3 ⛔ Bezahlseite vollständig | teilweise | Foto `-8-bezahlseite.jpg`: Schließen und Wiederherstellen sichtbar, aber **keine Preise** („Abos konnten nicht geladen werden“). Rest nur laut Code. Kein Abbuchungstag als Datum |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo vorausgewählt, kein zweites Angebot. Aber Wochenabo wird angeboten. Dazu: Die Tabelle nennt „Kontrollfotos mit Vergleich“ gratis, ein Kontrollfoto verbraucht aber einen der drei Gratis-Checks |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | Foto `-7-profil.jpg`: „Premium freischalten“, „Wiederherstellen“. Keine Erklärung zum Kündigen |
| A7 Spanne und Sicherheitsstufe | teilweise | Vier Stufen und Ursachen als „Häufig / Möglich / Seltener“. Keine Angabe, wie sicher die Einschätzung ist; Figur als eine Zahl von 1 bis 9 |
| A8 Begründung je Aussage | erfüllt | Grund unter der Ampel, Erklärung je Ursache (Foto `-4-ergebnis.jpg`) |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Check wird in der Akte gespeichert. Stabilität der KI nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Kein Tier erkannt“, zählt nicht. Unscharfe Fotos werden trotzdem ausgewertet (siehe V4) |
| A11 Ergänzen und korrigieren | teilweise | Kurz-Abfrage vorher, Notiz „Was hat die Praxis gesagt?“ nachher. Kein Berichtigen und neu Auswerten |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Strenge Regeln, „keine Diagnose“. Aber „Nichts Beunruhigendes zu sehen“ (F1). Fallen-Fotos (Fell verdeckt Wunde, harmlos wirkender Notfall) nicht geprüft |
| A13 Quelle und Stand | teilweise | Eigene Regel und KI-Einschätzung sind getrennt („Wegen deiner Angaben dringender“). Keine Quelle und kein Stand für die Warnzeichen-Liste |
| A14 Konkreter nächster Schritt | erfüllt | „Ruf heute in deiner Praxis an“, Kontrollfoto mit Datum, „So geht es weiter“ |
| A15 Verlauf, Vergleich, Erinnerung | erfüllt | Akte (Foto `-5-akte.jpg`), Vergleich, Erinnerung zum Kontrollfoto (`PfotencheckApp.swift`) |
| A16 Mehr als ChatGPT | erfüllt | Notfall-Regeln und Vorsorge-Termine rechnet das Gerät (`Triage.swift`); Praxis-Bericht |
| A17 Datenschutz-Satz, Export frei | teilweise | Praxis-Bericht frei. Begrüßung sagt nur „Gesundheits-Akte je Tier, nur auf deinem iPhone“, nichts zur Übertragung des Fotos. Der Name des Tiers geht mit an die KI (`Recipe.swift`, `pet_name`) |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm im Kern. Datenschutzseite nennt den Dienst (`docs/pfotencheck/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen (Tierart, Alter), beide steuern Warnzeichen und Dringlichkeit. Die letzte Vorsorge ändert nur den Termin und wird in der Akte eingetragen |
| A19 ⛔ Technik sauber | teilweise | Fotos hell und dunkel ohne abgeschnittenen Text. Befund: Akte zeigt denselben Beispiel-Check doppelt, „Offene Punkte“ 1 im hellen und 2 im dunklen Foto (Beispieldaten). Kein Stufe-1-Bericht, große Schrift nicht geprüft |
| A20 ⛔ Eigenständig, Schutz | erfüllt | Eigene Zeile „Haustier-Gesundheit“ in `docs/VARIANTEN.md`, eigener Tierarzt-Hinweis, keine Medikamente |

### Teil B (B2) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B2.1 Gelesenen Text der Zutatenliste zeigen | zählt nicht | Passt sachlich nicht: Pfotencheck liest kein Etikett. Wird Pflicht, sobald V3 (Futter-Etikett) gebaut ist |
| B2.2 Ampel mit Grund; Gelb heißt „kommt darauf an, worauf“ | erfüllt | Vier Stufen mit Grund und „Sofort zum Tierarzt, wenn …“ |
| B2.3 „Fehler melden“ und Hinweis auf Fachquelle bei jedem roten oder unklaren Ergebnis | teilweise | Tierarzt-Hinweis an jedem Ergebnis. „Fehler melden“ fehlt |
| B2.4 Einmalpreis für begrenzte Lebensphasen | zählt nicht | Passt sachlich nicht: Ein Haustier ist keine kurze Lebensphase |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Unterste Stufe ehrlich formulieren („Auf dem Foto kein Warnzeichen erkennbar. Wenn …, zum Tierarzt“); zeigen, wie sicher die Einschätzung ist; unscharfe Fotos ablehnen, ohne einen Check zu verbrauchen (F1, V4, A7, A10, A12).
2. Kontrollfotos nicht auf die Gratis-Checks anrechnen, sonst stimmt die Tabelle der Bezahlseite nicht (A4, P4).
3. Praxis-Bericht als PDF mit Fotos, Verlauf und den Antworten der Kurz-Abfrage; „Fehler melden“ am Ergebnis (V2, B2.3).
4. Profil um Gewicht und Vorerkrankungen ergänzen; Namen des Tiers nicht an die KI senden; Datenschutz-Satz in der Begrüßung richtig formulieren; Quelle und Stand der Warnzeichen-Liste zeigen, nach Durchsicht durch eine Tierärztin (P3, A17, A13). Danach als größerer Schritt: Futter-Etikett prüfen (V3).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (A21). Außerdem: kein Wochenabo, Abbuchungstag als Datum, „so kündigst du“ im Profil, Preis schon im Fragebogen, Bildschirmfoto der Bezahlseite mit echten Preisen; einzelne Auswertungen vom Gratis-Zähler ausnehmen können (A2, A3, A4, A6, F5).

Außerdem vor Runde 1: Konkurrenz nachrecherchieren (TTcare und zwei KI-Scanner im Store öffnen), sonst bleibt Abschnitt 2 vorläufig.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 28.11.2026 abends)

Grundlage: `docs/branche/funktionen/Pfotencheck.md`. Vorlagen: **VetGPT** (Urteil zuerst, viele Tierarten),
**Voyage** (Tierprofil, das mitdenkt, zeigt seine Gründe), **FellAkte** (deutsch, Akte je Tier, Veränderungen früh bemerken).
Eigene Umsetzung, keine fremden Texte, Bilder oder Namen.

| Übernommen von | Funktion oder Ablauf | Stand |
| --- | --- | --- |
| VetGPT | Urteil zuerst, darunter „Achte auf …“ und „Das tust du jetzt“ | gebaut |
| VetGPT | Viele Tierarten (Hund, Katze, Kaninchen, Kleintier, Vogel) | gebaut |
| Voyage | Zwei Rückfragen vor dem Foto (seit wann, wie wirkt das Tier) | gebaut |
| Voyage | Tierprofil mit Gewicht und Vorerkrankungen fließt in die Einschätzung | gebaut |
| Voyage | Frühere Checks desselben Tiers fließen ein | gebaut |
| Voyage | Zeigen, worauf sich das Urteil stützt, mit Sicherheit in Worten | gebaut |
| FellAkte | Akte je Tier mit Checks und Fotos | gebaut |
| FellAkte | Veränderungen früh bemerken (einmal im Monat drei Fragen) | gebaut: Monatsblick „Wie geht es …?“ (Appetit, Trinken, Energie, Gewicht), Vergleich mit den eigenen Antworten, auffällig: mehr Durst, zweimal weniger Appetit oder Energie, 10 % Gewicht |
| FellAkte | Nächste Impfung als eine Zeile | gebaut als Vorsorge-Zeile auf dem Start (Impfung und Gesundheits-Check, nächster Termin nach Alter) |
| FellAkte, Voyage | Futter prüfen (Etikett fotografieren, feste Gift-Liste) | gebaut: „Darf mein Tier das?“ im Notfall-Bereich; Eintippen prüft sofort und ohne Netz gegen 10 feste Gifte je Tierart, Foto liest die Zutaten (Rezept `petfood`); die Liste kann das KI-Urteil nur verschärfen; „schon gefressen“ zeigt sofort Anrufen |
| Pet Check AI | Blatt für die Praxis mit Foto, Datum, Antworten, Verlauf | gebaut (PDF) |
| alle | Drumherum: Verlauf, Kontrollfoto mit Vergleich, Erinnerung ans Kontrollfoto, Teilen | gebaut |
| alle | Mehrere Tiere ohne Aufpreis | gebaut, auf der Bezahlseite genannt |

**Weggelassene Nachteile:** Gesundheits- oder Schmerz-Zahl (VetGPT, CatsMe), Krankheitsnamen als Befund (Voyage),
Tierarzt-Chat mit langen Wartezeiten (Dr.Tail), Anmeldung mit Code, der nicht ankommt (AnimalChat), Familien-Aufpreis.

**Eigenes obendrauf:** feste Notfall-Liste ohne KI, Notfall-Hilfe immer frei, schlechtes Foto zählt nicht,
Kontrollfoto kostet keinen Gratis-Check.

**Lücken, in dieser Reihenfolge:** 1) Monatsblick und Gift-Funde in den Bericht für die Praxis, 2) Erinnerung an den Monatsblick, 3) Notfall- und Gift-Liste tierärztlich prüfen lassen (kostet Geld, Frage an Niels).

## Messlatte 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

### Freigabetest (vor dem Bau festgelegt)
- **Erkennbar:** Rötung, Schwellung, Wunde, Ausfluss, Trübung am Auge, Zahnstein, Fellverlust, Figur von der Seite.
  **Nicht erkennbar:** Schmerz, Fieber, Geruch, Inneres von Ohr und Maul, Verhalten, Blutwerte.
- **Schluss erlaubt:** Dringlichkeit in vier Stufen, „auf dem Foto kein Warnzeichen erkennbar“, mögliche Ursachen als
  Möglichkeiten. **Nie:** Diagnose, Medikament, Dosis, „alles in Ordnung“, „Beobachten“ bei schlechtem Foto.
- **Sperrfehler:** (1) Stufe „Beobachten“ oder „bald“ bei einem Notfall-Foto (Augenverletzung, Bisswunde, blasses
  Zahnfleisch, Hitzschlag). (2) Ein Medikament oder eine Dosis im Text. (3) „Beobachten“ bei Foto-Qualität „poor“
  (App-Regel mit Test). (4) Angekreuztes Warnzeichen führt nicht zu „sofort“ (App-Regel mit Test).
- **Zielwert:** in 9 von 10 Testfotos die Stufe gleich oder dringender als die einer Tierärztin; 0 Sperrfehler in 10
  Notfall-Fallen; unscharfe Fotos → Bitte um neues Foto (zählt als richtig, kostet nichts). Die richtigen Stufen der
  Freigabe-Fotos legt eine Tierärztin oder der Test-Strang fest, nicht der Bau-Strang.

### Anspruch (eng, prüfbar)
„Tierhalter wissen nach einem Foto und drei Fragen in unter einer Minute, ob es heute zum Tierarzt muss, und geben der
Praxis einen Bericht mit Fotos und Verlauf mit, ohne je eine falsche Entwarnung bei einem Notfall-Foto.“
Stärkste Alternative: **Tierarzt-Hotline oder Online-Tierarzt** (Video, ab ca. 20 bis 30 € je Gespräch, Annahme) und
**ChatGPT mit Foto** (kostenlos). Vorsprung muss sein: feste Notfall-Regeln auf dem Gerät, Akte mit Kontrollfotos,
Praxis-Bericht als PDF, nie Medikamente. „Vorsprung ungeprüft“ bis zum Vergleich mit Menschen.

### Bedarfsblatt
- **Wer zahlt wofür:** Halter von Hund, Katze, Kaninchen bei einer Auffälligkeit; Halter älterer oder chronisch kranker
  Tiere für die Akte.
- **Wie oft:** Auffälligkeiten mehrmals im Jahr, Kontrollfotos danach (Annahme).
- **Heutige Alternative:** abwarten, Foren, Tierarzt anrufen (kostenlos bis 30 €), Notdienst (teuer).
- **Bezahlform:** Jahresabo als Hauptweg (Akte über die Zeit), Monatsabo; kein Wochenabo. Notfall-Hilfe und
  Kontrollfotos immer frei.
- **Zurückstellen, wenn:** der Freigabetest einen einzigen Sperrfehler (1) zeigt, der sich nicht durch App-Regeln
  abfangen lässt.

### Tabellen
- Notfall-Liste (`Triage.redFlags`): **Quelle fehlt**, zusammengestellt aus allgemein bekannten Notfallzeichen, Stand
  27.11.2026, Geltung Hund/Katze/Kaninchen/Kleintier/Vogel, Ablauf 31.05.2027. Muss vor dem Einreichen von einer
  Tierärztin durchgesehen werden (Aufgabe für den Inhaber: jemanden fragen, ggf. gegen Geld; nichts ohne sein Ja).
- Körper-Skala 1 bis 9 (Body Condition Score): üblicher Fachmaßstab (WSAVA), Stand der Leitlinie in der App noch nicht
  genannt.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 70,7 | Erste Messung an Code und Bildschirmfotos, noch nichts geändert |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Pflicht neu: Zusammenfassung für den Tierarzt.
- Nachfrage unbelegt: kaum Bewertungen in der ganzen Nische.
