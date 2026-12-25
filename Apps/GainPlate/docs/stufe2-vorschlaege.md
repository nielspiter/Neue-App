# Stufe 2: Vorschläge für eine eigene Gestaltung (Auftrag A-2026-12-05-8)

- Datum: 5.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5 (Recherche selbst, ohne Sonnet-Helfer)
- Quelle: Arbeitskopie Zweig `claude/zugang2-gainplate-stufe2`, Commit `03aa0dfb` (git rev-parse --short HEAD);
  gelesen: `AUFGABEN.md`, `APP.md`, `SOLL.md`, `FASSUNGEN.md`, `PRUEFLISTE.md`, `docs/durchklick-2026-12-04.md`,
  `Sources/Design/SurfaceStyle.swift`, Ansichten der neuen Oberfläche (`NewTodayView`, `NewTodayPages`, `NewEntrySheet`,
  `NewSearchSheet`, `NewBarcodeFlowView`, `NewProgressView`, `NewProfileView`, `NewQuickSheets`), Texte `np*`, `ns.*`, `nt*`.
- Nur eine Vorschlagsliste. Gebaut wird erst nach Niels' ausdrücklichem Ja (AUFGABEN.md, „Planänderung 4.12.“).

## Was über Cal AI belegt ist und was nicht

- Belegt (öffentlich, über Suchtreffer): App-Store-Eintrag „Cal AI - Calorie Tracker“ (id6480417616); Foto-Schätzung
  in Sekunden, die man vor dem Speichern berichtigt; Strichcode; Ziele für Halten, Abnehmen, Muskelaufbau; Kauf
  „Streak Restore“ (Serie gegen Geld zurückholen); vom Anbieter genannte Genauigkeit „etwa 90 %“; 4,8 Sterne.
- Aus den Projektunterlagen, hier nicht neu geprüft: Makrofarben Rot/Orange/Blau (AUFGABEN.md P2), Bezahlschranke nach
  dem Fragebogen, Abo-Ärger, Tracking und Werbepartner, englische Reste in der deutschen Fassung, US-Datenbank
  (SOLL.md Abschnitt 2 und „Abgleich mit der Cal-AI-Aufnahme“).
- Nicht belegt: genaue Farbwerte, Knopfformen, Symbole und Anordnung der Cal-AI-Bildschirme. App-Store-Seite und
  Website ließen sich aus dieser Arbeitsumgebung nicht direkt öffnen (Netz gesperrt); das Cal-AI-Inventar
  (`calai-bildschirm-inventar.md`) liegt nicht im Repo. Jeder Vorschlag ist daher als Abstand zur **nahen Fassung
  (Stufe 1)** formuliert, die laut AUFGABEN.md bewusst eng an Cal AI liegt.

Grundsatz: Bedienbarkeit hat Vorrang. Zeigt ein Test die Stufe-1-Art klar besser, bleibt sie (AUFGABEN.md P2).
Alles Aussehen läuft über `SurfaceStyle.stage2`; viele Punkte sind daher nur Werte umstellen.

## Kurzliste: die 5 besten

1. ★ **Nr. 1** Eigene Nährwert-Farben statt Rot/Orange/Blau.
2. ★ **Nr. 3** Eigene Formensprache: abgerundet-eckige Knöpfe, Karten mit feinem Rand statt Schatten.
3. ★ **Nr. 9** Foto-Ergebnis zeigt eine ehrliche Spanne und woher die Zahl kommt.
4. ★ **Nr. 12** Suche: deutsche Treffer zuerst, mit Herkunft je Zeile (BLS, Packung, eigene Werte).
5. ★ **Nr. 17** „Tage mit Einträgen“ statt Serie, ohne Kauf zum Zurückholen.

## Vorschläge

| Nr | Bildschirm | Was anders wird | Warum (Nutzen, Abstand zu Cal AI) | Aufwand | Risiko |
|---|---|---|---|---|---|
| 1 ★ | Heute, Kacheln, Tagesübersicht, Fortschritt | Nährwert-Farben neu: Eiweiß Petrol (z. B. 0x1F7A80), Kohlenhydrate Weizengelb/Ocker (0xC9962B), Fett Salbeigrün-Oliv (0x7A8F4E); Werte in `stage2.proteinAccent/carbsAccent/fatAccent`. Seite „Was die Farben bedeuten“ passt sich mit an. | Stufe 1 nutzt genau Rot/Orange/Blau, was AUFGABEN.md P2 als Cal-AI-Farben ausschließen wollte. Farben sind das Erste, was Prüfer und Nutzer vergleichen. Ruhigere Töne passen zu „ohne Druck“. | klein | Niels wünschte „übliche Ernährungsfarben“ (Durchklick P1); vorher mit ihm abstimmen. Kontrast und Farbsehschwäche prüfen (Petrol/Oliv nicht zu nah). |
| 2 | Ganze App | Grundfläche warmes Hellgrau („Papier“, z. B. 0xF6F4EF) statt kühlem 0xF4F4F6; Hauptknopf Tiefgrün (z. B. 0x1E4D3A) statt Schwarz; dunkles Design Anthrazit statt reinem Schwarz. | Eigenes Gesamtbild mit einem Satz Werte; Grün passt zu „Teller/Essen“, schwarze Kapsel-Knöpfe sind typisch für die nahe Fassung. | klein | Zu viel Grün wirkt wie „Diät-App“; Lesbarkeit der weißen Schrift auf Grün prüfen (Kontrast mind. 4,5:1). |
| 3 ★ | Alle Knöpfe und Karten | `buttonShape` von Kapsel auf `.rounded` (Radius ca. 14), Höhe 52 statt 56; Karten `cardStyle(shadow: false, border: true)`, Radius 16 statt 20. | Sichtbar andere Formensprache bei gleicher Bedienung; die Schalter dafür gibt es in `SurfaceStyle` schon. | klein | Gering; Tippflächen bleiben groß genug (über 44 pt). |
| 4 | Heute, Nährwert-Kacheln | Drei Kacheln senkrecht als schmale Zeilen mit Balken (`tileArrangement = .vertical`), Reihenfolge Eiweiß, Kohlenhydrate, Fett bleibt. | Andere Anordnung als drei Kacheln nebeneinander; Zahlen sind auf kleinen iPhones und mit großer Schrift besser lesbar. | klein | Seite wird etwas länger; „Heute eingetragen“ rutscht nach unten. Vorher auf iPhone SE ansehen. |
| 5 | Heute, Kalorien-Karte | Statt Ring ein „Teller“: Kreis mit hellem Tellerrand, gefüllt in Abschnitten je Mahlzeit (Frühstück, Mittag, Abend, Zwischendurch); große Zahl daneben, nicht im Ring. | Greift den App-Namen auf, eigenes Bild statt Fortschrittsring; zeigt nebenbei, wann am Tag gegessen wurde. | mittel | Darf nicht verspielt wirken; muss ohne Farbe (VoiceOver, Schutzfall „wenige Zahlen“) genauso verständlich sein. |
| 6 | Heute, Wisch-Karten | Die 3 Wisch-Seiten (Makros / Ballaststoffe, Zucker, Natrium / Schritte, Wasser) als eine Karte mit „Mehr Nährwerte“ zum Aufklappen. | Nichts versteckt sich hinter Punkten, die viele übersehen; andere Anordnung als Wischseiten. | mittel | Aufgeklappt wird Heute länger; Zustand merken. |
| 7 | Heute, Wochenleiste | Woche beginnt Montag, deutsche Kürzel (Mo, Di …), Tage mit Einträgen als gefüllter Punkt unter der Zahl statt Ring um den Tag. | Gewohnte deutsche Woche; ruhigere, eigene Darstellung. | klein | Gering. |
| 8 | Heute, „Heute eingetragen“ | Liste nach Tageszeit gruppiert (Frühstück, Mittag, Abend, Zwischendurch, mit Summe je Gruppe) statt reiner Zeitliste. Zuordnung läuft schon über die Mahlzeit beim Eintragen (`np11.slot`). | Deutsche Essgewohnheit, leichter zu überblicken; bekanntes Element aus Fassung 1, mit benanntem Nutzen zurückgeholt. | mittel | Mehr Überschriften; bei 1–2 Einträgen am Tag Gruppen ausblenden. |
| 9 ★ | Foto-Ergebnis | Unter der großen Zahl eine Spanne („meist zwischen 520 und 640 kcal“) und eine Zeile „geschätzt aus deinem Foto“; die Spanne kommt aus der vorhandenen Messung (SOLL.md „Spanne und Stufe nach Messung“). | Ehrliche Schätzung statt scheinbar genauer Zahl; laut Anbieter liegt Cal AI bei etwa 90 % Genauigkeit, gemischte Gerichte gelten als Schwachstelle. Eigene Funktion mit echtem Nutzen. | mittel | Zwei Zahlen können verunsichern (Durchklick P3: zu oft „ca.“); nur eine Zeile, kein zweites „ca.“. |
| 10 | Foto-Ergebnis, Mengen-Blatt | Bestandteile als Liste mit Gramm-Feld und Schnellwahl „weniger / passt / mehr“ statt Portionsfaktor allein; Summe rechnet beim Tippen mit. | Korrigieren ohne Rechnen, vor allem bei gemischten Tellern. | mittel | Mehr Bedienelemente auf einer Seite; Schnellwahl muss der Hauptweg bleiben. |
| 11 | Eintragen-Blatt (Mittelknopf) | Wortwahl als Tätigkeit: „Teller fotografieren“, „Packung scannen“, „Lebensmittel suchen“, „Bewegung eintragen“, „Wiegen“; der zuletzt benutzte Weg steht oben. Eigene Symbole in gleichem Linienstil. | Klarer für Leute ohne Vorwissen (Durchklick P5, P10); eigene Reihenfolge und Begriffe. | klein | Wandernde Reihenfolge kann irritieren; alternativ nur eine Markierung „zuletzt“. |
| 12 ★ | Suchen-Blatt | Deutsche Treffer zuerst (BLS 4.0, sobald Niels Ja sagt; bis dahin Grundlebensmittel), jede Zeile mit kleinem Herkunftsetikett: „BLS“, „Packung“, „eigene Werte“, „geschätzt“. | Behebt Niels' Hauptklage (Durchklick P4: Rotkohl ohne Treffer); Cal AI hat laut Projektunterlagen eine US-lastige Datenbank. Herkunft schafft Vertrauen. | mittel (mit BLS groß) | BLS-Mitgabe im App-Paket muss beim MRI geklärt sein (AUFGABEN.md D20); Quellenangabe Pflicht. |
| 13 | Suchen-Blatt, Mahlzeit-Detail | Ein Wort für eins: überall „Merken“ / „Gemerkt“ mit Lesezeichen-Symbol (heute gemischt „Speichern“, „Gespeichert“, „Merken“). | Weniger Verwirrung (Durchklick P6); eigene Wortwahl. | klein | Texte DE + EN, `check_strings.py` muss grün bleiben. |
| 14 | Strichcode-Ergebnis | Nach dem Scan direkt Vergleich „je 100 g“ und „deine Menge“ nebeneinander, Ampel-frei; bei bekanntem Produkt „Wie letztes Mal: 150 g“. | Schneller bei Wiederholungen; eigene Funktion statt reiner Ergebnis-Karte. | mittel | Vorschlag „wie letztes Mal“ darf nicht automatisch eintragen. |
| 15 | Ziel und Tempo (Fragebogen, Plan) | Fertiger Plan als kurzer Satz oben („Du isst etwa 2.600 kcal am Tag und 120 g Eiweiß, dein Gewicht steigt langsam“), darunter Zahlen zum Antippen. | Verständlich ohne Fachwissen; eigene Darstellung statt Zahlen-Übersicht. | klein | Satz muss für Halten, Aufbauen, Körperumbau passen (P8-Regeln, `NewSurfaceWording`). |
| 16 | Tagesübersicht (Antippen des Kalorienbereichs) | Bleibt ohne Punktzahl; je Nährwert ein Satz „erreicht“ / „noch offen“, Haken statt Farbe. | Cal AI bietet laut Projektunterlagen einen Tagesscore; GainPlate bewertet das Essen bewusst nicht (SOLL.md, Schutz). | klein | Gering. |
| 17 ★ | Fortschritt, Serie | „Tage mit Einträgen: 5 von 7 diese Woche“ statt Serie in Folge; ein ausgelassener Tag setzt nichts auf null; eigenes Symbol (Haken im Kreis) statt Flamme. Kein Kauf, kein Zurückholen. | Weniger Druck, passt zum Schutzgedanken; Cal AI verkauft „Streak Restore“. Klarer Abstand bei echtem Nutzen. | klein | Wer Serien mag, vermisst sie; Entscheidung „Serien offen“ liegt bei Niels (AUFGABEN.md D29). |
| 18 | Fortschritt, Gewicht | Kurve als geglätteter Wochenwert mit hellem Band für Tagesschwankung; dazu ein Satz („In 4 Wochen etwa +0,8 kg“). | Tagesausreißer verunsichern weniger; eigene Darstellung. | mittel | Rechnung erklären (Hilfe-Text); im Schutzfall ohne Gewichtszahlen wie bisher. |
| 19 | Fortschritt | Wochenrückblick am Sonntag als kleine Karte: Ø kcal, Tage mit Einträgen, Gewichtsänderung, ein Satz. Kein Pop-up, keine Mitteilung ohne Einschalten. | Ruhiger Überblick; Wochen-Energiebilanz fehlt laut SOLL.md noch. | mittel | Darf nicht wie Bewertung klingen. |
| 20 | Profil | Erste Karte oben: „Deine Daten bleiben auf diesem iPhone. Kein Konto, kein Tracking.“ mit Link zu „Export und Sicherung“. | Sichtbarer Vorteil (laut Projektunterlagen hat Cal AI Tracking und Werbepartner); stimmt mit den Regeln „Nutzerdaten nur lokal“ überein. | klein | Satz muss exakt zur PrivacyInfo passen; KI-Foto geht kurz an den Proxy, das muss im Satz stehen. |
| 21 | Profil, Listen | Eigene Symbolfamilie (einheitlich Linie, eine Akzentfarbe) und Gruppen „Ich“, „Ziele“, „Daten“, „Hilfe“ statt einer langen Liste. | Durchklick P14 (Symbole anders als Cal AI); leichter zu finden. | klein | Gering. |
| 22 | Bezahlseite (erst nach 11.12.) | Zeile „Kein Tracking, keine Werbung“, klare Testdauer (14 Tage) mit Erinnerung 2 Tage vor Ende, kündigen-Hinweis oben. Bezahlseite erst nach dem ersten Foto-Ergebnis, nicht direkt nach dem Fragebogen. | Ehrliche Bezahlseite (Projektregel); Cal AI hat laut Projektunterlagen Abo-Ärger und Schranke nach dem Fragebogen. | mittel | Bis 11.12. nicht anfassen (Einspruchsfrist, SOLL.md); Bezahlseite liegt im Kern (`PaywallView`), Änderung trifft alle Apps. |
| 23 | Ganze App, Zahlen | Zahlen in gerundeter Schrift (SF Rounded) und mit deutschem Tausenderpunkt; Einheiten klein daneben. | Eigener, freundlicher Charakter bei gleicher Lesbarkeit. | klein | Mit großer Schrift (Dynamic Type) prüfen. |
| 24 | Training-Blatt | Ergebnis als „etwa 250 kcal, dein Tagesziel bleibt gleich“ in einer Zeile; häufige Arten (Gehen, Rad, Kraft) als große Knöpfe oben. | Klar, was Bewegung bewirkt (Durchklick P11); eigene Führung. | klein | Hängt an Niels' Entscheidung zu D7 (Verbrauch neben Bilanz). |

## Hinweise zur Umsetzung

- Nr. 1–4, 7, 23 sind fast nur Werte in `SurfaceStyle.stage2`; danach `SurfaceStyle.current` auf `stage2` stellen.
- Nr. 22 und alles, was `PaywallView` oder `TabShell` berührt, ist Kern: trifft alle Apps, nur mit Z1.
- Keine fremden Bilder, Logos oder Texte von Cal AI; eigene Symbole aus SF Symbols, eigene Texte DE + EN.
- Vor dem Umstellen: Bilder der nahen Fassung (D38) neben die Stufe-2-Bilder legen, damit Niels vergleichen kann.

## Quellen

- App Store, Cal AI - Calorie Tracker: https://apps.apple.com/us/app/-/id6480417616
- Product Hunt, Cal AI: https://www.producthunt.com/products/cal-ai
- TechCrunch, Gründer von Cal AI: https://techcrunch.com/?p=2979629
- CBS News, Cal AI: https://www.cbsnews.com/newyork/news/zach-yadegari-cal-ai-founder-long-island
- Bericht „Cal AI Review“ (Genauigkeit, gemischte Gerichte): https://eatproteins.com/cal-ai-review/
- Projektunterlagen: `Apps/GainPlate/AUFGABEN.md`, `Apps/GainPlate/SOLL.md`, `Apps/GainPlate/PRUEFLISTE.md`,
  `Apps/GainPlate/docs/durchklick-2026-12-04.md`, `Apps/GainPlate/Sources/Design/SurfaceStyle.swift`

Die Inhalte der Weblinks stammen aus Suchergebnissen; die Seiten selbst waren aus der Arbeitsumgebung nicht abrufbar.
