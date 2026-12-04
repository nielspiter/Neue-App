# Zutatenklar

**Zweck:** Zutatenliste einer Packung fotografieren und für jede Zutat sehen, ob sie zur eigenen Ernährung
(halal, koscher, vegetarisch, vegan) passt, fraglich ist oder nicht passt, mit Grund und einer fertigen Frage an den
Hersteller, wenn die Herkunft unklar ist.

**Zielgruppe:** Menschen, die halal, koscher, vegetarisch oder vegan einkaufen, auch auf Reisen und bei Importware
(kein Barcode nötig).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zutatenklar` / „Zutatenklar“ |
| Bundle-ID | `com.nielspiter.zutatenklar` |
| Proxy-ID | `halal` (`proxy/src/recipes/halal.ts`) |
| Abos | `zutatenklar.premium.yearly` (Vorschlag 19,99 €, 7 Tage gratis), `zutatenklar.premium.monthly` (2,99 €). **Kein Wochenabo.** |
| Gratis | Foto-Prüfungen nur im 7-Tage-Test und mit Abo (bis 5 am Tag, Hinweis ab der 4.); Lexikon, Regal, Einkaufsliste, Hersteller-Fragen immer frei (Regel des Inhabers, `Sources/CheckGate.swift`) |
| Aufbau | Menü klassisch, Fragebogen mit Abschnitten, Kacheln, Titel links, Fragen → Prüfprofil → App, Bezahlseite „Zeitleiste“, Analyse als Liste zum Abhaken, kein Kamerarahmen, Fahrplan als Punkte-Leiste, strenge Gestaltung `system = .premium` (Leitfaden 2): gefüllte Karten ohne Schatten, Knöpfe einfarbig, Hintergrund gruppiert, SF-Systemschrift halbfett |
| Farben | Tintenblau `#243B5A` (dunkel `#7E9ECF` mit dunkler Schrift), Bernstein `#8F5D00` (dunkel `#E8A93A`), Stufenfarben je Ansicht mit mind. 4,5:1 |

## So funktioniert es
- Die KI **liest nur**: Text der Zutatenliste, jede Zutat einzeln, E-Nummer, Herkunft (wenn sie draufsteht), Alkohol,
  Siegel, „kann Spuren enthalten“, Lesbarkeit.
- Das **Urteil rechnet die App selbst** auf dem iPhone mit ihrer Zutaten-Tabelle (`Resources/Lexicon.json`, 96
  Einträge, erzeugt mit `tools/make_lexicon.py`) und dem Profil. Gleicher Text ergibt immer dasselbe Ergebnis.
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
- Gelesener Text mit farbig markierten Zutaten zum Vergleich mit der Packung; Text berichtigen und neu prüfen.
- E-Nummern- und Zutaten-Lexikon ohne Netz und ohne Abo, mit Stand und Quelle; Schnellsuche auf dem Start.
- Regal: Verlauf aller Prüfungen, gemerkte Produkte, „Warten auf Antwort“.
- Koscher: erkennt nur unpassende Zutaten (und Fleisch mit Milch), sagt immer, dass nur ein Siegel koscher belegt.
- Siegel auf der Packung werden als „Siegel gesehen, nicht von uns geprüft“ genannt und ändern die Stufe nicht.
- Unvollständig lesbare Liste: höchstens „fraglich“, mit Bitte um neues Foto.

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
| Foto der Zutatenliste (bis 3 Fotos: Liste, Rest der Liste, Siegel), neu berechnet als JPEG max. 1280 px, ohne Ortsangaben aus der Kamera | nach Tippen auf „Prüfen“, nur nach Zustimmung | eigener Vermittler (Cloudflare Worker), von dort an den KI-Dienst (OpenAI) | Text lesen, Zutaten einordnen |
| App-Sprache (z. B. `de`) | mit dem Foto | wie oben | Antwort in der richtigen Sprache |
| Region (z. B. `DE`) | mit dem Foto | wie oben | übliche Bezeichnungen auf Etiketten |
| Geräte-Kennung (zufällig, nur für diese App) | mit dem Foto | nur der Vermittler | Missbrauchsschutz (Anfragen je Gerät begrenzen), wird nicht gespeichert |
| Rückfrage zu einer Zutat: deine Frage und eine Zusammenfassung der Zutat (gedruckter Text, Name, E-Nummer, ob die Herkunft angegeben ist, Produktname, Ausschnitt der gelesenen Liste; zusammen höchstens 2.000 Zeichen), **kein Foto** | nur wenn du bei einer Zutat auf „Nachfragen“ tippst und fragst | eigener Vermittler, Rezept `halal-frage`, dann der KI-Dienst | Antwort zur Zutat; ändert die Einstufung nicht |
| App-Sprache, Region, Geräte-Kennung | mit jeder Rückfrage | wie oben | wie oben |

**Nie übertragen:** das Prüfprofil (Religion bzw. Ernährungsweise, Strenge, eigene Wahl bei strittigen Punkten), die Einstufung (sie verriete das Profil), Regal, Herstellerfragen, eigene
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
- **Form:** Abo (Jahr 19,99 € mit 7 Tagen gratis, Monat 2,99 €), weil der Anlass dauerhaft wiederkehrt. 7 Tage gratis testen,
  danach bis 5 Foto-Prüfungen am Tag; Lexikon und Regal ohne Abo. Kein Wochenabo.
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

## Restrisiko (Regel des Inhabers 4.12.)
- Die App sagt nie „halal“, „koscher“, „zertifiziert“ oder „garantiert“. Ihre Stufen sind „nichts Fragliches gefunden“,
  „fraglich“, „passt nicht“; ist die Herkunft einer Zutat nicht erkennbar, bleibt sie „fraglich“.
- Restrisiko: Die KI oder das iPhone kann sich verlesen, die Tabelle kann eine Zutat falsch einordnen, und Hersteller
  ändern Rezepturen. Darum zeigt jedes Ergebnis den gelesenen Text zum Vergleich, den Satz „kein religiöses Urteil“ und
  den Weg zur Herstellerfrage. Rechtstexte sind Standardtexte; kein Anwalt als Standard.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/zutatenklar/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- **Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).** Bis dahin steht der ehrliche
  Datenschutz-Satz auf der Prüfprofil-Seite und als Tipp vor der Kamera.
- **Tägliche Gratis-Prüfungen** statt einer festen Zahl (Bauvorgabe V4). Bis dahin 10 Gratis-Prüfungen.
- Später weitere Sprachen (Türkisch, Arabisch, Indonesisch); Arabisch braucht Schreibrichtung von rechts nach links.
