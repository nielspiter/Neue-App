# Rasenrat

**Zweck:** Rasen oder Unkraut fotografieren und sofort sehen, wie es um Dichte, Farbe, Moos und Unkraut steht (je in
Stufen mit Grund, keine Gesamtnote), welche Ursachen in Frage kommen und wie man sie unterscheidet, und was jetzt der
eine wichtigste Schritt ist, mit Menge in Gramm für die eigene Fläche. Dazu ein Pflegekalender fürs ganze Jahr und ein
gratis Mengenrechner. Unkraut wird bestimmt und immer ohne Gift bekämpft.

**Zielgruppe:** Hausbesitzer und Gartenfreunde mit eigenem Rasen, die keine Fachleute sind und keinen Unkrautvernichter
benutzen wollen oder dürfen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Rasenrat` / „Rasenrat“ |
| Bundle-ID | `com.nielspiter.rasenrat` |
| Proxy-ID | `lawn` (`proxy/src/recipes/lawn.ts`) |
| Abos | `rasenrat.premium.yearly` (29,99 € laut Vorgabewert im Kern, 7 Tage gratis), `rasenrat.premium.monthly` (4,99 €). Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone) |
| Gratis | 3 Prüfungen (unbrauchbare Fotos zählen nicht) |
| Aufbau | Klassische Leiste mit vier Bereichen ohne Kamera-Knopf (jeder Bereich hat seinen eigenen Knopf), eigene Begrüßung mit dem Rasenjahr, Fragebogen in Zeilen, eigener Rasenplan, eigene Bezahlseite (`RasenPaywall`), ruhige Auswertung |
| Aussehen | `LEITBILD.md`: Weiß, Schwarz `#14171A`, Grün `#4F9120` nur für Gras und Haken; Bilder: `BILDNACHWEISE.md` |

## Eigener Nutzen
- **Befund in vier Merkmalen** (Dichte, Farbe, Moos, Unkraut) je „gut / mittel / schwach / nicht zu sehen“ mit Grund aus
  dem Foto, dazu grob der betroffene Anteil („etwa ein Viertel“). Bewusst keine Rasen-Note (Bauvorgabe, A7).
- **Ursachen mit Probe:** je Problem bis zu drei Ursachen (wahrscheinlich / möglich / eher nicht), jeweils „woran erkannt“
  und „so prüfst du es“ (z. B. Sode anheben, Spatenprobe, Bodentest). Dazu „Am Foto nicht zu klären“.
- **Fundstellen im Foto:** bis zu drei Schilder (z. B. „Schatten“, „Moos“, „Lückig“) genau dort, wo die KI es im ersten Foto sieht (`marks` im Rezept `lawn`; fehlt das Feld, fehlen nur die Schilder).
- **Hauptschritt:** Die Startseite nennt die Schritte des Befunds als zwei Zeilen zum Abhaken (leerer Kreis vor „Moos ausrechen“ und „Schattenrasen nachsäen“, die Menge erst beim zweiten); der Kalender nennt dieselben Arbeiten. Der zweite Haken hakt den Kalender-Schritt ab, der erste gilt bis zum nächsten Foto. Startseite, Ergebnis und Schritt-Seite nennen Aufgabe, Zeitfenster und Menge, gerechnet auf dem iPhone. Nachsäen gilt nur für die betroffenen Stellen (je Stelle eigene Fläche; beim ganzen Rasen aus dem Anteil im Foto geschätzt, ohne Befund 10 m² angenommen, einstellbar) oder auf Wunsch für den ganzen Rasen; bei zu wenig Licht heißt der Rat Schattenrasen, vorher Sonnenstunden zählen.
- **Stellen-Verlauf:** Fotos einer Stelle zuordnen („Am Zaun“), Vorher und Jetzt nebeneinander, Merkmal-Verlauf.
  Nachkontrollen einer gespeicherten Stelle zählen nicht als Gratis-Auswertung und gehen auch, wenn diese verbraucht sind.
- **Unkraut-Bestimmung** mit eigenem Wissen zu 44 häufigen Rasenpflanzen (`PlantGuide`, acht Sprachen): woran man sie erkennt, was sie über den Boden sagt, was hilft. Bei anderen Pflanzen wählt die KI nur Kennungen (`signs`, `measures`), die App schreibt feste Sätze. Der eigene Rat zur Pflanze steht immer zuerst, danach die Reihenfolge der Arbeit: entfernen, Boden vorbereiten, nachsäen, pflegen. Die Aussagen zu den Pflanzen sind noch fachlich gegenzulesen.
- **Jahres-Pflegekalender** aus fester Tabelle (Stand 11/2026, „bitte selbst prüfen“), angepasst an Nutzung, Sonne,
  Klima (mild / durchschnittlich / rau), Probleme und Südhalbkugel; Haken und Erinnerungen je Zeitfenster (Nachsäen im Frühjahr hakt den Herbst nicht ab); Erinnerungen nur lokal; Plan als Text teilen.
- **Düngen nur mit Grund:** Bei gelben oder braunen Stellen fragt die App kurz nach (trocken, Tier, frisch gedüngt, blass, weiß nicht). Dünger rät sie nur bei wahrscheinlichem Nährstoffmangel und nie bei Trockenheit, Tierurin oder in den sechs Wochen nach einer Düngung. Einträge im Tagebuch zählen wie Haken.
- **Stickstoff statt Gramm:** Gehalt und Art der Packung einstellbar, Grenze je Gabe und für jede zwölf Monate; mehr lässt sich nicht wählen. Alles in den letzten zwölf Monaten Gedüngte zählt mit (Haken, Tagebuch, Antwort „frisch gedüngt“), je Düngung mindestens 5 g; die Menge einer abgehakten Gabe bleibt fest. Im Tagebuch sind Gehalt und Menge offen und vorbelegt (eigene Packung, sonst 25 g mit 20 %) und zählen genau. Ohne Angabe schätzt die App 7 g. Reicht das Jahr nur wegen einer Schätzung nicht, sperrt sie nicht, sondern sagt das und fragt nach der Menge (`FeedBlock.estimated`). Zwei Meldungen am Foto zählen als eine Düngung, bis der Nutzer die zweite bestätigt. Vor der ersten Menge fragt die App mit einem Tipp, ob mehr als 28 % auf der Packung steht; ohne Antwort zeigen Startseite, Ergebnis, Schritt, Monatsliste und Rechner keine Menge. Geteilter Plan und Zeile unter „Ich“ rechnen bis dahin mit 28 % und sagen es dazu.
- **Warnhinweise:** Bei jeder Pflanze „Nie essen oder verfüttern“, bei Giftpflanzen (feste Liste auf dem Gerät und Angabe der KI) ein ruhiger Warnhinweis. Beim Ausstechen stehen Handschuhe, Kinder und Tiere direkt am Schritt, mit Namen, wenn die Pflanze giftig, vielleicht giftig oder nicht sicher bestimmt ist (`StepNotes`: Ergebnis, Anleitung, Startseite, Monatsliste, Mitteilung, geteilter Plan). In keinem Befund erscheint ein freier Satz der KI: Sie wählt Kennungen, die App schreibt Überschrift (Ort, Problem, Name) und alle Sätze. Dazu kommen Jahreszeit und Tagebuch (`FindingContext`). Den Namen einer Pflanze zeigt die App nur aus ihren eigenen Listen, sonst den botanischen, sonst „Unbekannte Pflanze“. Warnungen in weggelassenen Sätzen heben das Feld `toxic` an, Entwarnungen und Kennungen senken nie etwas (`PlantWords`). Weiß die App nicht, ob eine Pflanze giftig ist, steht genau das da. Pilze bestimmt die App nie. Nach Dünger und Kalk: Kinder und Tiere fernhalten; Eisensulfat nur als Warnung, ohne Menge.
- **Mengenrechner** gratis und ohne Foto: Dünger, Nachsaat, Neuansaat, Kalk, Wasser; Wert je m² änderbar, Warnung bei
  zu viel. Die KI nennt nie Mengen.
- „Wir verkaufen nichts: keine Marken, keine Provision“ unter „Ich“.

## Neue Gestaltung der Startseite (Foto und Mäher, nur zum Testen)
Umschaltbar unter „Ich“ („Gestaltung zum Testen“, nur Entwicklungs-Fassung und TestFlight, `LookVariant`); voreingestellt bleibt „Bisher“. Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen.
- **Aufbau** (`MowHomeView`, nach dem Entwurf vom 2.1.2027, von drei blinden Prüfern 3:0 vorgezogen): das Foto der Stelle randlos bis unter die Uhr (dunkler Verlauf, helle Uhr über `ClockTone`), darüber eine weiße Fläche mit runden Ecken: groß „Jetzt Moos ausrechen“, ein kurzer Text mit Ort, Arbeit danach, Menge und Bedingung (`MowPage.lead`: „Am Zaun. Danach Schattenrasen nachsäen, 200 g auf 10 m². Nur ab vier Sonnenstunden am Tag.“) und die Schutzhinweise. Fest unten „Erledigt“ (lässt sich rückgängig machen, `MowFinish`; VoiceOver nennt die Arbeit dazu), darunter zwei gleich hohe graue Kapseln „So geht’s“ (Schritt-Seite) und „Neues Foto“ und eine ruhige Zeile „September: alle Arbeiten, 1 von 4 gemacht“ (Seite des Monats, dort auch alles Gemachte). Das Foto gibt nach (`MowStack`), damit alles ohne Rollen zu sehen ist.
- **Schilder im Foto** nur dort, wo der Befund Fundstellen liefert (`MowMarks`), nie unter der Uhr oder der weißen Fläche; „Schatten“ nur, wenn er selbst das Problem ist. Ein leerer Ring zeigt die Stelle, das Wort steht daneben. Liefert der Befund keine, steht er im Text („Am Zaun: Moos, kahle Stellen“). Der Tipp auf das Foto führt zur Stelle.
- **Foto gehört zu anderer Arbeit oder fehlt:** An seiner Stelle steht ein mitgeliefertes Foto, das zur Arbeit passt, immer mit „Beispiel“ (`MowExample`: lückiger Rasen zum Nachsäen, Löwenzahn zum Ausstechen). Nennt die Giftwarnung eine Pflanze, steht dort das jüngste eigene Foto genau dieser Pflanze mit Namen und Tag als Schild auf dem Foto, ohne eigenes nur beim Hahnenfuß und Löwenzahn ein Beispiel, sonst keines. Nur beim Mähen und Laub steht dort der Mäher, links gemäht ist der gemachte Anteil. Das jüngste Foto mit Befund steht als Zeile darunter.
- **Giftwarnung:** eigener abgesetzter Kasten unter der Überschrift auf der weißen Fläche, voller Wortlaut, vor der Arbeit danach.
- **Nichts zu tun** (alles gemacht, Pause): das jüngste Foto ohne Schilder, sonst ein Beispielfoto; unten „Neues Foto“.
- **Winterruhe:** Das letzte eigene Foto steht oben, immer mit dem Schild „Foto vom 9. September“ (`MowPhotoDay`), nie ohne. Bei größter Schrift steht es klein im Text.
- **Winterruhe** ist ein Zustand ohne Abhaken (`MowPage.isResting`, `CareTask.isRest`), in der neuen Gestaltung auch auf der Schritt-Seite, im Monat und im Kalender.
- **Danach:** genau eine Arbeit (`MowPage.follow`); die Warnung vor einer giftigen Pflanze geht vor. Giftwarnung und Dünger-Hinweis stehen mit Zeichen immer bei ihrer Arbeit, in der Warnfarbe; kommt das Düngen erst danach, steht derselbe Satz in Textfarbe, nur das Zeichen farbig (`isCalm`). Die Giftwarnung bleibt immer laut; das Foto wird kleiner, damit sie ohne Rollen zu sehen sind. Bleibt im Monat nichts offen, steht darunter der nächste (`MowPage.next`, ohne Menge).
- **Gesperrt oder Frage offen:** Unter der Überschrift stehen die Frage zur Packung oder der Satz, warum der Dünger warten muss; unten steht dann die Kamera.
- **Größte Schrift:** derselbe Aufbau; fest bleibt nur der Hauptknopf, „So geht’s“, „Neues Foto“ und die Monatszeile rollen untereinander mit.

## Besonderheiten
- **Keine Mittel empfehlen, die verboten sind:** Die KI-Anweisung verbietet Unkrautvernichter, Pflanzenschutzmittel,
  Markennamen, Wirkstoffe und Hausmittel wie Essig oder Salz. Dünger wird nur „ohne Unkrautvernichter“ empfohlen,
  Kalk nur nach Bodentest.
- Alle Werte und Mengen sind als Schätzung/Richtwert gekennzeichnet. Kein Mindestalter.
- Abgrenzung: keine andere App der Familie befasst sich mit Garten oder Pflanzen.

## Datenblatt (was das Gerät verlässt)
Gespeichert wird nur auf dem iPhone. Zur Auswertung werden nur Foto und die hier genannten Angaben übertragen,
und nur nach der Zustimmung (Kern). Das Rasen-Foto geht nach dem Auslösen gleich hinaus, wenn die Prüfung auf dem iPhone
es nicht als unscharf oder zu dunkel meldet; bei weiteren Fotos und beim Unkraut erst, wenn der Nutzer auf „Auswerten“ tippt.

| Feld | Wann | An wen | Wozu |
|---|---|---|---|
| 1 bis 3 Fotos, verkleinert, ohne Ort und Kameradaten (Kern `ImagePrep`) | je Auswertung | Vermittler (Cloudflare Worker), dann OpenAI | Befund |
| `mode` (Rasen oder Unkraut) | je Auswertung | dto. | Art der Auswertung |
| `lawn_use` (Zier-, Spiel-, Schatten-, Neuer Rasen) | je Auswertung | dto. | Einordnung, z. B. kein Vertikutieren im ersten Jahr |
| `sun` (sonnig, halbschattig, schattig) | je Auswertung | dto. | Schatten als Ursache für Moos |
| `climate` (mild, durchschnittlich, rau) | je Auswertung | dto. | Jahreszeit einordnen |
| `month`, `hemisphere` | je Auswertung | dto. | Jahreszeit |
| `description` (freier Text, nur wenn eingegeben) | je Auswertung | dto. | Ergänzung des Nutzers |
| `app`, `locale`, `region` (Kern) | je Auswertung | dto. | Rezept und Sprache |
| Zufällige Gerätekennung (Kern, Kopfzeile `x-device-id`) | je Auswertung | nur Vermittler | Grenze je Minute gegen Missbrauch, nicht dauerhaft gespeichert |

Bewusst **nicht** gesendet: Fläche, Boden, Mäher, Tagebuch, Angaben zur Dünger-Packung, die Antwort auf die Frage zu gelben Stellen, Sorgen aus dem Fragebogen, Name der Stelle, frühere Ergebnisse
(würden das Urteil färben; den Vergleich mit dem letzten Foto rechnet das Gerät). Kein Standort.
Noch offen (Messlatte 3.0, Regel 4): am gebauten Stand prüfen, dass vor der Zustimmung und nach Ablehnung kein Aufruf
erfolgt und der Vermittler keine Fotos protokolliert. Bis dahin gilt A17 als „teilweise“.

## Bedarfsblatt
- **Wer zahlt wofür:** Hausbesitzer mit Problemstelle (Moos, Lücken, Unkraut) für unbegrenzte Befunde und Stellen-
  Verlauf. Rechner und Kalender bleiben gratis.
- **Wie oft kommt der Anlass vor:** saisonal, März bis Oktober; typisch 3 bis 8 Fotos im Jahr, Nachkontrollen
  derselben Stelle alle 3 bis 6 Wochen. Im Winter kaum Nutzung.
- **Heutige Alternative und Kosten:** Packungsangabe und Gartenmarkt-Beratung (gratis), ChatGPT mit Foto (gratis oder
  im eigenen Abo), Rasen-Apps von Düngerherstellern (gratis, aber an Produkte gebunden), Gärtner vor Ort (ab etwa
  50 € je Besuch, Annahme).
- **Abo oder Einmalkauf:** Wegen des saisonalen Anlasses ist ein Jahresabo oder ein Saison-Einmalkauf ehrlicher als ein
  Monatsabo. Vorschlag: Jahresabo als Hauptangebot, Monatsabo nur daneben; Einmalkauf „Saison“ als Frage an den Kern.
- **Zurückstellen, wenn:** der Freigabetest (SOLL.md) die Ursachen nicht verlässlich genug trennt oder Nutzer im
  Vergleich mit ChatGPT plus Packungsangabe keinen Vorteil sehen. Entscheidung trifft der Inhaber.

## Quellen der Saatmenge
- Nachsaat 20 g je m², Spanne 10 bis 25 g: Hauert, Datenblatt Rasennachsaat (https://docs.hauert.com/ch/datasheets/rasennachsaat_de.pdf). In der App ohne Markennamen: „Packungen nennen 10 bis 25 g“.
- Neuansaat 25 g je m²: Bayerische Landesanstalt für Weinbau und Gartenbau, Basiswissen Rasenbau, 2016 (https://www.lwg.bayern.de/mam/cms06/landespflege/dateien/basiswissen_rasenbau.pdf).
- Wasser 15 bis 20 l je m², Moos und Schatten: dieselbe Stelle, Rasenpflege, 2016 (https://www.lwg.bayern.de/mam/cms06/landespflege/dateien/rasenpflege.pdf).
- Kalk weiter ohne geprüfte Quelle; so steht es auch in der App.

## Quellen der Düngermengen (28.12.2026)
Alle Quellen **nur Suchauszug**, nicht selbst im Ganzen gelesen: Die Seiten von LWG und Hauert waren aus der Arbeitsumgebung gesperrt. Vor dem Store selbst nachlesen.

| Regel in der App | Wert | Quelle |
|---|---|---|
| Höchstens je Gabe, mineralisch | 5 g N je m² | Plantura (https://www.plantura.garden/rasen/duengen/stickstoffduenger-fuer-rasen); Bayerische Gartenakademie, zitiert bei https://www.garden-shop.at/bewaesserung-duengung/duengerrechner/ |
| Höchstens je Gabe, organisch | 10 g N je m² | LWG, Rasenpflege (https://www.lwg.bayern.de/mam/cms06/landespflege/dateien/rasenpflege.pdf); im Auszug bleibt offen, ob je Gabe oder im Jahr |
| Höchstens im Jahr | 20 g N je m² | Deutsche Rasengesellschaft, Gebrauchsrasen 10 bis 20 g (https://rasengesellschaft.de/rasenthema-detailansicht/rasenthema-dezember-2013) und 15 bis 28 g (https://rasengesellschaft.de/rasenthema-detailansicht/maerz-2022-03); Landwirtschaftskammer Niedersachsen 20 bis 25 g in 3 bis 5 Gaben (https://www.lwk-niedersachsen.de/gartenakademie/news/38976_Einen_schoenen_dichtgruenen_Rasen) |
| Eine abgehakte Düngung zählt mindestens | 5 g N je m² | keine Quelle, eigene vorsichtige Festlegung |
| Düngung ohne die App, Menge unbekannt (geschätzt) | 7 g N je m² | Landwirtschaftskammer Niedersachsen: 20 bis 25 g im Jahr in 3 bis 5 Gaben, also 4 bis 8 g je Gabe (Verweis oben); drei Gaben im Jahr üblich (Rasengesellschaft, zitiert bei https://www.oekotest.de/freizeit-technik/rasen-duengen-wann-ist-der-beste-zeitpunkt-fuer-die-herbstduengung-und-welcher-duenger-eignet-sich_11219_1.html). 20 g durch 3 sind knapp 7 g |
| Höchstens im Jahr, Schatten | 10 g N je m² | keine Quelle, eigene vorsichtige Festlegung |
| Pause zwischen zwei Düngungen | 6 Wochen | keine Quelle, eigene vorsichtige Festlegung |
| Eisensulfat: Flecken, Kinder, Tiere | Warnung, keine Menge | RHS (https://www.rhs.org.uk/advice/profile?pid=422), Lawnsmith |
| Giftpflanzen | feste Warnliste, nicht vollständig | BfR, Risiko Pflanze (https://www.bfr.bund.de/cm/350/risiko-pflanze-einschaetzung-und-hinweise.pdf) |

## Quellen zur Giftigkeit der 44 Rasenpflanzen (28.12.2026)
Alle **nur Suchauszug**. Im Zweifel gilt der strengere Hinweis. „Die App weiß es nicht“ heißt nie ungiftig.

| Pflanze | Hinweis in der App | Quelle |
|---|---|---|
| Weißklee (*Trifolium repens*) | kann giftig sein | https://equine.ca.uky.edu/news-story/toxin-topic-alsike-clover-and-red-clover |
| Rotklee (*Trifolium pratense*) | kann giftig sein | https://www.canr.msu.edu/news/know_what_you_grow_clover_toxicity_and_horses |
| Hopfenklee (*Medicago lupulina*) | kann giftig sein | https://extensionpubs.unl.edu/publication/ec3037/pdf/view/ec3037-2018.pdf |
| Löwenzahn (*Taraxacum*) | die App weiß es nicht | https://ker.com/?p=6257 |
| Gänseblümchen (*Bellis*) | kann giftig sein | https://plants.ces.ncsu.edu/plants/bellis-perennis |
| Breitwegerich (*Plantago major*) | die App weiß es nicht | https://horsedvm.com/poisonous/plantain |
| Spitzwegerich (*Plantago lanceolata*) | die App weiß es nicht | https://thehorse.com/?p=21251 |
| Vogelmiere (*Stellaria media*) | kann giftig sein | https://cals.cornell.edu/weed-science/weed-profiles/common-chickweed |
| Hornkraut (*Cerastium*) | die App weiß es nicht | keine gefunden |
| Ehrenpreis (*Veronica*) | die App weiß es nicht | https://plantpono.org/wp-content/uploads/WRA_Report_Veronica-persica_2024-06-14.pdf |
| Braunelle (*Prunella*) | die App weiß es nicht | https://phytochem.nal.usda.gov/node/6247, kein Bericht über Vergiftungen |
| Kriechender Günsel (*Ajuga*) | kann giftig sein | https://plantaddicts.com/is-ajuga-poisonous/, Angaben widersprechen sich |
| Schafgarbe (*Achillea*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/yarrow |
| Gundermann (*Glechoma*) | giftig | https://www.nrcs.usda.gov/sites/default/files/2022-09/GroundIvy-CreepingCharlie.pdf |
| Hahnenfuß (*Ranunculus repens*) | giftig | https://extension.missouri.edu/publications/g4970 |
| Scharbockskraut (*Ficaria*) | giftig | https://mda.state.mn.us/lesser-celandine |
| Jakobskreuzkraut (*Jacobaea vulgaris*) | giftig | https://www.countryfile.com/wildlife/trees-plants/ragwort-guide |
| Schachtelhalm (*Equisetum*) | giftig | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/field-horsetail |
| Johanniskraut (*Hypericum*) | giftig | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/st-johns-wort |
| Fingerhirse (*Digitaria*) | kann giftig sein | https://fieldreport.caes.uga.edu/publications/C915/nitrate-toxicity-in-animals/ (kann Nitrat anreichern) |
| Einjährige Rispe (*Poa annua*) | die App weiß es nicht | keine gefunden |
| Quecke (*Elymus repens*) | kann giftig sein | https://extension.usu.edu/rangeplants/grasses-and-grasslikes/quackgrass (Mutterkorn) |
| Borstenhirse (*Setaria*) | kann giftig sein | https://extension.umn.edu/horse-pastures-and-facilities/plants-cause-mouth-blisters (Borsten verletzen das Maul) |
| Distel (*Cirsium*) | kann giftig sein | https://www.ndsu.edu/agriculture/extension/publications/nitrate-poisoning-livestock (Nitrat) |
| Kleiner Sauerampfer (*Rumex acetosella*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/dock |
| Ampfer (*Rumex obtusifolius*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/dock |
| Brennnessel (*Urtica*) | kann giftig sein | https://www.petpoisonhelpline.com/poison/stinging-nettle/ |
| Ackerwinde (*Convolvulus arvensis*) | kann giftig sein | https://pubmed.ncbi.nlm.nih.gov/7495531 |
| Hirtentäschel (*Capsella*) | kann giftig sein | https://edepot.wur.nl/576217 |
| Behaartes Schaumkraut (*Cardamine hirsuta*) | die App weiß es nicht | https://plants.ces.ncsu.edu/plants/cardamine-hirsuta, ohne Angabe zu Gift |
| Ferkelkraut (*Hypochaeris*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/catsear |
| Habichtskraut (*Hieracium pilosella*) | die App weiß es nicht | keine gefunden |
| Herbst-Löwenzahn (*Scorzoneroides autumnalis*) | kann giftig sein | https://www.lls.nsw.gov.au/help-and-advice/livestock-health-and-production/livestock-advice/plants-poisonous-to-livestock (Verwechslung mit Ferkelkraut) |
| Kriechendes Fingerkraut (*Potentilla reptans*) | die App weiß es nicht | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cinquefoil (dort nicht als giftig geführt) |
| Sauerklee (*Oxalis corniculata*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/shamrock-plant |
| Vogelknöterich (*Polygonum aviculare*) | kann giftig sein | https://rangeplants.tamu.edu/plant/knotweed/ |
| Hornklee (*Lotus corniculatus*) | kann giftig sein | https://www.nature.com/articles/1931109a0.pdf |
| Taubnessel (*Lamium*) | kann giftig sein | https://www.canr.msu.edu/weeds/extension/henbit |
| Mastkraut (*Sagina*) | die App weiß es nicht | https://inature.app/species/sagina-procumbens-l, zu wenig bekannt |
| Veilchen (*Viola*) | kann giftig sein | https://garden.rcplondon.ac.uk/Plant/Details/1348 (Samen und Wurzeln) |
| Wilde Möhre (*Daucus*) | kann giftig sein | https://equine.mgcafe.uky.edu/news-story/weed-month-wild-carrot, Verwechslung mit Schierling |
| Wolfsmilch (*Euphorbia*) | giftig | https://www.rhs.org.uk/plants/popular/euphorbia/growing-guide |
| Storchschnabel (*Geranium*) | die App weiß es nicht | keine gefunden |
| Giersch (*Aegopodium*) | kann giftig sein | https://www.gartenjournal.net/giersch-verwechslung (Verwechslung) |

## Fotos vor dem Store
- Weißklee: seit 25.12.2026 ein echtes Foto (`demo-klee.jpg`, Pexels-Lizenz, Herkunft in `BILDNACHWEISE.md`).
- Eigene Handyfotos statt der Beispiele: Moos und kahle Erde am Zaun, dieselbe Stelle sechs Wochen nach dem Nachsäen, blühender Weißklee, Löwenzahn als Rosette mit gelber Blüte.
- Der Mäher ist ein Handmäher; für Mähroboter-Besitzer fehlt eine eigene Zeichnung.

## Sprachen
Acht Sprachen: DE, EN, FR, ES, IT, PT, NL, PL (App-Texte, Beispiele, Warnlisten, Datenschutz- und Hilfeseite, `docs/store-texte.md`). FR, ES, IT, PT, NL und PL sind noch nicht von Muttersprachlern gegengelesen.

## Offene Punkte
- Rezept `lawn` im Proxy veröffentlichen, bevor diese Fassung hochgeladen wird (Feld `toxic`, Kennungen `signs`, `measures`, `evidence`, `place`, Regeln zu Gift, Pilzen und Dünger). Ohne die Kennungen läuft die App weiter, dann mit allgemeineren Sätzen.
- Aussagen zu 44 Rasenpflanzen, Zeigerwerten und Maßnahmen (`plant.*`, `sign.*`, `measure.*`, `check.*`) fachlich gegenlesen lassen.
- Quellen der Düngermengen und zur Giftigkeit selbst lesen (siehe oben).
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/rasenrat/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- A21: erledigt durch Kern-Runde 1 (Zustimmungs-Seite vor der ersten Auswertung).
- B6.4 / P7: tägliche Gratis-Auswertung zusätzlich zu den ersten Gratis-Auswertungen.
- A11: „Neu auswerten“ mit demselben Foto nach geänderten Angaben, ohne neue Gratis-Auswertung zu verbrauchen.
