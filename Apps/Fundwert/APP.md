# Estimaro (Projektname und Ordner: Fundwert)

**Zweck:** Altes Stück fotografieren und erfahren, was es ist, aus welcher Zeit es stammt, welche Merkmale man prüfen sollte und
was es grob wert ist. Danach die Stücke eines Nachlasses gerecht unter mehreren Menschen aufteilen.

**Bauvorgabe und Bewertung:** `SOLL.md` (übernommen aus `docs/soll/Fundwert.md`).

**Zielgruppe:** Erben, die einen Haushalt auflösen; Flohmarkt- und Trödel-Gänger; kleine Sammler in Deutschland,
Österreich und der Schweiz.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.fundwert` |
| Proxy-ID | `antique` (`proxy/src/recipes/antique.ts`) |
| Abos | `fundwert.premium.yearly` (34,99 €, 7 Tage gratis), `fundwert.premium.monthly` (7,99 €), entschieden am 4.12.2026 (umkehrbar, Einspruch im Durchlauf). Bewusst **kein Wochenabo**: in dieser Nische der häufigste Grund für Ärger (`docs/branche/05-besitz-zuhause.md`). Faire Grenze mit Abo: 10 Auswertungen am Tag, 100 im Monat, nur auf dem iPhone gezählt (`Sources/FairUse.swift`, entschieden am 4.12.2026, umkehrbar) |
| Gratis | 3 Einschätzungen (unbrauchbare Fotos zählen nicht) |
| Aufbau (25.12.2026) | eigene Leiste mit vier Reitern ohne Kamera in der Mitte, Kamera als Knopf auf jeder Seite, Einstieg mit einer Seite und einer Frage, eigene Bezahlseite (`FundPaywall`), eigenes Profil (`ProfileView`), weißer Grund, Pillen-Knöpfe, SF Pro |
| Farben | Porzellanblau `#1466B8` (dunkel `#5AA2EC`), Schrift `#14181F`, Nebentext `#5B6673`, Karten `#F5F7FA`, Statuspunkt für sichtbaren Schaden und Zweifel an der Echtheit `#E0A100`, für Ungeklärtes `#7A8594` |
| Markenzeichen | Das Preisbrett (`Views/Brett.swift`, 26.12.2026): Das weiße Brett ist das Regal und die Skala ab 0: Der blaue Teil (Oberseite und Vorderkante) ist die geschätzte Preisspanne, kleinster und größter Preis stehen an seinen Enden, 0 und das Ende der Skala immer dabei, jeder Betrag mit Währungszeichen, bei wenig Platz in einer zweiten Zeile. Das Stück steht auf dem Blau und ist schmaler als es (`StueckAufBrett.faktor`, nie unter halber Größe). Blau steht nie als Schmuck. Start und Sammlung haben dieselbe Skala über alle eigenen Stücke, der Flohmarkt eine für seine Funde. Blass mit Umriss = Wert unklar, schwarzer Teil = eigener Betrag, ganz weiß = noch kein Wert (Kamera, leere Seiten, Bezahlseite) |
| Symbol | Amphore mit Lupe |

## Eigener Nutzen (Pflicht laut Welle 2)
- **Ergebnis wie ein Auktionskatalog:** Objekt, Hersteller/Stil/Herkunft, Datierung mit Zeitleiste 1600 bis heute,
  Wertspanne (bewusst Spanne statt Einzelpreis), erkannte Marken und Signaturen, „Original oder Nachbildung?“,
  Zustand, bester Verkaufsweg, Pflegetipps, Link zu verkauften Vergleichsstücken.
- **Merkmal-Checkliste mit Zusatzfotos:** Die KI nennt 3 bis 6 Punkte (Marke, Signatur, Punze, Etikett, Bauweise,
  Material, Abnutzung, Schäden) mit genauer Stelle am Stück und warum es wichtig ist. Beim Foto gibt es drei
  geführte Zusatzaufnahmen (Marke/Signatur, Unterseite/Rückseite, Schaden/Reparatur). In der Sammlung hakt man jeden Punkt ab und hängt ein
  Belegfoto an.
- **Wertspanne + Hinweis auf Gutachter:** Ab 500 € oberer Schätzung, bei bedeutendem Hersteller oder hohem
  Nachbildungs-Risiko erscheint „Ein Gutachter lohnt sich“ mit dem passenden Ansprechpartner. Fahrplan je Stück:
  eingeschätzt → Merkmale prüfen → Belegfotos → Fachmann fragen (Ergebnis eintragen) → behalten/versichern/verkaufen.
  „Mappe für den Gutachter“ als Text zum Teilen.
- **Sammlung mit Gesamtwert:** Bretter mit Gesamtspanne, auf Wunsch nach Jahrhunderten oder nach Art gruppiert.
  Eingetragene Gutachten ersetzen die Schätzung, verkaufte Stücke zählen nicht mit.
- **Sicherheit in Worten, getrennt für Bestimmung und Wert:** „sicher / wahrscheinlich / unklar“, dazu „Erkannt an: …“
  und die Grundlage der Spanne. Die große Zahl ist klar als „KI-Schätzung aus Fotos, keine echten Verkaufsdaten“ markiert.
- **Zwei Preise:** eigene Verkaufsspanne und daneben „Händler verlangen etwa …“ mit Hinweis, warum Ladenpreise höher sind.
- **Eigenes Wissen eintragen:** Marke, Material, Maße, Herkunft eingeben und mit den gespeicherten Fotos neu einschätzen
  (kein neues Foto nötig; abgehakte Merkmale und Belegfotos bleiben).
- **Bestandsliste teilen, immer frei:** ganze Sammlung als Text mit geschätzten und begutachteten Werten getrennt.
- **Flohmarkt-Modus:** Preis am Stand eingeben, ein schnelles Foto, sofort Urteil (Schnäppchen, fair, eher teuer,
  zu teuer) mit Vorschlag für das eigene Angebot. Gekauft kommt in die Sammlung, sonst nur in den Flohmarkt-Verlauf.
  Statistik „Wertvorsprung“.

- **Nachlass aufteilen (24.12.2026, `Sources/Teilung.swift`, `Views/TeilungView.swift`):** Personen mit Anteilen anlegen, Wünsche je Stück
  eintragen, Vorschlag übernehmen (Wünsche zuerst, dann nach Wert), ablesen, wer wem etwas ausgleicht, und die Liste mit allen Beteiligten
  teilen. Gilt für Stücke und Möbel, rechnet mit der Mitte der Schätzung oder dem eigenen Wert (Gutachten). Unklare Werte und andere Währungen
  zählen nicht mit. Ganz auf dem iPhone, ohne KI, ohne Abo. Hinweis auf der Seite und in der Liste: keine Rechts- oder Steuerberatung.

## Abgrenzung (Apple-Regel 4.3)

Die Frage von Estimaro: **Was ist dieses alte Stück, was spricht für Original oder Nachbau, und wer in der Familie bekommt es?**

| Schwester-App | Ihre Frage | Was Estimaro nicht macht | Was nur Estimaro kann |
| --- | --- | --- | --- |
| **Wiederwert** (gebrauchte Kleidung, Schuhe, Alltagsdinge) | Wie bringe ich das Teil schnell online? | kein Stapel, keine Übergabe an Vinted, kein Versand, keine Einnahmen und kein Sparziel | Datierung, Marken und Punzen, Merkmal-Checkliste mit Belegfotos, Urteil am Flohmarkt, Mappe für den Gutachter, Nachlass aufteilen |
| **Kartenwert** (Sammelkarten) | Welche Karte und Ausgabe ist das, was zahlt der Markt, lohnt eine Bewertung? | keine Karten, keine Marktpreise je Ausgabe, kein Grading | Stücke ohne Katalognummer nach Bauweise, Material und Marke bestimmen; Wert bewusst als Spanne |
| **Habgut** (ganzer Hausrat, Raum für Raum) | Was kostet es, das neu zu kaufen, und kann ich es dem Versicherer belegen? | kein Neuwert, keine Versicherungssumme, kein Schadensfall | einzelnes altes Stück bestimmen, heutiger Wert auf dem Markt, Aufteilen unter Erben |
| **Verkaufsklar** | Wie sieht mein Inserat für diese Plattform aus? | keine Inserat-Fabrik; der Anzeigentext für Möbel ist nur der letzte Schritt nach „behalten, herrichten oder verkaufen“ | Prüfen, ob Herrichten sich lohnt, und Sperre bei erhaltenswerter Oberfläche |
| **Möbelwert** | geht in Estimaro auf und wird nicht eigens eingereicht | | |

Berührung bleibt nur beim Satz „grobe Spanne aus einem Foto“. Der Weg danach ist in jeder App ein anderer. Im Store zeigen die Bilder
deshalb Bestimmen, Flohmarkt-Urteil, Checkliste und Aufteilen, nicht allein eine Preiszahl.

## Besonderheiten
- Wert nur als Spanne, keine Echtheitsgarantie, kein Gutachten (Hinweis bei jedem Ergebnis, in der Mappe und im Profil).
- Die KI darf keine Marken erfinden und keinen berühmten Hersteller nur aus dem Stil raten (steht im Rezept).
- Belegfotos kommen aus der Fotomediathek (Systemauswahl, keine zusätzliche Berechtigung nötig) und bleiben auf dem Gerät.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Umbau „Preisbrett“ (25.12.2026): bewusste Abweichungen vom Entwurf
- Vergleich der Zustände (26.12.2026): ein Brett statt drei. Der blaue Teil wandert und das Stück mit ihm, auf schmaler Spanne kleiner; darunter die Wahl von schlecht
  nach gut. Was auf dem Foto beschädigt ist, steht immer als Satz darunter. Möbel beginnen mit „So wie es ist“, weil das Foto genau das zeigt.
- Neue Gestaltung zum Testen (`LookVariant.bold`, nur Debug/TestFlight, im Profil unten umschaltbar): Ergebnis „Das Brett ist der Preis“ (`Brettseite.swift`, 31.12.2026): Spanne, das Stück so groß wie der Platz erlaubt, ein Schalter für den Zustand (bewegt Zahl, Stück und Blau; fehlt ohne Spannen je Zustand), „Nachbau“ zum Aufklappen, KI-Hinweis fest über dem Knopf. Der Schalter trägt die Überschrift „Zustand“ und, solange er zum Foto passt, „wie auf dem Foto“. Jedes Feld nennt darunter seine Spanne. Unter der Skala erklärt eine Zeile das Blau (`Blaulegende`: für Privatverkauf geschätzt, wie sicher, aus `value_confidence`); die Grundlage im Wortlaut (`value_basis`) steht unter „Woran erkannt“. Ist vor dem Verkauf eine Behörde zu fragen, gibt es bis zur Antwort keinen Preis, keine Skala und keinen Schalter: An der Stelle der Zahl steht „Preis offen“, Name und Zeit bleiben an ihrem Platz, darunter der Hinweis auf gelber Fläche mit den beiden Antworten und das Stück; „In die Sammlung“ ist dann ein leiser Knopf. In größter Schrift gilt dieselbe Reihenfolge mit kleinerem Stück, Knopf und KI-Hinweis bleiben unten fest. Fehlendes Foto, „So verkaufen“ und „Woran erkannt“ stehen darunter, beim Rollen. Ohne Freistellung steht das ganze Foto auf dem Brett. Am Stand und ohne Bestimmung gelten eigene Seiten. Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.
- Neue Gestaltung, zwei Seiten, auf denen etwas fehlt (`NeueZustaende.swift`): „Noch nicht bestimmt“ nennt das fehlende Foto in der Überschrift und verlangt beide Fotos, weil „Neues Foto“ ohne das alte Bild beginnt; „Nachlass aufteilen“ ohne Personen zeigt die eigenen Stücke, zwei freie Plätze und die drei Schritte.
- Kein erzeugtes „Nachher“-Bild bei „Aufgefrischt“: Für eigene Fotos kann die App keins zeigen, im Beispiel wäre es ein falsches Versprechen.
- Fragen: schwarze Ziffern am Stück und an der Frage gehören zusammen (Ort aus `damage_spots`); gestrichelter Kreis = Stelle, die das Foto nicht zeigt.
- Am Stand: Das Schild steht am verlangten Preis; stünde es vor dem Stück, rückt das Stück auf die freiere Seite des Bretts.
- Größen: In Start, Sammlung und Bezahlseite stehen Uhren, Schmuck und Spielzeug kleiner da (`Schaustueck.mass`, nach Art).
- Kamera: Der Satz zum Datenschutz bleibt sichtbar; die Frontkamera entfällt auf dieser Seite.
- Beispiele sind überall mit „Beispiel“ beschriftet. „Drei Funde geschätzt“ steht auf der Bezahlseite nur, wenn es stimmt.
- Profil: unter den Zeilen des Entwurfs stehen Kündigen, Wiederherstellen und Fassung offen da.
- Kern: `CaptureFace` (Kamera mit eigenem Aufbau) und `paywallPage` (eigene Bezahlseite im Foto-Ablauf) sind neu und ohne Angabe wirkungslos.

## Fotos vor dem Store
Alle Beispielbilder sind mit KI erzeugt (`BILDNACHWEISE.md`) und als Beispiel beschriftet. Es fehlt noch ein Porzellanboden mit Marke (für „Marke“ in der Kamera).

## Offene Punkte (Niels)
- Name „Estimaro“ auf Marken und Verfügbarkeit im App Store prüfen.
- Name und Anschrift in `docs/fundwert/privacy.html` und Support-Mail in `docs/fundwert/support.html`.
- App-ID, App in App Store Connect und zwei Abos (Jahr, Monat) wie in `docs/EINRICHTUNG.md`.

## Wünsche an den Kern
- Eigene Zustimmungs-Seite (`Views/ZustimmungView.swift`): ein Fund auf dem Brett, drei kurze Absätze, „Mehr dazu“ und beide Datenschutz-Links. Sie steht vor der Kamera; der Kern sieht danach eine erteilte Zustimmung.
- Hauptbereich mit eigenem Seitenwechsel statt `TabView` (dessen Systemleiste erschien ab iOS 26 als leere Kapsel).
- Kern-Texte öffentlich in einer gewünschten Sprache lesbar machen; Estimaro liest dafür die Textdatei des Kern-Pakets (`CoreTexts`).
- Kamera-Zusatzfoto direkt aus einer Checklisten-Zeile starten (heute über die Fotomediathek gelöst).
- Öffentliche Funktion, um eine Neu-Einschätzung als Scan zu zählen (heute zählt „Neu einschätzen“ nicht, ist aber nur
  möglich, solange noch Gratis-Einschätzungen übrig sind oder ein Abo besteht).
- Analyse darf beim kurzen Wechsel in eine andere App nicht verloren gehen (Bauvorgabe P7).

## Bereich Möbel (aus Möbelwert, Entscheidung des Inhabers vom 28.11.2026)

Möbelwert wird nicht eigenständig eingereicht (Apple 4.3). Estimaro enthält den Bereich „Möbel“: Wort „Möbel“ unter
der Kamera, Abschnitt „Möbel“ in der Sammlung, eigenes Proxy-Rezept `furniture` (`proxy/src/recipes/furniture.ts`),
eigene Fotos (Etikett/Unterseite, Verbindungen/Beschläge, Schäden), Ergebnis mit Einordnung (Etikett passt zum
Hersteller / Lizenz-Neuauflage / späterer Nachbau / im Stil von / nicht zu klären), Wert-Leiter (so wie es ist,
aufgefrischt, restauriert, Händlerpreis), Herrichten-Rechnung auf dem Gerät (selbst oder Werkstatt, Mindestgewinn),
Sperre bei erhaltenswerter Originaloberfläche, Maße, Transport, bearbeitbarer Anzeigentext, Merkmal-Fibel.
Quelle: `Apps/Moebelwert` auf Zweig `claude/project-thread-xg2ueg` (Commit b6825c7), Code in `Sources/Furniture/`,
Texte mit Präfix `mw.`, Tests in `Tests/FurnitureTests.swift`. Übergabe: `Apps/Moebelwert/UEBERGABE_FUNDWERT.md` dort.

Technik: Möbel laufen über dieselben Dienste wie alle Stücke und nennen dem Vermittler nur ihr eigenes Rezept
(`ScanFlowConfig.recipeID = "furniture"`). Abo, Gratis-Zähler und Zustimmung sind dieselben, „noch X gratis“ stimmt sofort.
Der eigene `FurnitureRecipe.makeCore()` bleibt nur für die Beispieldaten der Bildschirmfotos und Tests.

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die hier genannten Angaben übertragen, und zwar
erst nach der Zustimmung (Kern, `AIConsent`), verschlüsselt an unseren Vermittler (Cloudflare Worker) und von dort an
den KI-Dienst (derzeit OpenAI). Der Vermittler speichert nichts.

| Feld | Wann | Inhalt | Färbt es das Urteil? |
| --- | --- | --- | --- |
| Fotos (1 bis 4, JPEG, verkleinert, ohne Standort- und Kameradaten) | jede Einschätzung | Hauptfoto, optional Marke/Signatur, Unterseite, Schaden | nein, ist die Grundlage |
| `app`, `locale`, `region` | jede Einschätzung | „antique“, Sprache, Land (für Währung) | nein |
| Geräte-Kennung (`X-Device-Id`) | jede Einschätzung | zufällig erzeugt, nur zur Begrenzung der Anfragen | nein |
| `context.situation` | wenn im Fragebogen beantwortet | Erbe / Flohmarkt / Sammlung / Dachboden, als englischer Satz | Rezept verbietet Einfluss auf Bestimmung, Datierung und Wert; nur für den Rat |
| `context.description` | nur wenn eingetippt (normale Einschätzung) | freie Beschreibung des Besitzers | ja, gewollt (eigenes Wissen) |
| `context.flea_market` | nur im Flohmarkt-Modus | „yes“ | nein; der **Stand-Preis wird nicht gesendet**, das Urteil rechnet das Gerät |
| `context.mark_lookup` | nur beim kurzen Weg „Marke zeigen“ | „yes“ | nein; Rezept formuliert Zuschreibungen nur als „ähnelt“ |
| `context.owner_facts` | nur bei „Neu einschätzen“ und bei „Frage zum Stück“ (wenn vorher eingetragen) | Marke, Material, Maße, Herkunft wie eingetippt; dazu das gespeicherte Hauptfoto und bis zu 3 weitere gespeicherte Fotos dieses Stücks (zuerst Belegfotos, dann die weiteren Fotos der ersten Einschätzung), zusammen höchstens 4 | ja, gewollt (A11, P4) |
| `context.user_question` | nur bei „Frage zum Stück“ | die eingetippte Frage; dazu dieselben gespeicherten Fotos wie bei `context.owner_facts`, höchstens 4 | nein, beantwortet nur die Frage; die gespeicherte Einschätzung bleibt unverändert |
| Bereich Möbel: Fotos (1 bis 4) und `context.photos` | jede Möbel-Einschätzung | Reihenfolge der Fotos als fester englischer Satz | nein |
| Bereich Möbel: `context.skill` | jede Möbel-Einschätzung | Geschick (Standard „kann reinigen, ölen, leimen“) | nur für Arbeiten und Kosten, nicht für den Wert |
| Bereich Möbel: `context.goal` | wenn im Fragebogen ein Ziel gewählt ist (derzeit fragt Estimaro es nicht, also nie) | behalten / verkaufen / herrichten als englischer Satz | nur für Rat und Arbeiten, nicht für Bestimmung und Wert |
| Bereich Möbel: `context.preferred_channels` | wenn im Fragebogen Verkaufswege gewählt sind (derzeit nie) | z. B. „kleinanzeigen, ebay“ | nur für die Reihenfolge der Verkaufswege |
| Bereich Möbel: `context.description` | nur wenn eingetippt oder bei „Ich weiß mehr“ | eigene Angaben (Stempel, Hersteller) | ja, gewollt; Rezept wertet sie als Hinweis, nicht als Beleg |

Von der KI zurück (freiwillig): `rarity` (Seltenheit), `damage_spots` (Ort sichtbarer Schäden im ersten Foto) und seit 28.12.2026
`clarify_before_sale` (Hinweis auf geschützte Arten, Waffen oder verbotene Zeichen). Alles wird
nur gezeigt, wenn es geliefert wurde. Das Freistellen des Stücks macht das iPhone selbst, dafür wird nichts gesendet.

Nie gesendet: Namen, Anteile, Wünsche und Zuteilung beim Aufteilen eines Nachlasses, selbst nachgesehener Wert, Maße, Kaufpreis der Möbel, Notizen, gespeicherte Fragen und Antworten, Kaufpreis, Gutachten-Werte, Entscheidung, Sammlung, Belegfotos und weitere gespeicherte Fotos außer bei „Neu einschätzen“ und „Frage zum Stück“.
„Verkaufte Stücke ansehen“ öffnet eBay in der App (Safari-Ansicht) mit dem Suchbegriff der Einschätzung; eBay sieht
dabei nur diesen Suchbegriff wie bei jeder Suche im Browser, Estimaro schickt eBay nichts weiter. „Ähnliche Bilder suchen“
öffnet ebenso die Google-Bildersuche mit demselben Suchbegriff als Text; das Foto wird dabei nicht gesendet.
Aufteilung, Bericht (PDF), Tabelle (CSV), Regale und Suche entstehen nur auf dem iPhone; weitergegeben wird nur, was der Besitzer selbst teilt.
Offen (Kern/Test-Strang): Prüfung am gebauten Stand, dass vor der Zustimmung und nach Ablehnung kein Aufruf erfolgt.

## Bedarfsblatt (Messlatte 3.0)

| Frage | Antwort (Annahmen sind als solche markiert) |
| --- | --- |
| Wer zahlt? | Erben bei einer Haushaltsauflösung (einmaliger Anlass, viele Stücke in wenigen Wochen); Flohmarkt- und Trödel-Gänger (wiederkehrend, Saison Frühjahr bis Herbst); kleine Sammler (gelegentlich) |
| Wofür? | Schnell wissen, welche Stücke einen zweiten Blick oder einen Fachmann lohnen, und am Stand nicht zu viel zahlen |
| Wie oft? | Erben: 20 bis 200 Stücke in 1 bis 3 Monaten, danach selten (Annahme). Flohmarkt: 2 bis 6 Besuche im Monat in der Saison (Annahme) |
| Heutige Alternative und Kosten | Google Lens (gratis, nur Angebotspreise), ChatGPT mit Foto (gratis/20 $ im Monat, keine Sammlung, keine Kaufgrenze), eBay „verkaufte Artikel“ (gratis, mühsam), Auktionshaus-Schätztag (meist gratis, Termin nötig), Gutachter (ab etwa 50 bis 150 € je Stück, Annahme) |
| Abo oder Einmalkauf? | Heute Monat (7,99 €) und Jahr (34,99 €), kein Wochenabo. Für Erben passt ein **kurzer Zeitraum** besser als ein Jahresabo; Vorschlag an den Inhaber: Monatsabo als Hauptangebot für Erben prüfen oder ein Paket „Haushaltsauflösung“ (Einmalkauf, z. B. 100 Einschätzungen). Entscheidung trifft der Inhaber |
| Wann zurückstellen? | Wenn der Freigabetest den Zielwert nicht erreicht oder ein Sperrfehler auftritt (siehe `SOLL.md`), oder wenn Möbelwert dieselbe Zielgruppe mit demselben Ergebnis bedient: dann Zusammenlegen prüfen |
