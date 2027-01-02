# Trinota (Ordner `Bauchgefuehl`)

> **Fassung 4 „Bauchlinie“ (25.12.2026).** Geht allem Älteren vor. Noch nicht auf einem Gerät gesehen.
> - **Zeichen der App:** die Bauchlinie (`BellyLine.swift`), sie wächst stufenlos mit der Woche. Malve gehört allein dem Bauch, Knöpfe sind tintenfarben.
>   Im Bauch liegt die Frucht, mit der die App vergleicht (`Fruit`, Zeichnungen in `FruitPaths`): ein Satz für alle 39 Wochen, nur Malvetöne,
>   überall dasselbe Licht. Die frühere neutrale Form ist entfallen. „Ich“ zeigt die eigenen Angaben im Bauch; Sprache, Abzeichen, Rechtliches und
>   Löschen stehen unter „Einstellungen“.
> - **Vier Reiter:** Heute, Essen, Werkzeuge, Ich. Die Woche öffnet sich vom Bauch auf „Heute“ aus.
> - **Urteil:** Solange eine Frage offen ist, die Angabe unsicher oder die Liste unvollständig ist, steht „Noch nicht essen“ da (`ResultHeadline`), das Risiko direkt darunter.
>   Drei Urteile mit eigenem Zeichen und Wort überall (`VerdictLabel`): Passt, Kommt darauf an, Lieber nicht.
> - **Anrufen:** Ein Hörer steht nur an Knöpfen, die wirklich wählen. Ohne eingetragene Nummer heißt der Knopf „Nummer eintragen“.
> - **Eigene Begrüßung und Bezahlseite** (`WelcomePage`, `TrinotaPaywall`); der vollständige Hinweis liegt einen Tipp entfernt (`NoticeSheet`).
>   Die Bezahlseite hängt am Kern-Haken `EnvironmentValues.paywallPage`; ohne ihn zeigt der Kern seine eigene.
> - **Neuer Listeneintrag Spiegelei** (`friedegg`): gleiche Aussage und Quelle wie das weiche Ei (Gesund ins Leben). Sonst keine neue medizinische Aussage.
> - **Fotos vor dem Store:** Beispielfotos sind belegt frei (`BILDNACHWEISE.md`), aber fremd. Schöner wäre ein eigenes Foto eines Tellers von oben
>   für Begrüßung und Bezahlseite.

> **Neue Gestaltung zum Testen (31.12.2026).** „Heute“ gibt es zusätzlich mit der Bauchlinie als Zeitleiste (Entwurf im Blindvergleich 3:0, 7,7 zu 6,7).
> - **Umschalten:** Ich, Einstellungen, „Gestaltung zum Testen“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
>   „Alles löschen“ setzt zurück. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
> - **Bild** (`Views/BauchzeitView.swift`, Regeln und Anordnung `Bauchzeit.swift`): gefüllt bis heute, außen die Linie der Woche 40, dazwischen als einziges Farbband die
>   nächste nicht abgehakte Untersuchung, ihr Name hängt mit einem Strich daran (Antippen öffnet den Vorsorge-Fahrplan, dort stehen alle weiteren). Keine Wochenlinien.
>   Unter der Uhr bleibt die Kurve am Hals (`BellyLine.throat`), Band und Linie laufen spitz zusammen (`BauchBand`, `BauchBogen`). Griff ziehen, Pfeile im Griff oder
>   rechts daneben tippen wählt eine andere Woche; oben stehen dann ihre Zahl, Pfeile und „Heute“. „Ziehen: andere Woche“ steht am Griff bis zur ersten Nutzung
>   (`bauch.knowsGrip`). VoiceOver: einstellbar. Tipp in den Bauch öffnet die Woche, dort steht „kein Maß für deinen Bauch“.
> - **Frühe Wehen:** genau die Regel des Wehen-Timers (`ContractionMath.advice == .early`) und die vorhandenen Schutztexte, dazu die letzten vier Wehen.
>   Ohne eingetragene Nummer heißt der Knopf „Nummer eintragen“.
> - **Foto-Ergebnis** (`Views/PlateHeader.swift`): Das Foto führt über die ganze Breite bis an den oberen Rand (gut ein Drittel der Seite, `PhotoHeader`); unten darauf der Name des
>   Gerichts, oben Teilen und Schließen. Das Urteil steht direkt darunter, Warnungen in ihrer Farbe, die drei Antworten in einer Zeile. Kein Bauch auf dieser Seite. Darunter bei jeder Stufe gleich: Urteil, Risiko, Frage mit Antworten oder der
>   Satz, was zu tun ist, dann Grund und Hinweise. Drei Stufen: Urteil (44), Frage oder Satz (22), alles Übrige in einer Größe (17, kleine iPhones 16), auch Anmerkungen zum Foto;
>   nur der allgemeine Hinweis steht in 13. Die drei Antworten sehen gleich aus (Umriss). „Passt“ steht nie allein: Der Titel nennt die Bedingung („Passt, wenn ganz durchgegart“, sonst „Passt, wenn das stimmt“, `ResultHeadline.titleKey`), mit eigenem Zeichen und Blau statt Grün (`Pass.check`, auch an der Zutat), darunter bei „durchgegart“ EINE Aussage („Schau innen nach, ein Foto zeigt das nicht. Sonst fällt auf diesem Bild nichts auf.“), sonst „Selbst prüfen“ mit den Schritten; die Begründung steht dazu bei der Zutat (beim einzigen Gericht entfällt sie nur, wenn sie nichts weiter sagt als der Titel, `FittingCondition.isOnlyCooked`); VoiceOver und der geteilte Text nennen sie ebenso, nur die Verlaufsliste bleibt kurz. Die Auswertung ist dieselbe. Der allgemeine Hinweis liegt fest am unteren Rand (`EstimateNotice`, auch im Verlauf): Schätzung, kann sich irren, keine medizinische Beratung, Hebamme oder Praxis, in höchstens drei Zeilen; der volle Wortlaut samt Erkennung hinter „Mehr“. Unsichere Erkennung und Anmerkungen des Dienstes stehen offen beim Teller. Auf kleinen iPhones ist das Foto niedriger (`PlateSize.photo`), dort beginnt es unter der Statusleiste. Bei „Lieber nicht“ steht „Selbst prüfen“ erst bei den Zutaten.
>   „Lieber nicht“ sagt Urteil, Grund und was jetzt zu tun ist je einmal (`AvoidWords`); nennt der Grund das Risiko, entfällt dessen eigene Zeile. Grund und Rat der strengsten Zutat stehen nur oben; in der Liste hat sie Name und Quelle, bei „Kommt darauf an“ auch das Risiko. Die Quelle nennt dort nur Name und Stand; „zu prüfen bis …“ steht bei „Quellen“ und hinter „Mehr“. Nach den Zutaten:
>   Noch etwas prüfen, „Quellen“ als ruhige Zeilen mit Linie und Pfeil (`ResultLinkStyle`). „Stimmt etwas nicht?“ (berichtigen) steht rechts neben „Zutaten im Blick“, auch auf dem SE ohne Rollen sichtbar. Jede Zeile ist ein Block von `WholeBlocks`: Im ersten Bild schneidet der Knopf nichts an.
>   „Rohes gut waschen“ steht beim Rat, bei „Lieber nicht“ bei den Zutaten. „Ohne Antwort speichern“ steht unter den Zutaten.
>   Stufen zum Ansehen: `-shotResult ok|avoid|ask|many`.
> - **Foto-Ergebnis, Fassung vom 2.1.2027** (Entwurf im Blindvergleich 3:0; geht dem vorigen Punkt vor): Foto randlos bis unter die Uhr, Schließen links und Teilen rechts als weiße
>   Kreise, weißes Schild „Name, Beispiel“ unten links; darüber schiebt sich eine weiße Fläche mit runden Ecken (`PhotoHeader`, `PlateSize.overlap`).
>   **Platz:** Urteil, Grund, Rat, Hinweise und der Anfang der Zutaten gehören zum ersten Blick; das Foto bekommt, was übrig bleibt (`PhotoBlocks`, Grenzen `PlateSize.photo`).
>   **Zutaten:** Nur wenn gar nichts zu bedenken und nichts beantwortet ist (`ResultCalm.isCalm`), stehen sie hinter „Zutaten und Quellen“ (Blatt), darunter „Stimmt etwas nicht?“.
>   Was selbst zu prüfen ist, bleibt offen darüber. Bei jeder anderen Stufe bleibt die Liste offen, und die betroffene Zutat steht fett vor dem Grund.
>   **Uhr:** schwarz auf hellem Foto, sonst weiß auf dunklem Verlauf; gemessen wird das Stück Foto unter Uhr und Akku (`PhotoTop`, `ClockTone`). Beim Rollen wieder gewöhnlich.
> - **Foto ohne Urteil:** erst „nicht essen“, dann drei Schritte zum besseren Foto, dazu „Ohne Foto nachschlagen“. Beispiel: `-shotScan YES -shotUnreadable YES`.
> - **Bisheriger Aufbau:** ohne Termin und in den Bedienungshilfen-Schriftgrößen.

> **Fassung 3 (22.12.2026).** Wo ältere Abschnitte abweichen, gilt dies:
> - **Aussehen:** `Sources/Style.swift` (`Pass`), eine Akzentfarbe `#B23A7A`, Grund `#F6F8FB`, SF Pro. Seit Fassung 4 abgelöst.
> - **Termin:** Kalendertag `bauch.dueDay` ohne Uhrzeit; vier Wege (`DueInput`): Termin, Woche, letzte Periode mit Zykluslänge, Embryo-Transfer.
> - **Größe und Gewicht:** gerechnet in `Growth` (`Weeks.swift`): Robinson/Fleming 1975, Haase-Regel, Hadlock 1991. Keine getippten Werte.
> - **Warnzeichen:** `Warning.swift`, `UrgentView.swift` (Quelle CDC „Hear Her“). Die App wertet nichts aus und beruhigt nie.
> - **Ende:** `PregnancyPhase` (Geburt oder Verlust), `ClosingView.swift`. Danach keine Wochen, keine Baby-Inhalte, keine Erinnerungen; Einträge bleiben.
> - **Werkzeuge:** `Tools.swift`. Plus: Geburtsplan, Namen, Bauchfotos, Bericht. Eigene Einträge bleiben auch ohne Abo offen.
> - **Sprachen:** 8; Umschalten in der App wirkt sofort, auch auf die Seiten des Kerns und die Antworten der KI (`answer_language`,
>   wirkt erst nach Veröffentlichung des Proxys).

**Zweck:** In der Schwangerschaft Essen, Packung, Etikett, Speisekarte oder Getränk fotografieren und sofort sehen:
**Passt es, nur mit Vorsicht, oder lieber nicht?** Mit Grund und sicherer Alternative für jede Zutat.
Vorsichtige Orientierung, keine medizinische Beratung.

**Zielgruppe:** Schwangere in Deutschland, Österreich und der Schweiz (und englischsprachig), die im Alltag, im
Restaurant und beim Einkaufen unsicher sind, was sie essen dürfen (Rohmilchkäse, Sushi, Tiramisu, Koffein …).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.bauchgefuehl` |
| Proxy-ID | `pregnancy` (`proxy/src/recipes/pregnancy.ts`) |
| Abos | `bauchgefuehl.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `bauchgefuehl.premium.monthly` (5,99 €). Bewusst **kein Wochenabo** (Messlatte A4, Branchenbericht 02: Wochenabos wirken bei Schwangerschafts-Apps unseriös). Vorgabe des Inhabers (28.11.): 7 Tage kostenlos, danach Abo; ein Einzelkauf für seltene Anlässe liegt ihm als allgemeine Frage vor |
| Gratis | 3 Foto-Prüfungen; Lebensmittel-Liste, Koffein-Zähler, Folsäure-/Jod-Erinnerung und Verlauf immer frei |
| Aufbau (Zeile „Bauchgefühl“ in `docs/VARIANTEN.md`) | Menü mit großem Mittelknopf, Fragebogen mit Balken, Kacheln, mittig, Einstieg direkt mit Foto (drei Seiten vorher), Bezahlseite als Liste mit Test-Zeitleiste, Analyse als Liste zum Abhaken, runder Kamerarahmen, Fahrplan als Zeitleiste, Karten mit Rand, abgerundete Knöpfe mit Verlauf, getönter Hintergrund, runde Schrift halbfett |
| Farben | Malve `#B23A7A`; Stufen grün `#1F7A4D`, orange `#B45F00`, rot `#B3263F` (dunkel aufgehellt) |
| Datenschutz | `docs/bauchgefuehl/privacy.html`, `docs/bauchgefuehl/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Ampel je Zutat** (Passt, Kommt darauf an, Lieber nicht) mit Grund, Risiko beim Namen (Listerien, Toxoplasmose,
  Salmonellen, Alkohol, Koffein, Quecksilber, Vitamin A …) und besserer Alternative. Dazu „So sinkt das Risiko“,
  „Bitte selbst prüfen“ und „Gut für dich“ (Folat, Jod, Eisen …). Speisekarte: je Gericht Stufe und „Frag nach: …“.
- **Rot nur bei belegtem Risiko, Gelb mit Frage** (Bauvorgabe `SOLL.md`): Was von Zubereitung oder Herkunft abhängt,
  ist Gelb mit genau einer Ja/Nein-Frage („Ist das Ei ganz fest?“); die Antwort ergibt auf dem Gerät Grün oder Rot.
  Die Tabelle auf dem Gerät (`Sources/Lexicon.swift`, Gesund ins Leben 2018, EFSA 2015) setzt die Mindeststufe und
  steht mit Quelle bei der Zutat. Alkohol ist immer Rot, geringe Sicherheit nie Grün. Unlesbares oder abgeschnittenes
  Etikett ergibt kein Urteil, sondern „Bitte neu fotografieren“ (kostet keine Gratis-Prüfung). Nie „sicher“.
- **„Passt“ nur aus der geprüften Tabelle** (seit 28.12.2026): Jedes Wort des Namens und des Etiketts muss in `Lexicon.swift` oder im
  Wortschatz dazu (`KnownFoods.swift`, acht Sprachen) stehen. Alles andere ist „Nicht sicher, frag nach“, auch wenn die KI „ok“ meldet.
  Packungen ohne ganz gelesene Zutatenliste passen nie.
  Zusammengesetzte Wörter werden zerlegt: „Lachsbrötchen“ bekommt die Frage zum Fisch, „Leberpfanne“ ist Rot. Kennt die App nur den Namen des
  Gerichts nicht, aber alle Zutaten (mindestens zwei), stellt sie zwei kurze Fragen, „Ist nur drin, was in der Liste steht?“ und „Ist etwas Rohes, Rohmilch, Leber oder Alkohol dabei?“; nur Ja und dann Nein ergibt „Passt“.
  Neben „Nicht sicher“ steht immer „Prüf selbst: roh? Rohmilch? Leber? Alkohol?“ mit den Erklärungen der Tabelle. Salat und Obst „to go“, aus dem Beutel, vom Buffet oder von der Theke fragen immer; Tiramisu und Ähnliches fragt nach Ei und Alkohol.
  Roher Kuchen-, Keks- und Brownie-Teig ist Rot.
  Bekannte heikle Gerichte (Carbonara, Mousse, Schwarzwälder Kirschtorte, Rumtopf, Hai) schlagen immer die genannten Zutaten.
  Im Tee zählen Fenchel und Salbei wie der Tee selbst (auch „Fenchel, Anis, Kümmel“ ohne das Wort Tee), Mascarpone mit Löffelbiskuit fragt nach rohem Ei und Alkohol, geschnittenes Obst fragt immer. Auf Packungen entfällt die Frage nach Ei, Mayonnaise und
  Käse ohne Sorte. Ganze Tabelle zum Lesen und Prüfen: `docs/bauchgefuehl/tabelle-fachperson.md`.
- **Lange Zutatenlisten:** Der Dienst gibt höchstens 1.500 Zeichen zurück (Rezept, noch nicht veröffentlicht; bisher 400). Was länger ist, heißt
  „Nicht alles geprüft“ und verbraucht keine Gratis-Prüfung. **Vor der App muss das Rezept veröffentlicht sein:** Um 400 Zeichen erkennt die App
  eine Kürzung nur noch an „…“ oder am sichtbaren Abbruch (Komma, offene Klammer, Bindewort).
- **Medikamente, Nahrungsergänzung, Heilkräuter, Kosmetik** erkennt die App selbst (`Remedies.swift`, Suche und Foto) und bewertet sie nie
  (Vitamine als Zutat einer Packung zählen nicht dazu, und eine rote Zutat geht immer vor):
  Verweis auf Arztpraxis, Apotheke und, wo belegt, eine Beratungsstelle.
- **Mitteilungen** stehen ab Werk neutral auf dem Sperrbildschirm; genauer Text nur auf Wunsch (Ich, Einstellungen).
- **Koffein-Zähler** mit Tagesgrenze 200 mg (EFSA), Schnell-Knöpfe für typische Getränke, Koffein aus dem Foto
  wird auf Wunsch mitgezählt.
- **Schwangerschaftswoche** (SSW 23+4) aus dem Termin, Drittel, Tage bis zum Termin, Tipp der Woche je Drittel,
  Fahrplan durch die Drittel mit Ernährungs-Schwerpunkten (DGE: +250 kcal im zweiten, +500 kcal im letzten Drittel).
- **Folsäure und Jod abhaken** mit Serie und täglicher Erinnerung (Uhrzeit wählbar). Keine Mengen: die bespricht
  man mit Ärztin oder Hebamme.
- **Lebensmittel-Liste** mit 107 Einträgen, Suche und Bereichen, ohne Internet und ohne Foto; bei „kommt darauf an“ steht die Frage dabei, bei jedem Eintrag Quelle und Stand.
- **Fragebogen:** Begrüßung, Schwangerschaftswoche, Toxoplasmose (mit „weiß ich nicht“). Ernährungsform im Profil.
- **Verlauf** nach Tagen mit Ampel-Filter und Wochenzählung.

## Besonderheiten
- Kein Mindestalter. Hinweis „keine medizinische Beratung“ des Kerns ist an, zusätzlich unter jedem Ergebnis:
  „Bei Fragen zu deiner Gesundheit frag deine Hebamme oder Ärztin“ und die Quelle (Gesund ins Leben, DGE, EFSA).
- Die KI-Anleitung verbietet Aussagen zu Medikamenten, Symptomen und Gewicht, die Wörter „sicher/unbedenklich/garantiert“ und Behauptungen über Garstufe oder Rohmilch, die das Foto nicht zeigt.
- Schwangerschaftswoche ist eine Gesundheitsangabe: sie geht nur für die Auswertung mit, wird nicht gespeichert
  (steht so in der Datenschutzseite). Der Termin bleibt auf dem iPhone.
- Keine Bewertung von Körper oder Gewicht, Abzeichen belohnen nur Nachschauen und Vorsorge.
- App-Store-Hinweis für Niels: Kategorie „Gesundheit und Fitness“ oder „Essen und Trinken“, Beschreibung mit
  „Einschätzung, keine medizinische Beratung“.

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Bauchgefühl“ ist ein Arbeitsname; im Store z. B. „Bauchgefühl: Schwanger essen“.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos (Jahr, Monat) anlegen (wie in `docs/EINRICHTUNG.md`).
- Ideal vor dem Start: kurzer Blick einer Hebamme auf die Lebensmittel-Liste (`lex.*` in den Texten).

## Wünsche an den Kern
- **Einmalkauf** (nicht verbrauchbar) neben den Abos in `Purchases`/`PaywallView`, z. B. `bauchgefuehl.pregnancy` „einmal für die ganze Schwangerschaft“ (Messlatte B2.4).
- Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).
- „Ergebnis falsch? Melden“ als gemeinsamer Baustein (Messlatte B2.3), solange es keine Support-Adresse gibt, nur „Ergänzen und neu prüfen“.
- Die Ampel-Anzeige ist eigene App-Ansicht (`Sources/Views/Components.swift`).

## Datenblatt (Messlatte 3.0)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden nur diese Angaben übertragen, erst nach der Zustimmung,
über den Vermittler (Cloudflare) an den KI-Dienst (OpenAI), ohne Namen und ohne Speicherung beim Vermittler:

| Feld | Wann | Warum |
| --- | --- | --- |
| Foto vom Essen (verkleinert, ohne Ortsangaben) und ggf. Foto vom Etikett | bei jeder Prüfung | Auswertung |
| Freitext „Was ist das?“ | nur wenn ausgefüllt | Auswertung |
| Schwangerschaftswoche und Drittel (z. B. „23+4 (trimester 2)“) | wenn eingetragen | Hinweise je Drittel |
| Ernährungsform (vegetarisch, vegan, pescetarisch) | wenn gewählt | passende Alternativen |
| Toxoplasmose-Status (nur „immun“ oder „nicht immun“) | wenn gewählt | Erklärung bei rohem Fleisch; ändert die Stufe nicht, die Tabelle auf dem Gerät setzt rohes Fleisch immer auf Rot |
| Koffein heute in mg | wenn über 0 | Hinweis auf den Tagesrest |
| Sprache der App, Region | immer | Antwort in der richtigen Sprache |

Nicht übertragen: Termin, Verlauf, Antworten auf die Gelb-Fragen, Folsäure-Tage, Abzeichen. Angaben, die das Urteil
färben könnten, gehen nicht mit; die Antworten auf die Gelb-Fragen werden nur auf dem Gerät verrechnet.

## Bedarfsblatt (Messlatte 3.0)

- **Wer zahlt:** Schwangere, vor allem im ersten und zweiten Drittel, wenn die Unsicherheit am größten ist.
- **Wie oft:** mehrmals pro Woche (Einkauf, Restaurant, Einladung), über etwa sechs bis neun Monate.
- **Heutige Alternative:** kostenlose Liste von Gesund ins Leben, Hebamme, ChatGPT; Konkurrenz-Apps 10 bis 19 $/Monat.
- **Passendes Modell:** Einmalkauf oder fester Zeitraum für die Schwangerschaft (V4). Der Kern kann das noch nicht;
  bis dahin Jahr und Monat, kein Wochenabo. Gratis bleiben Liste, Koffein-Zähler, Erinnerung und Verlauf.
- **Zurückstellen, wenn:** der Freigabetest ein falsches Grün zeigt, das sich mit der KI-Anweisung nicht beheben
  lässt, oder Testpersonen die kostenlose Liste gleich gut finden. Die Entscheidung trifft der Inhaber.
- Kaufquoten der Konkurrenz sind Annahmen, keine Belege.

