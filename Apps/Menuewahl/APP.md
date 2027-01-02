# Menüwahl

**Zweck:** Speisekarte im Restaurant fotografieren und sofort die drei Gerichte sehen, die am besten zum eigenen
Ziel passen, mit Bestell-Tipps und einem fertigen Satz für das Personal.

**Zielgruppe:** Menschen, die oft essen gehen und dabei auf ihr Ziel achten (leichter essen, mehr Eiweiß,
ausgewogen) oder etwas meiden müssen (vegetarisch, vegan, Allergien), auch im Urlaub mit fremdsprachiger Karte.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Menuewahl` / „Menüwahl“ |
| Bundle-ID | `com.nielspiter.menuewahl` |
| Proxy-ID | `menu` (`proxy/src/recipes/menu.ts`) |
| Abos | `menuewahl.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `menuewahl.premium.monthly` (5,99 €) (Wochenabo seit Runde 1 entfernt: Menüwahl braucht man selten, ein günstiges Jahr passt besser) |
| Gratis | 3 Speisekarten |
| Aufbau | „Der gedeckte Tisch“ (`LEITBILD.md`): Menüleiste klassisch, eigene Begrüßung, Ziel als Teller auf dem Tisch, eine Frage als Zeilen, direkt zur Kamera, eigene Bezahlseite (`MenuPaywall`), eigene Hauptseite, Ergebnis, Bestellkarte, Restaurants, Bilanz, Ich |
| Farben | Schwarz `#14151A` für Schrift und Knöpfe (dunkel Weiß), Zitronengelb nur als feine Linien im hellen Tischtuch, dunkel auf Anthrazit (Einstieg, Bezahlseite, Am Tisch, Zielfrage, Ergebnis, Bestellen, Bilanz, Ich, leere Seiten) |

## Eigener Nutzen
- Hauptseite: oben die eigenen Vorgaben („Ohne Nüsse, lieber ohne Pilze“) und „Bei Allergien immer das Personal fragen“, dann Teller nach Hunger wählen (wenig, normal, großer Hunger, der Größe nach geordnet, `Tellerplatz`), dann ein Knopf zur Kamera. Eine Seite wird nach dem Auslösen sofort ausgewertet; für bis zu drei Seiten schaltet man in der Kamera „Mehrere Seiten“ ein.
- Karte als PDF (`KartePDF`): „Karte als PDF öffnen“ auf der Hauptseite, bis zu drei Seiten werden auf dem iPhone zu Bildern und gehen denselben Weg wie Fotos. Kennwort, leere Datei und mehr als drei Seiten sagt die App vorher. Eine Notiz ist auf diesem Weg nicht möglich; das Profil gilt.
- Ergebnis: das beste Gericht auf einem großen Teller (Beispielbild oder Zutaten aus dem Namen), darüber Name wie gedruckt, Preis, Lob und Eigenschaften, darunter die übrigen Vorschläge als kurze Zeilen, die man auf
  den Teller holt. Die Allergiewarnung steht im selben Satz wie das Lob und zusätzlich fest über dem Hauptknopf. Hauptknopf
  „Satz zum Bestellen zeigen“. Begründung, Bestell-Tipps und Kalorien als Spanne („Mehr dazu“), „Lieber nicht“ mit Grund, Foto und alle gelesenen Gerichte liegen unter „Alle Gerichte ansehen“.
- „Mag ich nicht“ und Allergien prüft das iPhone nach (`MenuAnalysis.respecting`): erkannte Bestandteile (`contains`), vom Dienst
  gemeldete Hauptzutaten (`main_dislikes`) und der Name des Gerichts.
- Eigene Allergieprüfung (`Allergenpruefung`, `Allergenwoerter`, seit 28.12.2026): Wortliste in acht Sprachen über Name, gedruckten Namen, Beschreibung und
  „oft drin“, dazu Kürzel, aber nur über die Legende auf dem Foto. Sie ergänzt den KI-Dienst und hebt seine Warnung nie auf. Treffer: raus aus den
  Vorschlägen, in „Alle Gerichte“ unter „Passt nicht zu deinen Angaben“. Kein Treffer heißt nie „ohne“; die Nachfrage beim Personal bleibt überall.
- Je Gericht unter „Alle Gerichte“ (`Allergiehinweis`, seit 30.12.2026): „Enthält“ (Wort oder erklärtes Kürzel der Karte), „Möglich“ (übliche Zutat, „oft drin“, Meldung des Dienstes, Spuren), immer mit dem Wort als Grund; sonst „Unklar: Personal fragen“. Nie „sicher“ oder „ohne“. Die Testlisten belegen nur die Wortliste, echte Karten sind noch nicht gemessen.
- Andere Allergie als freier Text (Kiwi, Mais, Knoblauch): steht immer auf der Bestellkarte. 25 häufige Zutaten (`Zutaten`) in der Sprache des Lokals und mit eigener Prüfung am Gerät, alles andere im Wortlaut; die App sagt dem Gast, was nicht übersetzt ist. Vegetarisch, vegan und kein Schwein: Hinweis und Nachfrage zu Brühe, Speck, Gelatine, Schmalz.
- Eine Regel für jede Einschränkung (`DinerProfile.mustAsk`, 28.12.2026): Allergie, Ernährung, kein Schwein, selbst Getipptes, Schwangerschaft. Findet die Prüfung etwas, fliegt das Gericht heraus; sonst heißt es „erst fragen“, „Passt“ steht nie allein. Ausnahme nur bei der Ernährung: Nennt die Karte das ganze Gericht vegan oder vegetarisch, steht „laut Karte vegan“; nicht bei einer Zutat („mit veganer Mayo“), nicht „auf Wunsch“ und nicht, wenn zugleich Fleisch, Fisch, Ei oder Milch genannt ist. Nie bei Allergien. Eine Warnung je Seite; nur Allergie, Schwangerschaft und Notiz stehen zusätzlich fest über dem Knopf.
- Karte bietet es nur an („V = vegan erhältlich“, „vegane Variante“, „auf Wunsch vegan“, 28.12.2026): Das ist nie „laut Karte vegan“. Das Gericht bleibt für Veganer in der Auswahl mit „laut Karte vegan möglich, bestell es so“, und die Bestellkarte bittet in der Sprache des Lokals um diese Fassung. Eine Legende zählt nur, wenn sie allein „vegan“ oder „vegetarisch“ sagt. Für Allergien zählt so ein Angebot nie. „Für Veganer geeignet“ zählt, „veganisierbar“ und alles nicht vollständig Verstandene nicht. Mit einer Allergie nennt die Bestellkarte zuerst die vegane Fassung und fragt dann „Enthält diese Fassung …?“.
- Reiner Wunsch in der Notiz („Heute Lust auf Fisch“, `Wunschwoerter`): fragt nur dann nicht, wenn jedes Wort als ganzes Wort in der festen Liste einer Sprache steht. Wortteile („laktosearm“, „Milchersatz“), Bildzeichen, Ziffern und fremde Wörter führen immer zu „erst fragen“. „Kein Problem mit Milch“ sortiert nicht aus, fragt aber.
- Notiz an der Kamera (`Notiz`, 28.12.2026): Allergie, Unverträglichkeit, Ernährung oder Schwangerschaft darin zählt für diesen Besuch wie das Profil, auch für andere am Tisch. Das iPhone liest sie selbst und in voller Länge (`ScanResult.userDescription`), auch wenn der KI-Dienst nichts dazu meldet oder eine alte Fassung hat; seine Meldung (`note_check`) darf nur verschärfen, nie entwarnen. Was das iPhone nicht sicher als harmlos kennt, führt zu „erst fragen“. Er liest höchstens 300 Zeichen, bei längeren Notizen sagt die App das. Nicht sicher verstanden: vorsichtige Fassung, die Notiz steht als „Notiz des Gastes im Wortlaut“ auf der Bestellkarte, und der Gast liest, dass sie nicht übersetzt ist. Ins Profil kommt sie nur per Knopf.
- Sprache in der App wählbar (Ich → Sprache): wie das iPhone oder eine von acht.
- Bestellkarte zum Hinlegen: oben, zur Bedienung gedreht, der Satz in der Sprache der Karte mit der Allergie-Nachfrage, unten die
  Übersetzung. Vorlesen läuft auf dem iPhone. Ergebnis und Verlauf bauen sie auf demselben Weg (`OrderCard`); Allergien, die der
  gespeicherte Satz nicht nennt, stehen zusätzlich in der eigenen Sprache darauf.
- Restaurants: letzter Besuch als gedeckter Platz, übrige als Zeilen mit Teller; Name änderbar, nachträglich wählen, „Hat es geschmeckt?“.
- Bilanz: letzte fünf Gerichte als Teller (Tipp öffnet den Besuch), Haken ab Passung 70; „Dein Weg“ und Abzeichen auf Unterseiten.
- Ich: Ziel, Allergien und Ernährung, „Mag ich nicht“, Sprache; Premium, Datenschutz und Hilfe aus dem Kern.

## Neue Gestaltung zum Testen
„Am Tisch“ fragt dort „Was bestellst du heute?“ (`TableView`). Mit Besuchen (`besuchsseite`, `Sources/Besuchseintrag.swift`, `Sources/Views/LetzteBesuche.swift`): zuerst der Block „So möchtest du essen“, Allergien halbfett in der ersten Zeile, darunter Ernährung, „lieber ohne“, Ziel und Hunger als ruhige Textzeile mit „ · “, die nur zwischen den Angaben umbricht (Kästchen sahen antippbar aus), rechts „Ändern“ als Knopf (Tippen: Hunger wählen oder „Vorlieben und Allergien ändern“). Direkt darunter gehört dazu fest „Bei Allergien immer das Personal fragen.“, linksbündig und in normaler Stärke (ein Hinweis, kein Knopf). Dann die zwei Wege zur Karte: der große Kamera-Knopf und „Karte als PDF öffnen“ mit Pfeil.
Danach „Letzte Besuche“, rechts an der Überschrift einmal „Symbolbilder“: zwei Besuche, beide gleich gebaut (eine graue Fläche unter dem ersten sah wie ausgewählt aus): Teller, daneben Restaurant, Tag, Gericht und „Erst fragen: Nüsse“ oder das Urteil (ohne passendes Bild steht der Name auf dem Teller); Tippen öffnet den Besuch. Der Knopf steht bewusst über den Besuchen: Eine große Besuchskarte darüber hatte verloren. Ganz unten leise der Gratis-Stand, auf dem SE erst nach dem Rollen.
Ohne Besuch (`kartenseite`, `Sources/Kartenblatt.swift`, `Sources/Views/KartenblattView.swift`) steht dort „So sieht dein Ergebnis aus“ mit genau einem Schild „Beispiel“; das Gericht passt immer zu den eigenen Angaben (vegan: Kichererbsen). Darunter Allergiesatz, Kamera-Knopf, „Karte als PDF öffnen“, ein Feld „So möchtest du essen“ und der Gratis-Stand. Was bei größerer Schrift nicht passt, beginnt erst unter der Menüleiste. Größte Schrift: dieselbe Reihenfolge nur in Worten, der Kamera-Knopf steht fest unten.
Ist eine Karte höchstens sechs Stunden alt und noch kein Gericht gewählt, zeigt „Am Tisch“ in der neuen Gestaltung „Noch nichts gewählt“ (`Sources/Views/OffeneKarte.swift`): die drei passenden Gerichte
mit Preis und Passung („Passt super, erst fragen“), darüber die Nachfrage zur Allergie, darunter „Gericht auswählen“ und „Andere Speisekarte“. Antippen öffnet den Besuch mit diesem Gericht. Hunger und Angaben sind darunter änderbar.
In Bedienungshilfen-Schriftgrößen steht stattdessen die Zeile „Noch offen: …“ unter dem Allergiesatz. Umschalten: Ich, letzte Zeile, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`;
Bildschirmfoto `-shotOpen YES`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Besonderheiten
- Ziel „Leichter essen“: im Profil Hilfe-Adressen bei Essstörungen und Hinweis „keine Ernährungsberatung“.
- Allergien: nie „sicher“ versprochen, immer „beim Personal nachfragen“; mögliche Allergene je Gericht als Hinweis.
- Werte (Passung, Kalorien) als grobe Schätzung gekennzeichnet. Kein Mindestalter.
- Abgrenzung zu den anderen Essens-Apps: kein Mahlzeiten-Tagebuch, keine Tagesbilanz; es geht um die Entscheidung
  im Restaurant.

## Offene Punkte
- Rezept `menu` Fassung 2 (`proxy/src/recipes/menu.ts`) muss vor dem Hochladen der App auf den Sammelzweig und veröffentlicht sein; vorher kommen keine Legenden,
  Kürzel und geprüften Nachfragen, die Wortliste am Gerät arbeitet trotzdem.
- Texte in FR, ES, IT, PT, NL, PL und die Store-Texte (`STORE.md`) sind nicht von Muttersprachlern gegengelesen.
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/menuewahl/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Fotos vor dem Store
- Echtes, freigegebenes Foto einer gedruckten Speisekarte statt der gezeichneten Karte „Trattoria da Lucia“ (`Resources/Samples/menu-1.jpg`,
  im Einstieg und auf der Bezahlseite mit „Beispiel“ gekennzeichnet).

## Bilder von Speisen (Stand 26.12.2026)
Zehn Beispielbilder (`Resources/Samples/dish-*.jpg`, mit KI erzeugt, Nachweis in `LIZENZEN.md`), eine Serie auf demselben weißen Teller; leerer Teller und Besteck gehören dazu. Sie stehen für die Art des Gerichts, nie
für das Restaurant: überall als Beispielbild gekennzeichnet, der Hinweis steht neben dem Teller oder unten auf der Seite, nie auf dem Essen. `Sources/Beispielbild.swift` ordnet sie über Stichwörter im Namen zu (DE, EN, IT,
FR, ES), prüft die erkannten Bestandteile und zeigt nichts, was jemand meidet. Eine „Bowl“ bekommt kein Bild, weil alle Bilder flache Teller zeigen. Ohne passendes Bild bleibt der Teller mit den Zutaten aus dem Namen.
Es fehlen noch Bilder für häufige Gerichte: gegrillter Fisch, Gemüsesuppe, Pizza, Steak, Schnitzel, Risotto, Burger.

## Wünsche an den Kern
- Keine. Benutzt den Haken `paywallPage` (wie Autolupe) für die eigene Bezahlseite.

## Datenblatt (Stand 2026-12-28, Zweig claude/menuewahl-leitbild)

Gespeichert wird nur auf dem iPhone. Die Antworten des Dienstes (auch `note_check` und die Nachfrage zur Allergie) werden nicht aufgehoben, jede Auswertung fragt neu (`reusesAnswers` ist wegen des Gesundheits-Hinweises aus). Zur Auswertung werden Foto und diese Angaben übertragen:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Je Auswertung | 1 bis 3 Fotos der Speisekarte oder bis zu 3 Seiten eines selbst gewählten PDF als Bild (die Datei nicht), lange Seite höchstens 2048 Punkte (feine Schrift, Kürzel) | Proxy → KI-Dienst (OpenAI) | Gerichte, Kürzel und Legende lesen |
| Je Auswertung | Ziel (`goal`), Einschränkungen (`restrictions`), davon Allergien (`allergies`), auch selbst eingetippte | Proxy → KI-Dienst | Vorschläge sortieren, Allergie-Nachfrage formulieren |
| Je Auswertung, wenn eingetragen | „Mag ich nicht“ (`dislikes`, freier Text, höchstens 10 Einträge) | Proxy → KI-Dienst | Gerichte mit dieser Hauptzutat nicht vorschlagen |
| Je Auswertung, wenn nicht „normal“ | Hunger (`hunger`) | Proxy → KI-Dienst | Portionsgröße |
| Je Auswertung, wenn eingetragen | Notiz vor dem Foto (`description`) | Proxy → KI-Dienst | Wunsch, Allergie, Unverträglichkeit oder Schwangerschaft beachten; der Dienst liest die ersten 300 Zeichen und schickt den Wortlaut nicht zurück. Mit dem Besuch bleibt auf dem iPhone, was die Notiz ergeben hat, der Wortlaut nur, wenn er auf der Bestellkarte steht |
| Je Auswertung, wenn bewertet | Namen der zuletzt gewählten Gerichte, die geschmeckt oder nicht geschmeckt haben (`liked_before`, `not_liked_before`, je höchstens 6) | Proxy → KI-Dienst | Ähnliches vorschlagen oder meiden |
| Immer (Kern) | App-Kennung, Sprache der App, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Wann: nur nach der Zustimmung, je Auswertung einmal. Die Zustimmung nennt Ziel, Allergien, Ernährung, „Mag ich nicht“, Hunger, Notiz und bewertete Gerichte
ausdrücklich (`scan.consent.note`); wer vorher zugestimmt hatte, wird einmal neu gefragt (`Einwilligung`). Ohne Dienst-Adresse wird nichts verschickt und nichts gezählt. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern zeichnet das Bild vor dem Senden neu (`ImagePrep`); ob dabei alle
Metadaten wegfallen, prüft ein eigener Test am gebauten Stand (`DatenblattTests`).

Geprüft am 30.12.2026: Kern-Pakete 1 und 2, Preise und Kaufprüfung, GitHub-Lauf 52753889242 grün.
