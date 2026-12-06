# Wiederwert: Abgleich der neuen Oberfläche mit dem Leitbild Kleinanzeigen

Stand: 6.12.2026. Code-Stand: Worktree `wt-s`, Commit 8681643b (neue Oberfläche WW-0002 bis WW-0009 plus Schalter `-shotPreview`).
Verglichen wird das Leitbild-Inventar (K1 bis K20, Zweitbild Vinted V1 bis V9) gegen den Code der neuen Oberfläche. Nichts davon wurde auf einem Gerät gesehen; Swift ist hier nicht kompiliert.

## Kurzfassung (einfaches Deutsch)

1. Von 26 Punkten des besten Konkurrenten (Kleinanzeigen) sind 8 bei Wiederwert ähnlich da und 5 anders gelöst: zusammen 13 von 26, also die Hälfte.
2. 9 Punkte fehlen mit Absicht (kein Konto, kein Chat, kein Standort, keine KI-Preise, keine Extras). Das sind die Stellen, an denen Wiederwert ehrlicher oder einfacher sein will.
3. Wirklich offen sind nur 3 Punkte: Eintippen ohne Foto, Kategorie der Plattform, ein Antwortvorschlag für Nachrichten. Bei 1 Punkt (Abschalten der KI) ließ sich im Code nichts finden.
4. Rechnet man die absichtlichen Unterschiede heraus, ist die Neufassung bei 8 von 17 Punkten ähnlich und bei weiteren 5 anders gelöst.
5. Die Aussagekraft ist begrenzt: Das Inventar des Konkurrenten stammt aus Pressetext und Ratgebern, nicht aus echten Bildschirmen. Gleich aussehen kann ich damit nicht belegen, nur gleicher Ablauf.

## Einstufungen

- vorhanden-ähnlich: gleicher Ablauf und ähnliche Anordnung wie das Leitbild.
- vorhanden-anders: es gibt etwas Vergleichbares, aber anders gebaut oder mit weniger Umfang.
- fehlt: nicht vorhanden und nicht mit Absicht weggelassen.
- absichtlich anders: bewusst nicht oder anders (Grund steht dabei).
- unklar: im Code nicht gefunden, kann nicht beurteilt werden.

## Teil 1: Kleinanzeigen (Leitbild), Bildschirm für Bildschirm

Dateien: `Apps/Wiederwert/Sources/…`. Beleg des Inventars: B = im Pressetext oder Ratgeber belegt, M = nur Menüname oder Teilbeleg, N = nicht belegt (Angaben aus `leitbild-ww.md`).

| Nr | Leitbild (Beleg) | Wiederwerts neue Oberfläche (Code) | Einstufung |
|---|---|---|---|
| K1 | Startseite mit Suche und Kategorien (M) | Start ist der Stapel (`Views/StackView.swift`) | absichtlich anders: kein Marktplatz, der Stapel ist der eigene Start |
| K2 | Anmelden vor dem ersten Inserat (M) | kein Konto; Fragebogen und Zustimmung im Kern | absichtlich anders: Daten nur lokal, ohne Konto ist ein Vorteil |
| K3 | Einstieg „Anzeige aufgeben“ (B) | Mittelknopf der Menüleiste führt zur Kamera (Kern, `RootView`); Beschriftung „Erstes Teil fotografieren“ ist laut Bauplan ein offener Kern-Wunsch | vorhanden-ähnlich |
| K4 | Fotos wählen, bis 20 (B) | Fotoleiste mit bis zu 3 Fotos (Teil, Etikett, Mängel), Antippen vergrößert (`ResultForm.swift`, `photoStrip` in `ItemResultView.swift`); der Kern lässt höchstens 4 zu | vorhanden-anders: Leiste ja, Menge 3 statt 20 |
| K5a | KI füllt aus dem Foto vor; übernehmen, ändern, verwerfen (B) | Auswertung aus Foto, Angaben als Auswahlzeilen mit Bestätigen/Ändern (`FactPick.swift`, `Views/FactPickRows.swift`) | vorhanden-ähnlich |
| K5b | Stichworte tippen oder diktieren (B, Diktat nur iOS) | nur Hinweistext im Platzhalter „…tippen oder diktieren“ (`Recipe.swift:115`, Strings `scan.describe`); das Mikrofon ist das der iOS-Tastatur, kein eigener Knopf. Das Feld selbst liegt im Kern und ist nicht über einen Schalter zeigbar | vorhanden-anders |
| K5c | Inserat auch ohne Foto aus Stichworten | nicht im Code gefunden; laut Bauplan „später“ (braucht Textmodus im Kern) | fehlt |
| K6 | Kategorie als Zeile mit KI-Vorschlag (B) | `FactPick.Field` kennt nur Marke, Größe, Zustand; Gruppe (Kleidung, Schuhe …) bleibt intern ohne Zeile | fehlt |
| K7 | Titel und Beschreibung als Felder (B) | `ListingDraftSection` an Position 3 im Formular (`ResultForm.Section.listing`), Text je Plattform mit Reitern, „Ändern“ je Feld | vorhanden-ähnlich |
| K8 | Pflichtangaben je Kategorie als Auswahlfelder (M) | Marke, Größe, Zustand als Zeilen mit Wert rechts; Zustand als feste Stufenliste; ohne Beleg steht „bitte wählen“, nie ein erfundener Wert (`FactPick.swift`) | vorhanden-ähnlich (Belegregel ist ein eigener Zusatz) |
| K9a | Preisfeld mit Preisart Festpreis, VB, verschenken (M, teils B) | `PriceKind.swift`, `Views/PriceKindRow.swift`: Festpreis / VB zum eigenen Preis, „Zu verschenken“ als eigene Wahl; in den Text geht die Art nur bei Kleinanzeigen, bei Vinted und eBay bleibt er wie bisher, weil dort eine Entsprechung nicht belegt ist | vorhanden-ähnlich |
| K9b | KI-Preisvorschlag (angekündigt 17.11.2026, B nur über Pressebericht) | keine Preisvorhersage; nur „grobe Orientierung“, bleibt als offen markiert, Link zu verkauften Artikeln, „Wie letzter Verkauf“ | absichtlich anders: Messung traf nur 1 bis 6 von 20; Messlatte Nr. 37/38 (keine Scheinzahlen) |
| K10 | Versand oder Abholung als Wahl (M) | `ShippingSection` mit Paketgröße, DHL-Porto, Abholung, „Dir bleiben“ | vorhanden-ähnlich |
| K11 | Standort (N) | nicht vorhanden | absichtlich anders: Datenregel, Ort trägt man bei der Plattform ein |
| K12a | Gebührenhinweis vor dem Absenden (B) | Gebühren fließen in „Dir bleiben“ (`KeepLinesView`), kein eigener Hinweis-Bildschirm | vorhanden-anders |
| K12b | Kostenpflichtige Extras (Hervorheben, Top, Galerie) (B, Preise nur Drittblog) | nicht vorhanden | absichtlich anders: Extras sind Sache der Plattform |
| K13a | Vorschau der Anzeige (B) | Blatt „So sieht dein Inserat aus“ aus derselben Quelle wie die Übergabe (`ListingPreview.swift`, `Views/ListingPreviewSheet.swift`): Foto, Titel, Preis, Text, Hinweis, Knöpfe Teilen und Zurück | vorhanden-ähnlich |
| K13b | „Veröffentlichen“ direkt in der App (B) | nur Übergabe per Teilen-Menü, Kopieren, Plattform öffnen; keine Schnittstelle zur Plattform. Test am echten iPhone (W-12) laut Bauplan offen | vorhanden-anders |
| K14 | Bestätigung „Anzeige online“ mit Link (N) | eigene Seite „Übergeben, noch nicht online“ mit „Ja, ist online“, „Nächstes offenes Teil“, „Weiter fotografieren“, „Rückgängig“ (`AfterShare.swift`, `Views/AfterSharePage.swift`); „online“ setzt nur der Nutzer, kein Link | vorhanden-anders (ehrlicher Zustand statt Bestätigung) |
| K15 | Meine Anzeigen: Liste mit Bild, Titel, Preis, Stand; bearbeiten, löschen, verlängern (M) | `Views/SurfaceStackRow.swift`, `StackRowContent.swift`: Foto links, Titel, Preis oder „Preis offen“, Stand, nächste Aufgabe; langes Drücken mit Bearbeiten, Als verkauft eintragen, Löschen (`StackView.swift`, `surfaceMenu`). „Verlängern“ im Code nicht gefunden | vorhanden-ähnlich |
| K16a | Nachrichten, Chat (B) | nicht vorhanden | absichtlich anders: Chat gehört zur Plattform |
| K16b | KI-Antwortvorschlag auf Nachrichten (B) | nicht vorhanden; nahe dran: Preissenkungs-Nachricht und Gegenangebot-Beispiel im Reiter „Prüfen“ (`BargainView`), nicht als Antwortvorschlag | fehlt |
| K17 | Merkliste, Suchaufträge (M) | nicht vorhanden | absichtlich anders: Käuferseite, nicht Ziel |
| K18 | Einstellungen, KI abschaltbar (M) | Profil im Kern, Schalter „Grobe Preisorientierung anzeigen“ und Ladenhüter-Erinnerung; ein Schalter, der die KI-Auswertung abschaltet, ist im Wiederwert-Code nicht gefunden (Zustimmung liegt im Kern, nicht geprüft) | unklar |
| K19 | Bezahlvariante „Pur“ (M) | Bezahlseite des Kerns, 3 Teile gratis, Jahr/Monat aus dem Apple-Angebot, faire Grenze | absichtlich anders: anderes Modell, ehrliche Bezahlseite, keine Werbung |
| K20 | „Scanner“: Wert per Foto (nur über eine Quelle) | nur grobe Orientierung plus Link zu verkauften Artikeln | absichtlich anders: keine KI-Preise, Messung zu schwach |

Zusatz zu den Farben: Das Leitbild-Grün und Vinted-Türkis werden bewusst nicht übernommen; die neue Oberfläche nutzt Violett (`Design/SurfaceStyle.swift`). Das ist absichtlich anders und nicht gezählt.

## Teil 2: Zweitbild Vinted (Artikel hochladen)

| Nr | Leitbild | Wiederwert | Einstufung |
|---|---|---|---|
| V1 | Fotos, Mängel sichtbar | drittes Foto „Mängel“ in der Fotoleiste | vorhanden-ähnlich |
| V2 | Titel/Beschreibung, Mängel erwähnen | Titel/Text vorhanden; ob Mängel im Text stehen, im Code nicht geprüft (Zustandszeile zeigt sie) | unklar |
| V3 | Kategorie | keine Zeile | fehlt |
| V4 | Marke, „No brand“ | Markenzeile mit „ohne Marke“ (`FactPick.withoutValue`) | vorhanden-ähnlich |
| V5 | Zustand als Liste | Zustand als feste Stufenliste | vorhanden-ähnlich |
| V6 | Preis, „konkurrenzfähig“ | eigener Preis mit Preisart, ohne Preishinweis | vorhanden-anders |
| V7 | Paketgröße | `ShippingSection` | vorhanden-ähnlich |
| V8 | Prüfung nach dem Upload | liegt bei der Plattform, nicht Teil der App | absichtlich anders |
| V9 | Verkauf und Versand nach dem Verkauf | Fahrplan je Teil, „Als verkauft eintragen“, Versandschritt (`SellPlanView`) | vorhanden-anders |

## Zählung

Nur Kleinanzeigen (26 Zeilen, K5, K9, K12, K13, K16 in Unterzeilen geteilt):

| Klasse | Zeilen | Anteil |
|---|---|---|
| vorhanden-ähnlich | 8 | 30,8 % |
| vorhanden-anders | 5 | 19,2 % |
| fehlt | 3 | 11,5 % |
| absichtlich anders | 9 | 34,6 % |
| unklar | 1 | 3,8 % |

Nur Vinted (9 Zeilen): ähnlich 4, anders 2, fehlt 1, absichtlich anders 1, unklar 1.

Beide zusammen (35 Zeilen): ähnlich 12 (34,3 %), anders 7 (20,0 %), fehlt 4 (11,4 %), absichtlich anders 10 (28,6 %), unklar 2 (5,7 %).

Ohne die absichtlichen Unterschiede (Kleinanzeigen, 17 Zeilen): 8 ähnlich (47 %), 5 anders (29 %), 3 fehlt (18 %), 1 unklar (6 %). „Wie nah ist es am Konkurrenten“: Der Ablauf Foto, Formular, Preisart, Vorschau, Erfolgsmoment, Inserate-Liste ist nachgebaut; unterschiedlich bleiben Umfang (Fotos, Kategorie) und alles, was eine Plattform-Schnittstelle bräuchte.

## Die 5 wichtigsten Lücken

| Nr | Lücke | Grund | Geschätzter Aufwand |
|---|---|---|---|
| 1 | Direkt veröffentlichen und Gerätetest der Übergabe (K13b) | wichtigster offener Beleg laut Bauplan; die Vorschau ersetzt den Test nicht | Test am iPhone durch den Inhaber etwa 1 bis 2 Stunden; eine echte Plattform-Schnittstelle ist hier nicht abschätzbar (L, unklar ob möglich) |
| 2 | Eintippen ohne Foto (K5c) | Kleinanzeigen bietet Stichworte; braucht einen Textmodus im Kern, kann Wiederwert allein nicht bauen | L (mehr als ein Paket), Kern-Wunsch |
| 3 | Kategorie der Plattform (K6, V3) | bei Direktübergabe Pflichtfeld; Zuordnung je Plattform nötig | L |
| 4 | Mehr als 3 Fotos (K4) | Konkurrenten bis 20; der Kern schneidet bei 4 ab | M bis L, Kern-Wunsch |
| 5 | Diktat sichtbar machen (K5b) | heute nur Platzhaltertext; Feld und Mikrofon liegen im Kern | S bis M; ohne Kern-Änderung nur Texte |

Weitere, kleiner: Antwortvorschlag zum Kopieren (K16b, M, Bausteine in `BargainView` vorhanden); „Verlängern“ in der Inserate-Liste (K15, S, im Code nicht gefunden); Klarheit zum KI-Schalter im Profil (K18, S zum Prüfen).

## Worauf der Vergleich fußt

- **Inventar des Konkurrenten**: nur Text. Quellen sind die Pressemitteilung vom 11/2025 zum KI-Assistenten, Ratgeber (Wix, heise), Suchzusammenfassungen von giga, mobiflip, t3n, die Menünamen von kleinanzeigen.de und die Hilfeseite von Vinted. Die App-Store-Seiten und Bildbeschreibungen ließen sich nicht öffnen. Es gibt keine echten Bildschirme.
- **Belegstufen im Inventar**: nur 7 von 20 Kleinanzeigen-Bildschirmen sind klar belegt (K3 bis K7, K13, K16). 11 beruhen auf Menüname oder Teilbeleg, 2 (K11, K14) sind nicht belegt. Meine Einstufungen dort sind so belastbar wie diese Quelle: bei den „M“- und „N“-Zeilen sagt „ähnlich“ nur, dass der Ablauf passt, nicht dass die Anordnung stimmt.
- **K20 (Scanner)** ist nur über eine einzige Quelle belegt (04-Datei); die Preise der Extras stammen aus einem Drittblog; die Vinted-Hilfe wurde nur über die Suche gelesen.
- **Anordnung** (Reihenfolge Fotos, Titel, Beschreibung, Angaben, Preis, Versand) ist aus Pressetext und Ratgebern abgeleitet; der Bauplan nennt sie selbst als vor dem Bau zu prüfen. Farben, Abstände und Größen wurden gar nicht verglichen.
- **Wiederwert-Seite**: gelesen wurde der Code (Dateien und Kommentare), nicht die laufende App. Es gibt kein Bildschirmfoto der neuen Oberfläche in diesem Lauf, und nichts wurde kompiliert; ob eine Ansicht im Gerät wie beschrieben erscheint, ist ungeprüft. Die Zeilen K5b, K15, K18 beruhen auf Kommentaren und Dateinamen, nicht auf Ausführung.
- **Folge**: Die Zählung ist eine ehrliche Näherung („gleicher Ablauf“), kein Beweis für gleiche Oberfläche. Für ein belastbares Urteil bräuchte es die Store-Bilder des Konkurrenten und die privaten Bildschirmfotos `privat-w01` bis `privat-w07` aus dem nächsten Lauf.
