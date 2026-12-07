# Wiederwert: Abgleich mit dem Leitbild Kleinanzeigen, neuer Stand

Paket WW-0064. Stand: 6.12.2026, Code `claude/project-thread-e4wcma` @ f8b5b8a0 (`Apps/Wiederwert`, Kern nur dort, wo genannt).
Vorlage: Abgleich vom 6.12. (Stand 8681643b) auf Zweig `claude/project-thread-cznay1`, `koordination/projektordner/wiederwert/neue-fassung/abgleich-leitbild-6-12.md`.
Gelesen wurde der Code (Dateien, Kommentare, Texte), nichts davon lief auf einem Gerät, nichts wurde kompiliert (Wiederwert ist in der CI pausiert). Alle Dateien liegen unter `Apps/Wiederwert/` und heißen hier ohne diesen Vorspann.

## Kurz gesagt

1. Von 26 Punkten (Kleinanzeigen) sind jetzt 9 ähnlich und 7 anders gelöst: zusammen 16 von 26 (61,5 %). Vorher waren es 13 von 26 (50 %).
2. 9 Punkte fehlen mit Absicht (kein Konto, kein Chat, kein Standort, keine KI-Preise, keine Extras).
3. Nur noch 1 Punkt fehlt wirklich: Eintippen ohne Foto. Dafür gibt es ein Konzept (WW-0013), aber noch keinen Bau.
4. Drei frühere Lücken sind zu: Kategorie (K6, jetzt ähnlich), Antwortvorschlag (K16b, jetzt anders) und die Frage zum KI-Abschalten (K18, jetzt geklärt).
5. Grenze bleibt: Das Leitbild stammt aus Pressetext und Ratgebern, nicht aus echten Bildschirmen. „Ähnlich“ heißt: gleicher Ablauf, nicht gleiches Aussehen.

## Einstufungen

ähnlich = gleicher Ablauf und ähnliche Anordnung. anders = Vergleichbares da, aber anders gebaut oder kleiner. fehlt = nicht da und nicht mit Absicht weggelassen. absichtlich anders = bewusst nicht oder anders gelöst, Grund steht dabei.

## Teil 1: Kleinanzeigen, 26 Zeilen

| Nr | Leitbild | Wiederwert heute (Beleg) | Einstufung (vorher) |
|---|---|---|---|
| K1 | Startseite mit Suche und Kategorien | Start ist der Stapel: `Views/StackView.swift`, `Views/RootView.swift` (Reiter „Stapel“ zuerst) | absichtlich anders (gleich) |
| K2 | Anmelden vor dem ersten Inserat | kein Konto; Fragebogen und Zustimmung kommen aus dem Kern (`Recipe.swift` Zeilen 78 bis 86) | absichtlich anders (gleich) |
| K3 | Einstieg „Anzeige aufgeben“ | Mittelknopf der Menüleiste, Beschriftung „Fotografieren“ (`Views/RootView.swift:38`, Text `scan.button.new`); leerer Stapel zeigt „Teil fotografieren“ (`Views/StackView.swift:394`, `stack.scan.first.new`). Der frühere Kern-Wunsch zur Beschriftung ist damit erledigt | ähnlich (gleich) |
| K4 | Fotos wählen, bis 20 | Fotoleiste Teil, Etikett, Mängel, höchstens 3 (`ResultForm.swift:48`, `ListingPreview.swift:35`); der Kern lässt 4 zu | anders (gleich) |
| K5a | KI füllt aus dem Foto vor, übernehmen/ändern | Auswahlzeilen mit Bestätigen/Ändern (`FactPick.swift`, `Views/FactPickRows.swift`) | ähnlich (gleich) |
| K5b | Stichworte tippen oder diktieren | nur Hinweis im Platzhalter „tippen oder diktieren“ (`Resources/de.lproj/Localizable.strings:35`, `scan.describe`); Mikrofon ist das der iOS-Tastatur, kein eigener Knopf; Feld liegt im Kern | anders (gleich) |
| K5c | Inserat ohne Foto aus Stichworten | nicht gebaut; nur Konzept `docs/konzept-eintippen-ohne-foto.md` („nicht bauen“, braucht Textweg im Kern und Freigabe) | fehlt (gleich) |
| K6 | Kategorie als Zeile mit Vorschlag | neu: `PlatformCategory.swift` und `Views/PlatformCategoryRow.swift` (Zeile wie Marke/Größe, Wert rechts oder „bitte wählen“, Hinweis „Vorschlag … kann bei der Plattform anders heißen“), eingebaut in `Views/ListingCheckCard.swift:279` und `Views/StackItemEditCard.swift:62`. Nur Kleinanzeigen und Vinted, nicht eBay; nur mit der neuen Oberfläche | ähnlich (vorher fehlt) |
| K7 | Titel und Beschreibung als Felder | `ResultForm.Section.listing`, Text je Plattform, „Ändern“ je Feld (`ResultForm.swift`, `Views/ItemResultView.swift`) | ähnlich (gleich) |
| K8 | Pflichtangaben als Auswahlfelder | Marke, Größe, Zustand als Zeilen, ohne Beleg „bitte wählen“ (`FactPick.swift`) | ähnlich (gleich) |
| K9a | Preisfeld mit Festpreis, VB, verschenken | `PriceKind.swift`, `Views/PriceKindRow.swift`; Änderung auch nachträglich im Stapel (`Views/StackItemEditCard.swift:54`) | ähnlich (gleich) |
| K9b | KI-Preisvorschlag | keine Preisvorhersage, nur „Grobe Orientierung“ (`plan.header.estimate`, `Selling.swift`); Messung traf nur 1 bis 6 von 20 | absichtlich anders (gleich) |
| K10 | Versand oder Abholung | `Shipping.swift`, `Views/ShippingSection.swift` (Paketgröße, Porto, Abholung) | ähnlich (gleich) |
| K11 | Standort | nicht vorhanden; Ort trägt man bei der Plattform ein (Datenregel) | absichtlich anders (gleich) |
| K12a | Gebührenhinweis vor dem Absenden | Gebühren stecken in „Dir bleiben“; kurzer Hinweis in der Vorschau: `ListingPreview.feeNote` (`ListingPreview.swift:54`, Text `preview.fee` mit Stand der Gebühren). Noch kein eigener Bildschirm vor dem Teilen | anders (gleich, aber näher dran) |
| K12b | Kostenpflichtige Extras | nicht vorhanden; Sache der Plattform | absichtlich anders (gleich) |
| K13a | Vorschau der Anzeige | Blatt „So sieht dein Inserat aus“: `ListingPreview.swift`, `Views/ListingPreviewSheet.swift`, aufgerufen in `Views/ItemResultView.swift:498` | ähnlich (gleich) |
| K13b | „Veröffentlichen“ direkt in der App | nur Übergabe: Teilen, Kopieren, Plattform öffnen (`PlatformOpening.swift`, `ShareFailure.swift`); keine Schnittstelle. Test am echten iPhone nicht belegt | anders (gleich) |
| K14 | Bestätigung „Anzeige online“ | eigene Seite nach der Übergabe „noch nicht online“, „Ja, ist online“, „Nächstes offenes Teil“, „Rückgängig“ (`AfterShare.swift`, `Views/AfterSharePage.swift`, Texte `online.yes`, `stack.nextOpen`, `result.undo`); „online“ setzt nur der Nutzer, kein Link | anders (gleich) |
| K15 | Meine Anzeigen: Liste, bearbeiten, löschen, verlängern | `Views/SurfaceStackRow.swift`, `StackRowContent.swift`; Menü bei langem Drücken: Bearbeiten, Als verkauft eintragen, Löschen (`Views/StackView.swift:236`, `stack.row.menuHint`); Filter `StackFilter.swift`. „Verlängern“ im Code nicht gefunden, bei Kleinanzeigen Sache der Plattform | ähnlich (gleich) |
| K16a | Nachrichten, Chat | nicht vorhanden; Chat gehört der Plattform | absichtlich anders (gleich) |
| K16b | KI-Antwortvorschlag auf Nachrichten | neu: vier feste Antwort-Bausteine ohne KI (verfügbar, Preis, Versand, Abholung), zum Kopieren, mit dem gewählten Preis, nie eine erfundene Zahl (`BuyerReplies.swift`, `Views/BuyerRepliesCard.swift`, eingebaut in `Views/StackView.swift:562`). Kein KI-Vorschlag auf eine echte Nachricht, weil die App keine Nachrichten sieht | anders (vorher fehlt) |
| K17 | Merkliste, Suchaufträge | nicht vorhanden; Käuferseite, nicht Ziel | absichtlich anders (gleich) |
| K18 | Einstellungen, KI abschaltbar | Kein Schalter „KI aus“, aber Zustimmung zurücknehmen im Profil, danach fragt die App vor jedem Foto neu (`Packages/PhotoCore/.../Profile/CoreSettingsView.swift:178`, `Shell/CoreServices.swift:67`; Beschreibung in `docs/ki-zustimmung.md`). Dazu im Profil Schalter für Preisorientierung und Ladenhüter-Erinnerung | anders (vorher unklar) |
| K19 | Bezahlvariante „Pur“ | Kern-Bezahlseite, 3 Teile gratis (`Recipe.swift:47`, `freeScans: 3`), faire Grenze (`FairCap.swift`) | absichtlich anders (gleich) |
| K20 | „Scanner“: Wert per Foto | nur grobe Orientierung plus Link zu verkauften Artikeln | absichtlich anders (gleich) |

## Teil 2: Zweitbild Vinted (9 Zeilen)

| Nr | Wiederwert heute | Einstufung (vorher) |
|---|---|---|
| V1 Fotos, Mängel sichtbar | drittes Foto „Mängel“ (`ResultForm.swift:71`) | ähnlich (gleich) |
| V2 Beschreibung nennt Mängel | Mängel stehen im Text (`Selling.swift:328`) und gehen auch bei eigenen Textänderungen nicht verloren (`Selling.swift:720`, `ensuringFlaws`, WW-0014) | ähnlich (vorher unklar) |
| V3 Kategorie | `PlatformCategory.swift`, Vinted unterstützt | ähnlich (vorher fehlt) |
| V4 Marke, „No brand“ | Zeile mit „ohne Marke“ (`FactPick.swift`) | ähnlich (gleich) |
| V5 Zustand als Liste | feste Stufenliste (`FactPick.swift`) | ähnlich (gleich) |
| V6 Preis „konkurrenzfähig“ | eigener Preis mit Preisart, kein Preishinweis dieser Art | anders (gleich) |
| V7 Paketgröße | `Views/ShippingSection.swift` | ähnlich (gleich) |
| V8 Prüfung nach dem Upload | liegt bei der Plattform | absichtlich anders (gleich) |
| V9 Verkauf und Versand danach | Fahrplan je Teil, „Als verkauft eintragen“, Versandschritt (`Views/SellPlanView.swift`) | anders (gleich) |

## Zählung

| Klasse | Kleinanzeigen (26) | Anteil | vorher |
|---|---|---|---|
| ähnlich | 9 | 34,6 % | 8 (30,8 %) |
| anders | 7 | 26,9 % | 5 (19,2 %) |
| fehlt | 1 | 3,8 % | 3 (11,5 %) |
| absichtlich anders | 9 | 34,6 % | 9 (34,6 %) |
| unklar | 0 | 0 % | 1 (3,8 %) |

Ohne die absichtlichen Unterschiede (17 Zeilen): 9 ähnlich (53 %), 7 anders (41 %), 1 fehlt (6 %). Vorher 47 / 29 / 18 / 6 %.
Vinted (9 Zeilen): ähnlich 6 (66,7 %), anders 2 (22,2 %), absichtlich anders 1 (11,1 %), fehlt 0, unklar 0. Vorher 4 / 2 / 1 / 1 / 1.
Beide zusammen (35 Zeilen): ähnlich 15 (42,9 %), anders 9 (25,7 %), fehlt 1 (2,9 %), absichtlich anders 10 (28,6 %).

## Die wichtigsten verbleibenden Lücken

| Nr | Lücke | Stand | Aufwand |
|---|---|---|---|
| 1 | Eintippen ohne Foto (K5c) | nur Konzept, braucht Textweg im Kern und Freigabe | L, Kern-Wunsch |
| 2 | Gerätetest der Übergabe und „direkt veröffentlichen“ (K13b) | Vorschau und Übergabe-Seite sind da, ein Test am echten iPhone ist nirgends belegt; eine Plattform-Schnittstelle gibt es nicht | Test 1 bis 2 Std. durch den Inhaber; Schnittstelle unklar |
| 3 | Mehr als 3 Fotos (K4) | Kern schneidet bei 4 ab, Konkurrent bis 20 | M bis L, Kern-Wunsch |
| 4 | Diktat sichtbar machen (K5b) | nur Platzhaltertext | S bis M, Feld liegt im Kern |
| 5 | Kategorie bei eBay (K6) | Zeile nur für Kleinanzeigen und Vinted | M |

Kleiner: Gebührenhinweis als eigener Schritt vor dem Teilen (K12a, S); Antwort-Bausteine reagieren nicht auf eine eingefügte Käufer-Nachricht (K16b, M); „Verlängern“ in der Liste (K15, S, bei Kleinanzeigen ohnehin Sache der Plattform).

## Worauf der Vergleich fußt

- Leitbild-Inventar wie im ersten Abgleich: nur Text (Pressemitteilung 11/2025, Ratgeber, Menünamen, Vinted-Hilfe), keine echten Bildschirme; nur 7 von 20 Kleinanzeigen-Bildschirmen sind klar belegt. Farben, Abstände und Größen wurden nicht verglichen (Wiederwert nimmt bewusst Violett, `Design/SurfaceStyle.swift`).
- Wiederwert-Seite: Code und Texte gelesen, nichts ausgeführt, nichts kompiliert. Neue Zeilen (K6, K16b, V3) gelten nur mit eingeschalteter neuer Oberfläche (`NewSurface.swift`; ab Werk an in TestFlight, aus im App Store).
- Zeilen, die schon im ersten Abgleich „gleich“ waren, wurden anhand der Dateien erneut gefunden und auf Veränderung geprüft, nicht jede Funktion neu durchgespielt.
