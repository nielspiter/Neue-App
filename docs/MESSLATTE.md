# Gemeinsame Messlatte für alle Apps

Fassung 2.2 · Stand 2026-11-28 · gepflegt vom Strang „Apps zum Branchenführer optimieren“

Abgeleitet aus der Branchenanalyse Runde 1 (`docs/branche/`). Runde 1 hat Lücken (begrenztes Seiten-Kontingent,
vieles nur aus US-Store-Seiten, kaum Reddit). Jede Fassung wird strenger: Neue Punkte kommen dazu, sobald
Analyse oder Tests etwas Neues zeigen. Ablauf: `docs/SCHLEIFE.md`.

## Punktzahl

- Teil A (allgemein): 21 Punkte, zusammen 40 (gleichmäßig verteilt). Erfüllt 2, teilweise 1, offen 0.
- Teil B (Nische): die Punkte der eigenen Gruppe, zusammen 20 (gleichmäßig verteilt). Ein Punkt, der auf eine App
  sachlich nicht passt (z. B. Inseratstext bei Kartenwert), zählt nicht mit; die 20 Punkte verteilen sich auf die übrigen.
  Punkte, die nur eine App nennen, gelten für die anderen sinngemäß.
- Eigenes Soll (`Apps/<Name>/SOLL.md`, Pflicht, Vorsprung, Vermeiden): 40.
- Passen weniger als drei Punkte aus Teil B auf eine App, gibt es in Teil B höchstens 10 Punkte, bis der Messlatten-Strang
  Ersatzpunkte für die App geschrieben hat. So kann ein einzelner erfüllter Punkt nicht 20 Punkte bringen.
- Eine Selbstbewertung des App-Strangs ist **vorläufig**. Sie gilt erst, wenn die nächste Runde der Schleife sie
  unabhängig gegengeprüft hat (Code, Fotos, Testberichte). Maßgeblich ist die geprüfte Zahl.
- **70** = gutes Grundniveau. **85 und kein offener Sperrpunkt** = darf eingereicht werden. 85 ist die Schwelle, nicht
  die Decke: Die Schleife läuft danach weiter.
- **Über 85 zählt nur, was belegt ist** (Vorgabe des Inhabers vom 28.11.: höher als 85, für alle, durch klügeren
  Aufbau und Belege von außen):

  | Stufe | Punkte | Was dafür nötig ist |
  | --- | --- | --- |
  | Grundniveau | ab 70 | Bewertung aus Code und Fotos |
  | Einreichbar | ab 85 | kein offener Sperrpunkt, Stufe 1 ohne Befund „hoch“; Erlebnis-Zahl mindestens 60 (vorläufig) mit N1, N2, F1, G4 erfüllt |
  | Gemessen | über 85 bis 92 | KI-Genauigkeit mit mindestens 20 Testfotos gemessen und über dem Zielwert der App; Zweitprüfung und simulierte Nutzer ohne bestätigten schweren Befund; Erlebnis-Zahl mindestens 70, N3 und G2 gewonnen |
  | Von Menschen bestätigt | über 92 bis 96 | mindestens 20 echte Personen der Zielgruppe (Umfrage oder Test); im Blindvergleich mit dem stärksten Konkurrenten bevorzugt; Gruppe 5 der Erlebnis-Zahl gemessen, M6 mindestens 40 % „sehr enttäuscht“ |
  | Im Markt bestätigt | über 96 | nach Veröffentlichung: Sterne, Bindung und Umwandlung besser als der Median der Nische |

  Ohne den Beleg der jeweiligen Stufe wird die Punktzahl an deren Untergrenze gedeckelt (85, 92, 96).
- **Belegstufe je Punkt:** Jeder Punkt in `SOLL.md` nennt, worauf die Bewertung beruht: *Code* (steht im Quelltext),
  *Foto* (auf Bildschirmfoto oder im Rundgang gesehen), *gemessen* (Testfotos, Zahlen), *Menschen* (Umfrage, Test,
  Store-Bewertungen). „Erfüllt“ nur aus *Code* zählt als „teilweise“, sobald ein Foto oder eine Messung möglich wäre.
- **Fünf Blickwinkel:** eigene Bewertung, simulierte Nutzer, Zweitprüfung durch ein zweites Modell, echte Menschen,
  Vergleich mit dem Besten der Nische. Widersprechen sie sich, gilt der strengere, bis der Befund gegengeprüft ist.
- Sperrpunkte (mit ⛔ markiert) müssen voll erfüllt sein, egal wie hoch die Summe ist.

## Teil A: Ideal jeder Foto-KI-App

### Erstes Ergebnis und Bezahlen

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A1 ⛔ | Erstes echtes Ergebnis vor der Bezahlseite (mindestens eine Gratis-Auswertung) | Rundgang: Foto bis Ergebnis ohne Kauf möglich | Hauptärger bei Cal AI, Rate My Physique, ThriftAI (01, 03, 04) |
| A2 | Preis wird früh genannt, nicht erst nach dem Fragebogen | Preis steht spätestens am Ende des Fragebogens sichtbar | 01, 03 |
| A3 ⛔ | Bezahlseite nennt Preis, Zeitraum, Testphase und Abbuchungstag; Schließen sofort sichtbar; Wiederherstellen vorhanden | Foto der Bezahlseite | PictureThis: verstecktes x (06); Apple-Regel 3.1.2 |
| A4 ⛔ | Angezeigter Preis ist der abgebuchte Betrag; kein vorausgewähltes Wochenabo; kein zweites Angebot nach „Nein“ | Foto der Bezahlseite, Rundgang nach Schließen | Apple nahm Cal AI im April 2026 kurz aus dem Store (01); Wochenabos als Hauptärger (05, 06) |
| A5 | Keine Zusatzkäufe neben dem Abo, keine künstliche Wartezeit | Durchsicht aller Kaufstellen | ThriftAI, Umax, Style DNA (03, 04) |
| A6 | Kündigen und Abo verwalten sind im Profil erklärt und verlinkt | Foto Profil | Abo-Ärger branchenweit (01, 05, 06) |

### Vertrauen in das Ergebnis

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A7 | Spanne und Sicherheitsstufe statt einer scheingenauen Zahl | Ergebnis-Foto zeigt Spanne und „sicher / mittel / unsicher“ | Falsche Werte sind Beschwerde Nr. 1 (01, 04, 05) |
| A8 | Jede Aussage hat eine kurze Begründung | Ergebnis-Foto: „weil …“ je Kernaussage | „zu vorsichtig“, „Random results“ (02, 03) |
| A9 | Gleiches Foto, gleiches Ergebnis: Ergebnisse werden gespeichert, die Auswertung ist stabil | Testfotos zweimal auswerten, Abweichung messen | Cal AI, Dressika (01, 03) |
| A10 | Schlechte Fotos werden erkannt und mit Tipp abgelehnt, statt geraten | Testfoto unscharf oder falsches Motiv | 03, 02 |
| A11 | Nutzer kann ergänzen oder korrigieren (Marke, Material, Zutat, Menge) und neu auswerten | Rundgang: Ergebnis bearbeiten | Wunsch bei Curio/Relic, Cal AI (01, 05) |
| A12 ⛔ | Nie mehr behaupten, als ein Foto hergibt; „nichts gefunden“ ist nie „sicher“ | Testfotos mit Fallen; Texte ohne „garantiert“, „sicher“ | Fig: Erdnussbutter als passend (02); Schimmelart, Schulnoten (06) |
| A13 | Quelle und Stand der Daten sichtbar; KI-Schätzung und belegte Werte getrennt | Ergebnis-Foto: Quelle, Datum, Kennzeichnung „geschätzt“ | „echte Verkäufe“ ohne Beleg (04); Versicherer (05) |
| A14 | Konkreter nächster Schritt mit Datum, Menge oder Handlung statt Allgemeinplatz | Ergebnis-Foto: ein klarer Hauptschritt | „Captain Obvious“ bei Rasen-KI (06) |

### Bindung und Mehrwert

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A15 | Verlauf und Vergleich über Zeit, mit Erinnerung | Fotos Verlauf und Erinnerung | Fast das Einzige, was bei Körper-Apps gelobt wird (03) |
| A16 | Mehr als ChatGPT: geprüfte Tabellen und Rechnungen auf dem Gerät, fertiges Schriftstück oder Export | Mindestens eine Funktion, die ohne KI-Antwort rechnet oder ein fertiges Dokument erzeugt | Ableitung aus 06, noch nicht belegt |
| A17 | Ehrlicher Datenschutz-Satz vor dem ersten Foto, überall gleich: Das Foto wird zur Auswertung übertragen, von uns nicht gespeichert und nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Nie „nicht gespeichert“ ohne diesen Zusatz, nie pauschal „deine Daten bleiben auf dem iPhone“. Jede „bleibt auf dem iPhone“-Aussage wird gegen das geprüft, was das Rezept wirklich mitsendet (auch Angaben aus dem Fragebogen). Der genaue Wortlaut ist eine Rechtsfrage für den Inhaber (vorgemerkt). Export frei, Daten nie eingesperrt | Foto vor der Kamera; Export ohne Abo | Cal-AI-Datenleck (01), Sortly (05); Widerspruch Begrüßung/Profil laut Zweitprüfung Wiederwert |
| A21 ⛔ | Ausdrückliche Zustimmung, bevor das erste Foto an den KI-Dienst geht, mit Namen des Dienstes; in der Datenschutzseite genannt | Rundgang: Zustimmungs-Bildschirm vor der ersten Auswertung | Apple-Regel 5.1.2(i) (00). Im Kern vorhanden seit Kern-Runde 1 (2026-11-28, drei Ausführungen); jede App braucht eigenen Wortlaut und den Beleg am Foto |

### Handwerk

| Nr. | Punkt | Woran ein Test es erkennt | Beleg |
| --- | --- | --- | --- |
| A18 | Fragebogen kurz; jede Frage hat sichtbaren Nutzen für das Ergebnis | Anzahl Fragen, Ergebnis nutzt die Antworten | Onboarding-Kritik Cal AI (01) |
| A19 ⛔ | Technik sauber: keine Abstürze, nichts abgeschnitten, dunkler Modus, große Schrift, Deutsch und Englisch vollständig | Stufe 1 ohne Befund „hoch“ | `qa/CHECKLISTE.md` |
| A20 ⛔ | Eigenständig (Apple 4.3): eigener Nutzen, eigene Aufbau-Variante, eigene Texte; Unterschiede schon vor der Bezahlseite sichtbar; keine Stelle sieht aus wie bei einer Schwester-App, auch nicht nach übertragenen Verbesserungen. Dazu passende Altersfreigabe und Schutzhinweise; keine Gesamtnote für einen Menschen | Abgleich `docs/VARIANTEN.md`; Fotos zweier Apps nebeneinander (Start, Kamera, Ergebnis, Zustimmung, Bezahlseite); Texte nicht wortgleich | Apple 4.3 (00); Auftrag des Inhabers vom 28.11.; Fachleute warnen vor Rating-Apps; Apple 1.4.1 (03) |

## Teil B: Ideal je Nische

### Genauigkeit der KI (gilt für jede Nische)

Jede App hat in `SOLL.md` einen **Zielwert für die Genauigkeit** (z. B. „richtige Art in 9 von 10 Fällen“, „Wert in
der genannten Spanne in 8 von 10 Fällen“, „kein einziges falsches Grün“) und mindestens 20 Testfotos in
`qa/testfotos/faelle.json`, darunter Fallen (unscharf, falsches Motiv, mehrere Gegenstände, Grenzfälle). Jede Änderung
an der KI-Anweisung wird dagegen gemessen; eine Änderung, die den Wert senkt, wird nicht übernommen.

### B1 Essen und Ziele (GainPlate, Ketoblick, Grünteller, Restlos, Menüwahl) · Bericht 01

1. Nach verstecktem Fett fragen (Öl, Soße, Butter) und Portion anpassbar machen.
2. Gemischte Gerichte als unsicherer kennzeichnen als Einzelzutaten.
3. Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal).
4. Essstörungs-Hilfe und keine Abnehm-Versprechen; Ziel der App bleibt klar (zunehmen, keto, vegan).

### B2 Etiketten, Vorsicht und Familie (Bauchgefühl, Spurenfrei, Zutatenklar, Pfotencheck, Entdeckerfuchs) · Bericht 02

1. Den gelesenen Text der Zutatenliste zeigen, damit der Nutzer ihn mit der Packung vergleichen kann.
2. Ampel mit Grund; Gelb heißt „kommt darauf an, worauf“; weder zu lasch noch pauschal zu streng.
3. „Fehler melden“ und Hinweis auf Fachquelle (Arzt, Hebamme, Tierarzt, Zertifikat) bei jedem roten oder unklaren Ergebnis.
4. Für begrenzte Lebensphasen (Schwangerschaft) ein Einmalpreis oder kurzer Zeitraum statt Dauerabo.

### B3 Körper und Aussehen (Formwerk, Haltungscheck, Haarbild, Farbsaison, Lächelcheck) · Bericht 03

1. Feste Aufnahme-Schablone (gleiche Perspektive, Licht-Tipp), sonst kein Vergleich.
2. Vergleich nebeneinander und Zeitstrahl mit Erinnerung alle paar Wochen.
3. Keine Gesamtnote für den Menschen; nur Merkmale, Verlauf und Tipps; 18+ wo üblich.
4. Keine Messwerte, die nach Medizin klingen, ohne klare Einordnung als Schätzung.
5. Offene Konzeptfrage: Haltungscheck gegen Video-Konkurrenz; Farbsaison braucht einen anderen Vorsprung als „Kleidung im Laden prüfen“.

### B4 Verkaufen, Preise und Kleidung (Wiederwert, Verkaufsklar, Kartenwert, Kaufradar, Stilfaden) · Bericht 04

1. Euro und deutsche Plattformen (Vinted, Kleinanzeigen, eBay, Cardmarket) zuerst.
2. Erzielte Preise von Angebotspreisen trennen; nichts „echte Verkäufe“ nennen, was geschätzt ist.
3. Inseratstexte sachlich, mit abgefragtem Zustand und Mängeln, ohne Floskeln.
4. Kartenpreise nicht hinter einer harten Schranke (die Konkurrenz zeigt sie gratis).

### B5 Besitz, Werte und Zuhause (Fundwert, Möbelwert, Habgut, Leichtraum, Handfest) · Bericht 05

1. Wert immer als Spanne mit Sicherheitsstufe und Preisquelle; Hinweis auf Gutachter bei hohen Werten.
2. Eigenes Wissen eingeben (Marke, Stempel, Material) und neu auswerten.
3. Inventar: je Gegenstand Beschreibung, Neuwert, Kaufpreis, Kaufdatum, Foto, Beleg; „geschätzt“ und „belegt“ getrennt.
4. Export immer frei (PDF, Liste), auch ohne Abo.

### B6 Alltag, Natur und Schriftliches (Wandklar, Rasenrat, Fangbuch, Briefklar, Rotstift) · Bericht 06

1. Foto, deutsches Fachwissen und fertiges Schriftstück verbinden (Mängelanzeige, Antwortbrief, Fangbuch).
2. Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ (Schonmaß, Notenschlüssel, Fristen).
3. Noten und Fristen auf dem Gerät rechnen, nicht von der KI raten lassen.
4. Tägliche Gratis-Auswertungen statt harter Schranke.

## Erlebnis-Zahl (ab Fassung 2.2)

Neben der Punktzahl hat jede App eine zweite Zahl von 0 bis 100 für das Erlebnis: Nutzen, Finden, Gefühl,
Wiederkommen, Menschen (je 20). Kennzahlen, Schwellen und Messweise: `docs/ERLEBNIS_KENNZAHLEN.md`. Sie gilt hiermit.
Die Funktions-Abdeckung (N5, N6) kommt aus den Funktionstabellen `docs/branche/funktionen/<App>.md`.

Einschränkungen des Messlatten-Strangs:
- Noten simulierter Nutzer (G1) zählen nie allein. Punkte gibt es nur für den **Abstand** zum stärksten Konkurrenten
  (G2) und für Blindvergleiche. Absolute KI-Noten für „Spaß“ sind Rauschen.
- Zeiten der Konkurrenz aus Store-Videos (N1, F5) sind Schätzwerte und werden so gekennzeichnet.
- Ohne Gruppe 5 ist die Erlebnis-Zahl bei 80 gedeckelt und heißt „vorläufig (ohne Menschen)“.
- Die Erlebnis-Zahl vergibt der unabhängige Prüfer, nicht der bauende Strang.
- „Übernehmen“ aus den Funktionstabellen heißt: die Funktion, nicht Aussehen oder Wortlaut der Konkurrenz. Und nicht
  jede gute Funktion gehört in jede App: Ballast (N6) kostet Punkte.

## Belegfotos (Pflicht ab Fassung 2.1)

Ohne diese Fotos gilt ein Punkt höchstens als „teilweise“. Die Fotos müssen neuer sein als der letzte Code-Stand der
App und liegen unter `docs/qualitaet/<App>/`.

1. Zustimmung vor dem ersten Foto · 2. Kamera mit Datenschutz-Satz · 3. ganzes Ergebnis bis zum Ende ·
4. Ergebnis korrigieren · 5. Profil mit „Abo kündigen“ · 6. Bezahlseite mit sichtbarem Preis · 7. dunkle Darstellung ·
8. größte Schrift.

**Texte gegen das Soll prüfen:** Nach jeder Umstellung alle Texte der App durchsuchen. Verspricht ein Text etwas, das
das eigene Soll verbietet (zum Beispiel eine Note oder Zahl), ist das ein Befund „hoch“ und kostet den Soll-Punkt.

## Kennzahlen

Die messbaren Werte mit Schwellen stehen in `docs/SCHLEIFE.md` unter „Kennzahlen“. Für die Stufe „Gemessen“ (bis 92)
müssen Erkennungsrate, Wiederholbarkeit, Dauer der Auswertung und Abstürze über der Schwelle liegen. Eine Messung
schlägt jede Einschätzung.

## Fehlerliste (gilt für alle)

- Eine Verbesserung wortgleich und im gleichen Aussehen in alle Apps kopieren (Apple wertet das als Spam, Regel 4.3).
- Bezahlschranke direkt nach dem Fragebogen, bevor ein Ergebnis zu sehen war.
- Wochenabo als Standard, verstecktes Schließen, Jahresabbuchung nach vergessener Testphase.
- Eine einzelne, scheingenaue Zahl; wechselnde Ergebnisse für dasselbe Foto.
- Erfundene oder nicht belegte Datenquellen.
- Allgemeinplätze statt eines nächsten Schritts.
- Gesamtnoten für Menschen, medizinisch klingende Aussagen.
- Daten einsperren (kein Export, Verlust nach Abo-Ende).

## Abwägung, die erst echte Zahlen entscheiden

Laut RevenueCat 2026 (Bericht 00) zahlen bei harter Bezahlschranke 10,7 % bis Tag 35, bei weicher 2,1 %; die Bindung
nach einem Jahr ist gleich. Nutzer hassen die harte Schranke, sie bringt aber mehr Zahler. Unsere Linie für den Start:
ein echtes Gratis-Ergebnis (A1), danach die Bezahlseite. Nach dem Start je App mit echten Zahlen prüfen.

## Offen für Fassung 2

- Übergreifender Bericht `docs/branche/00-uebergreifend.md` (Zahlen zu Testphasen, Bezahlschranken, Bindung).
- Deutsche Store-Daten, Reddit-Stimmen, die dünn belegten Apps (Stilfaden, Kaufradar, Zutatenklar, Pfotencheck,
  Entdeckerfuchs, Lächelcheck, Leichtraum, Handfest, Restlos, Menüwahl).
- Namensprüfung Restlos (im Store gibt es „Restlos Glücklich“).
