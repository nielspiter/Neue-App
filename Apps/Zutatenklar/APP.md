# Zutatenklar

**Zweck:** Zutatenliste einer Packung fotografieren und für jede Zutat sehen, ob sie zur eigenen Ernährung
(halal, koscher, vegetarisch, vegan) passt, fraglich ist oder nicht passt, mit Grund und einer fertigen Frage an den
Hersteller, wenn die Herkunft unklar ist.

**Zielgruppe:** Menschen, die halal, koscher, vegetarisch oder vegan einkaufen, auch auf Reisen und bei Importware
(kein Barcode nötig).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zutatenklar` / „Listinta“ |
| Bundle-ID | `com.nielspiter.zutatenklar` |
| Proxy-ID | `halal` (`proxy/src/recipes/halal.ts`) |
| Abos | `zutatenklar.premium.yearly` (Vorschlag 19,99 €, 7 Tage gratis), `zutatenklar.premium.monthly` (2,99 €). **Kein Wochenabo.** |
| Gratis | 10 Prüfungen; Lexikon, Hersteller-Fragen und Verlauf immer frei |
| Aufbau | Erste Seite `IntroView` mit dem Beispiel im Leuchtstift, dann zwei Fragen (`QuestionsView`, Zeilen mit angestrichener Beispielzutat) → Prüfprofil → App. Menüleiste nur mit den vier Bereichen, der Fotografieren-Knopf steht fest über der Leiste. Eigene Bezahlseite `ListintaPaywall` (Kern-Haken `paywallPage`). Weiße Seiten ohne Kartenstapel, Systemschrift |
| Farben | Schwarz auf Weiß wie die Zutatenliste, Hauptknöpfe schwarz. Leuchtstift: fraglich `#FFD05A`, passt nicht `#FFA89E` (dunkel `#F2B93B`, `#F28478`). Mandarine `#F2610D` nur zum Fotografieren. Grau nur als Feld für den Grund hinter einer Zutat. Grün (`#BDEBCB`, dunkel `#7FD69A`) nur hinter dem großen „Nichts Fragliches“ und seinem Haken, nie in der Zutatenliste; der Satz, dass das kein Siegel ersetzt, steht direkt darunter. Werte in `ZKStyle` |

## So funktioniert es
- Die KI **liest nur**: Text der Zutatenliste, jede Zutat einzeln, E-Nummer, Herkunft (wenn sie draufsteht), Alkohol,
  Siegel, „kann Spuren enthalten“, Lesbarkeit.
- Das **Urteil rechnet die App selbst** auf dem iPhone mit ihrer Zutaten-Tabelle (`Resources/Lexicon.json`, 221
  Einträge, erzeugt mit `python3 tools/make_lexicon.py Resources`; Zusatzstoffe der zweiten Runde in `tools/zusatzstoffe.py`) und dem Profil. Gleicher Text ergibt immer dasselbe Ergebnis.
- Das **Profil wird nie verschickt** (die Ernährungsweise verrät die Religion). Der Proxy bekommt nur das Foto, die
  Sprache und das Land.

## Eigener Nutzen
- Je Ernährungsweise eine Stufe: „Keine fragliche Zutat gefunden“ / „Fraglich“ / „Passt nicht“. Nie „ist halal“.
- Je auffälliger Zutat: Stufe je Profil, Grund („Weil …“), woher die Einstufung stammt (Tabelle, Packung, eigene
  Angabe, KI-Vermutung) und „wird unterschiedlich gesehen“ bei strittigen Zutaten.
- Strenge einstellbar (übliche Auslegung / streng), z. B. Alkohol als Trägerstoff im Aroma, Karmin, Schellack,
  Meeresfrüchte.
- Fertige Frage an den Hersteller (kopieren, teilen), Erinnerung nach einer Woche, Antwort eintragen („Ich weiß
  mehr“) und sofort neu abgleichen.
- Der Leuchtstift: die gelesene Zutatenliste als Fließtext, Auffälliges mit einem Strich je Zeile, überall gleich: Gelb = offen, Rot = passt nicht.
  Hinter dem Strich steht im immer gleichen grauen Feld, was offen ist: „woher?“ (Herkunft steht nirgends) oder „strittig“ (Auslegungen gehen auseinander). Bei „Salami
  (Schweinefleisch, Speck, Salz)“ bleibt das Salz frei. Tippen klappt den Grund unter der Zeile auf. Text, Name und Marke lassen sich berichtigen.
- Fehlt das Ende der Liste, wird nur der Rest fotografiert und angehängt (höchstens fünf Fotos je Packung ohne weitere
  Gratis-Prüfung, danach zählt jedes wie eine neue, mit Hinweis). Ob dann alles da ist, bestätigt der
  Nutzer nach dem Vergleich mit der Packung; bis dahin bleibt das Ergebnis offen. Ohne Bestätigung gilt eine Liste nur als vollständig, wenn
  die Auswertung Anfang und Ende gesehen hat, bei mehreren Fotos auch die Überlappung.
- Volltext und Aufzählung werden verglichen: Steht eine Zutat nur im Volltext, bleibt das Ergebnis offen; sie lässt sich mit einem Tipp übernehmen
  oder einzeln zurücknehmen („steht nicht als Zutat auf der Packung“). Zurückgenommenes steht am Ergebnis und in jedem geteilten Text und lässt sich
  umkehren. Der gelesene Volltext bleibt bei jeder Berichtigung erhalten.
- Alltägliche Zutaten in acht Sprachen stehen in `tools/alltag.py` (nur Namen, die für sich allein eindeutig sind). Was danach offen bleibt, nennt den Grund.
- Gleich geschriebene Wörter mit zwei Bedeutungen („peperoni“, „anís“) bleiben offen und fragen nach; Zusatz oder Sprache der Liste entscheiden (`Sources/Homonyms.swift`).
- Hinweise auf der Packung (Bio-Anbau, Fettdruck, Lagerung, Herkunft, Füllmenge) erkennt `Sources/LabelNotes.swift`. Ein unbekanntes Wort darin bleibt offen.
- Ohne eingerichtete Dienst-Adresse zeigt die App „Zurzeit nicht möglich“, bevor ein Foto entsteht. Das Beispiel gibt es nur für automatische Bildschirmfotos.
- Zutaten werden nach ganzen Wörtern und Zusammensetzungen gesucht, nicht nach Teilstücken („latte“ trifft „Blätterteig“ nicht). Was der Name
  offen lässt („Käsearoma“, „Zwiebelschmalz“) oder die Tabelle nur halb kennt, bleibt offen.
- **Nicht für Allergien:** steht auf jedem Ergebnis und in jedem geteilten Text. „Kann Spuren enthalten“ steht überall beim Urteil.
- Antworten von Herstellern aus einer früheren Prüfung desselben Produkts werden zum Übernehmen angeboten, nie still übernommen.
- E-Nummern- und Zutaten-Lexikon ohne Netz und ohne Abo, mit Stand und Quelle.
- Verlauf: alle Prüfungen mit ihrer Liste, Auswahl Alle, Offen, Passt nicht, Gemerkt. Offene Herstellerfragen stehen groß auf „Start“.
- Koscher: erkennt nur unpassende Zutaten (und Fleisch mit Milch), sagt immer, dass nur ein Siegel koscher belegt.
- Siegel auf der Packung werden als „Siegel gesehen, nicht von uns geprüft“ genannt und ändern die Stufe nicht.
- Unvollständig lesbare Liste: Das Ergebnis bleibt offen.
- Kennt die Tabelle eine Zutat nicht, gilt die Einschätzung der KI höchstens als „fraglich“, nie als unbedenklich. Schlichte
  Lebensmittel (Zucker, Mehl, Salz …) stehen dafür in acht Sprachen in der Tabelle.
- Keine falsche Entwarnung: Vanilleextrakt und auf der Packung angegebener Alkohol sind bei halal „fraglich“, streng „passt
  nicht“, auch wenn „pflanzlich“ dabeisteht. Karmin ist bei vegan und vegetarisch immer „passt nicht“
  (`Tests/NoFalseClearanceTests.swift`).
- Bei Zutaten wie „Aroma“ ohne Angabe von Alkohol steht ein Hinweis, dass die Auslegungen auseinandergehen, auch wenn nichts angestrichen ist; in der Liste steht „strittig“ dabei und die Überschrift bleibt „Nichts Fragliches“. Der Satz dazu sagt, ob das Strittige bei der eigenen Auslegung das Urteil ändert (Karmin ja, Aroma nein); ändert es nichts, steht der Satz trotzdem oben bei den Gründen, und in der Liste ist das Wort gepunktet unterstrichen.
- **Neue Gestaltung zum Testen (`LookVariant.bold`):** nur in Testversionen unter „Profil“ ganz unten umschaltbar (`-lookVariant bold`). Das eigene Foto steht
  groß und randlos oben (`LabelHero`), jede auffällige Zutat darin angestrichen; darunter rollt die Karte mit Urteil, je Zutat Name und kurzem Grund,
  „Nicht für Allergien“ und Spuren. Tippen öffnet die Erklärung und holt die Stelle im Foto näher heran. Die Zutaten sucht Vision auf dem iPhone
  (`LabelPhoto.swift`, `LabelScene.swift`). Ist auch nur eine auffällige Zutat nicht sicher gefunden, das Urteil nicht fertig, nichts auffällig, die Schrift zu klein oder
  die größte Schrift an, gibt es kein großes Foto (unmarkiert sähe sonst wie unbedenklich aus), sondern je Zutat einen Ausschnitt oder ihre Zeile als Text auf derselben
  Karte. Das Foto wird niedriger, bis alles Nötige im ersten Bild steht (`PhotoRoom`, `PhotoCardLayout`), und ändert seine Höhe beim Öffnen nicht.
  Teilen, Merken und nächstes Foto stehen im Menü „…“. Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.
- Rangordnung bei `bold`: Befund mit Grund führt (ein einzelner Fund größer und mit Rat), darunter EIN Hinweis: „Nicht für Allergien“, Spuren und „kein religiöses Urteil“ (gekürzt, `bold.noverdict`),
  immer sichtbar. Mit Foto steht der zweite Satz bei wenigen Zutaten im ersten Bild, sonst darunter (`PhotoRoom.showsNoteFirst`); bei größter Schrift steht er weiter unten.
  Art, Text berichtigen, ganzer Text, Fehler melden und Tabellenstand liegen in der Zeile „Details“, nie ein Schutzhinweis. Bei „passt nicht“ bleibt die Art offen, weil sie Ersatz sucht.
  Der Produktname über der Liste liegt im Foto unter den runden Knöpfen (`LabelScene.title`). Schon gefragt: Hauptknopf „Antwort des Herstellers eintragen“. Die Art ist eine Zeile mit Zweck und Menü (`KindMenuRow`); keine Zeile steht halb über den Knöpfen (`ResultStack`).
- Ebenso neu bei `bold` (`Sources/Views/BoldMisses.swift`): „Keine Zutatenliste erkannt“ mit eigenem Foto und Beispielliste, und „nicht im Lexikon“ mit dem Wort im gelben Strich und dem Weg zum Foto.
- Lexikon-Suche ohne Treffer (`LexiconLookup`, beide Gestaltungen): sagt, wenn es unter „Alle“ Treffer gibt, findet längere Bezeichnungen wie die Prüfung und nennt schlichte Lebensmittel (Mehl, Salz) nie fraglich.

## Besonderheiten
- Kein Mindestalter, keine Gesundheits-Hinweise nötig. Kein religiöses Urteil (Text auf jedem Ergebnis).
- Neutrale Gestaltung für alle vier Profile (keine religiösen Symbole, keine Klischee-Farben).
- Quelle der Tabelle: Namen und Nummern nach EU-Zusatzstoffliste (VO (EG) 1333/2008); Herkunft und Einstufung von
  Zutatenklar nach allgemeinem Fachwissen zusammengestellt, ohne Gewähr. Vor dem Einreichen von einer fachkundigen
  Person gegenlesen lassen (siehe SOLL.md).

## Datenblatt (was das Gerät verlässt)
Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die hier genannten Angaben übertragen.

| Feld | Wann | An wen | Zweck |
|---|---|---|---|
| Foto der Zutatenliste (bis 3 Fotos: Liste, Rest der Liste, Siegel), neu berechnet als JPEG max. 2048 px, ohne Ortsangaben aus der Kamera | nach Tippen auf „Prüfen“, nur nach Zustimmung | eigener Vermittler (Cloudflare Worker), von dort an den KI-Dienst (OpenAI) | Text lesen, Zutaten einordnen |
| App-Sprache (z. B. `de`) | mit dem Foto | wie oben | Antwort in der richtigen Sprache |
| Region (z. B. `DE`) | mit dem Foto | wie oben | übliche Bezeichnungen auf Etiketten |
| Geräte-Kennung (zufällig, nur für diese App) | mit dem Foto | nur der Vermittler | Missbrauchsschutz (Anfragen je Gerät begrenzen), wird nicht gespeichert |
| Rückfrage zu einer Zutat: deine Frage und eine Zusammenfassung der Zutat (gedruckter Text, Name, E-Nummer, ob die Herkunft angegeben ist, Produktname, Ausschnitt der gelesenen Liste; zusammen höchstens 2.000 Zeichen), **kein Foto** | nur wenn du bei einer Zutat auf „Nachfragen“ tippst und fragst | eigener Vermittler, Rezept `halal-frage`, dann der KI-Dienst | Antwort zur Zutat; ändert die Einstufung nicht |
| App-Sprache, Region, Geräte-Kennung | mit jeder Rückfrage | wie oben | wie oben |

**Nie übertragen:** das Prüfprofil (Religion bzw. Ernährungsweise, Strenge, eigene Wahl bei strittigen Punkten), die Einstufung (sie verriete das Profil), Verlauf, Herstellerfragen, eigene
Korrekturen. Das Urteil entsteht auf dem Gerät aus Tabelle und Profil. Der Vermittler speichert nichts und schreibt
keine Fotos in Fehlerprotokolle; der KI-Dienst nutzt die Daten nicht zum Training und kann Anfragen kurz vorhalten.

**Beleg (A17):** `Tests/DataSheetTests.swift` fängt jede Anfrage im Test ab und vergleicht sie Feld für Feld mit dieser Tabelle (Foto-Prüfung ohne Zusammenhang; Nachfragen ohne Foto, ohne Profil, ohne Einstufung).
Am gebauten Stand noch zu prüfen (Messlatte 3.0 Punkt 4): kein Aufruf vor der Zustimmung, keiner nach Ablehnung,
keine Ortsangaben im übertragenen Foto. Bis dahin gilt A17 als „teilweise“.

## Bedarfsblatt
- **Wer zahlt wofür:** Menschen, die aus Glaubens- oder Überzeugungsgründen regelmäßig Etiketten prüfen (muslimische
  und jüdische Familien, Vegetarier und Veganer), vor allem bei neuen Produkten, Importware und Süßwaren für Kinder.
  Sie zahlen für Zeitersparnis, „fraglich“ statt Raten und die fertige Herstellerfrage.
- **Wie oft:** bei jedem neuen Produkt, geschätzt 2 bis 10 Prüfungen pro Woche im Einkauf, danach liegt das Produkt
  im Regal und muss nicht neu geprüft werden (Annahme, nicht gemessen).
- **Heutige Alternative und Kosten:** selbst lesen plus kostenlose E-Nummern-Liste (0 €, aber langsam und ohne
  Herkunftsfrage), ChatGPT mit Foto (0 bis 23 €/Monat, ohne festen Maßstab), Strichcode-Apps wie Scan Halal (kostenlos
  mit Werbung oder Abo, nur mit Datenbank-Treffer).
- **Form:** Abo (Jahr 19,99 € mit 7 Tagen gratis, Monat 2,99 €), weil der Anlass dauerhaft wiederkehrt. 10 Prüfungen
  gratis vor jeder Bezahlseite. Kein Wochenabo.
- **Zurückstellen, wenn:** der Freigabetest einen Sperrfehler zeigt, der sich nicht durch „fraglich“ beheben lässt;
  oder Testnutzer die App nach dem ersten Ergebnis nicht wieder öffnen; oder eine fachkundige Prüfung der Tabelle
  grundlegende Fehler findet. Die Entscheidung trifft Niels. Fremde Kaufquoten sind nur Annahmen.

## Store-Text (Bausteine)
- „Kein Strichcode nötig: Zutatenklar liest die echte Zutatenliste auf der Packung, auch bei Importware und neuen
  Rezepturen, die in keiner Datenbank stehen.“
- „Kein religiöses Urteil: Du siehst je Zutat, was die Packung sagt, was offen ist und was du den Hersteller fragen kannst.“
- Familienfreigabe für das Abo einschalten (App Store Connect).

## Familien-Baustein (Champion der Familie mit Spurenfrei und Bauchgefühl)
Zutatenklar ist Champion dieser Familie. Was sich bewährt, soll als gemeinsamer Baustein herauslösbar sein, ohne
dass Spurenfrei oder Bauchgefühl Zutatenklar-Inhalte übernehmen:
- **Prüfprofil:** Auswahl „worauf achte ich“ (bei uns Ernährungsweisen, bei Spurenfrei Allergene, bei Bauchgefühl
  Schwangerschaft), allgemeine Strenge plus eigene Wahl bei strittigen Punkten, ein Speicher-Schlüssel, sofortiger
  Neuabgleich ohne neues Foto, Profil verlässt nie das Gerät. Heute: `DietProfile`, `Topic`, `TopicChoice` in
  `Sources/Models.swift`; dafür als Baustein ein allgemeiner Typ mit App-eigener Liste der Punkte.
- **Abgleich auf dem Gerät:** Tabelle mit Stand und Ablaufdatum, Regeln mit drei Stufen, „nicht ganz lesbar heißt
  höchstens fraglich“, abgelaufene Tabelle gibt keine Entwarnung. Heute: `Lexicon.swift`, `Rules.swift`.
- **Verlauf / Regal:** Liste aller Prüfungen nach Zustand (passt, fraglich, nicht vollständig gelesen, passt nicht;
  `CheckStatus` in `Rules.swift`), Packungsbild, Merken, Suche, Kennzahlen, Export als Text, einzelnes Ergebnis als
  Bildkarte oder Text teilen (`ShareCard`), Einkaufsliste aus gemerkten Produkten (`ShoppingListView`), schon
  geprüftes Produkt am Namen wiedererkennen (`ScanResultScreen.earlier`). Heute: `ShelfView.swift` mit `ShelfExport`.
- **Herstellerfrage:** fertige Frage aus den offenen Punkten, Erinnerung nach 7 Tagen, Antwort eintragen und neu
  abgleichen. Heute: `MakerQuestion` in `Rules.swift`, `AskMakerSheet`.
- **Nachfragen zum Ergebnis** (gebaut, Rezept `halal-frage`, echte Antworten noch ungetestet): Frage zu einer Zutat, nur Zutatentext und Frage werden gesendet,
  nie das Profil, ändert die Stufe nicht.
Vorgehen: Erst nach Wiederwert, Rotstift und GainPlate; dann die Teile ohne App-Texte und ohne App-Tabelle schneiden
und als Vorschlag an den Kern-Strang geben (Kern ändern nur dort).

## Fotos vor dem Store
- Echte Rückseite eines Fruchtgummi-Beutels ohne Marke, Tageslicht, leicht schräg, Liste mit dem Text aus `DemoLabel.json`,
  3000 px breit. Bis dahin zeigt die App nur Schrift und mit KI erzeugte Beispielfotos (`Resources/DemoPhotos`).

## Offene Punkte
- Die Herstellerfragen zu Rind, Geflügel und Fleisch nennen halal und koscher zusammen, auch wenn nur eines gewählt ist.
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/zutatenklar/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- **Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).** Bis dahin steht der ehrliche
  Datenschutz-Satz auf der Prüfprofil-Seite und als Tipp vor der Kamera.
- **Tägliche Gratis-Prüfungen** statt einer festen Zahl (Bauvorgabe V4). Bis dahin 10 Gratis-Prüfungen.
- Später weitere Sprachen (Türkisch, Arabisch, Indonesisch); Arabisch braucht Schreibrichtung von rechts nach links.
