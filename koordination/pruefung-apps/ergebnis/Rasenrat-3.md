# Rasenrat, Runde 3: N5, R1 bis R3, N4-Rest (28.12.2026)

**Stand:** Zweig `claude/rasenrat-leitbild`, `4f96cd924e5a94f56aba47863c4fc19efaa394de`.
**Prüfzweig:** `claude/pruef-rasenrat3`, `0cc81876452aea6d6a14cb6fa85fe8333f1af50a`. Prüflauf 52265925243, voller Fotosatz 52265924303. Beide laufen, Ergebnis nicht abgewartet.
**Alte Läufe:** 52219786650 abgebrochen (App-Bau hatte nicht begonnen). 52219785735 war am App-Bau gescheitert: in `CheckResultView.swift` gab es `marks` doppelt. Behoben; danach alle Ansichten auf doppelte Namen durchgesehen, keine weiteren. Der Übersetzer hatte dort aufgehört, weitere Baufehler sind also möglich.

## Geändert, mit Test (`Tests/SicherheitTests.swift`, `SprachenTests.swift`, `proxy/test/lawn.test.ts`)
| Punkt | Änderung | Test |
|---|---|---|
| N5 | Steht eine Pflanze oder ein Pilz im Befund, schreibt die App jeden Satz selbst: Überschrift aus Problem und Name, Notiz leer, Ursachen, Proben und Gründe fest. Die KI wählt Kennungen (`signs`, `measures`, `evidence`). Neu: `PlantGuide` mit 44 Rasenpflanzen (Erkennen, Boden, Hilfe) in acht Sprachen. | `testNoFreeSentenceReachesTheUser`: die 61 Sätze an 16 Stellen; mit Pflanze oder Pilz erscheint keiner, ohne Pflanze keine Entwarnung und keine Warnung. `testCommonPlantsKeepTheirOwnKnowledge`, `testEveryPlantHasItsOwnTextsInEveryLanguage` (keine zwei gleichen Texte; läuft erst im Prüflauf) |
| N5, Befund ohne Pflanze | Freie Sätze bleiben nur, wenn sie von Gras, Boden, Licht oder Wasser handeln und kein Tier, Kind oder Mensch darin vorkommt. Sonst fester Text, auch bei Tierurin. | derselbe, `testLawnSentencesStay` |
| Ausnahme im alten Test | Die zwei ausgenommenen Sätze werden jetzt mitgeprüft. | `testNoAllClearSurvivesAndEveryWarningDoes` |
| Alt und neu | Alte Felder bleiben im Rezept, neue sind in der App freiwillig. Alte gespeicherte Befunde und Sicherungen werden beim Lesen aufgeräumt. Kennungen und Entwarnungen senken eine Warnung nie. | `testOldAndNewAnswersDecodeBothWays`, `testStoredFindingsAreCleanedWhenRead`, `testFreeTextAndCodesOnlyTighten` |
| R1 | „Über Giftigkeit ist nichts bekannt, vorsichtig sein.“ bei der Pflanze, mit Namen auch an den Handlungsschritten und im geteilten Befund. | `testUnknownToxicityIsSaidEverywhere` |
| R2 | Tagebuch: Gehalt und Menge eintragbar. Ohne Angabe zählen 10 g N je m² statt 5 g, ebenso bei der Antwort „frisch gedüngt“. Auch in der Sicherung. | `testDiaryAmountCountsAndUnknownIsHigh` |
| R3 | War kurz vorher schon eine Düngung bekannt, steht unter der Antwort ein Schalter „noch einmal gedüngt“. Eingeschaltet zählen zwei. | `testSecondReportCountsWhenConfirmed` |
| N4-Rest | Vor der ersten Menge: „Steht auf der Packung mehr als 28 % Stickstoff? Es ist die erste der drei Zahlen.“, zwei Knöpfe. „Ja“ rechnet mit 46 %, bis der eigene Gehalt eingestellt ist. Bis zur Antwort keine Menge auf Startseite, Ergebnis, Schritt, Monatsliste und im Rechner. | `testPackIsAskedBeforeTheFirstAmount` |

Neue Bilder: `duenger-schritt`, `duenger-g-schritt`. Für den Tagebuch-Eintrag, den Schalter aus R3 und eine unbekannte Pflanze gibt es kein eigenes Bild.

## Was geprüft ist
- Auf Linux: 85 Tests der Rechen- und Textlogik in allen acht Sprachen ohne Fehler. 200.000 Zufallsfälle ohne Verstoß. Vermittler: Rasen 8 von 8, Sprachen 1 von 1. Textprüfung OK.
- Gegenprobe: N5, R1, R2, R3 und N4 im Code zurückgedreht, dann schlagen 8 Tests an.
- Laufzeit: langsamster Test auf Linux 25 bis 28 Sekunden, alle anderen unter 5. Auf dem GitHub-Mac nicht gemessen.
- **Nicht geprüft:** Die Ansichten sind noch nie vollständig übersetzt worden, das macht erst der Prüflauf. Ob echte KI-Antworten die Kennungen sinnvoll wählen, ist nicht erprobt.

## Entscheidungen
- 10 g ohne Angabe: die größte Gabe, die die App selbst zulässt (organisch). Folge: Zwei Düngungen ohne Mengenangabe füllen die Jahresgrenze von 20 g, danach rät die App nicht mehr zum Düngen. Eine eingetragene Menge unter 5 g zählt weiter als 5 g.
- Zwei Meldungen gelten ohne Bestätigung weiter als eine Düngung.
- Geteilter Plan und die Zeile unter „Ich“ zeigen die Menge auch vor der Antwort, mit dem Hinweis auf 28 %.
- Widersprechen sich Name und botanischer Name, nimmt die App die allgemeinen Sätze.
- Wilde Möhre und Giersch gelten als „vielleicht giftig“, weil sie giftigen Doldenblütlern ähneln.

## Offen
- **Restrisiko:** Bei einer Pflanze, die die App nicht kennt, zeigt sie den Namen der KI (höchstens drei Wörter, kein Satz). Stünde dort eine ungewöhnliche kurze Entwarnung, erkennt sie nur die Wortliste. In Befunden ohne Pflanze gilt dasselbe für Sätze über Gras und Boden.
- Rezept `lawn` vor dem Hochladen veröffentlichen. Mit dem alten Dienst läuft die App weiter, bei unbekannten Pflanzen mit allgemeineren Sätzen.
- Für die 10 g gibt es keine Quelle, es ist eine eigene vorsichtige Festlegung.
- Texte in FR, ES, IT, PT, NL, PL von Muttersprachlern gegenlesen lassen.

## Fachlich gegenzulesen
Aus allgemeinem Wissen geschrieben, ohne Quelle je Satz. Deutsch; die anderen Sprachen sagen dasselbe.

| Pflanze | Erkennen | Boden | Hilfe |
|---|---|---|---|
| Weißklee (*Trifolium repens*) | Dreiteilige Blätter mit heller Zeichnung, weiße Blütenköpfchen, kriechende Triebe. | Wächst stark, wo dem Gras Stickstoff fehlt. | Polster mit dem Rechen aufreißen und nachsäen; regelmäßig gedüngtes Gras verdrängt ihn. |
| Rotklee (*Trifolium pratense*) | Dreiteilige, weich behaarte Blätter, rosarote Blütenköpfe auf aufrechten Stängeln. | Typisch für selten gemähten, eher lehmigen Boden. | Jede Woche mähen, das hält er nicht lange aus; einzelne Stöcke ausstechen. |
| Hopfenklee (*Medicago lupulina*) | Kleeblätter mit winziger Spitze in der Mitte, kleine gelbe Köpfchen, später schwarze Früchte. | Zeigt trockenen, mageren Boden, oft mit Kalk. | Vor der Samenreife an der einen Pfahlwurzel herausziehen, das geht leicht. |
| Löwenzahn (*Taraxacum*) | Flache Rosette mit gezähnten Blättern, gelbe Blüte auf hohlem Stiel mit Milchsaft. | Mag nährstoffreichen, eher festen Boden mit Lücken im Gras. | Mit dem Unkrautstecher tief ausstechen, aus Wurzelresten treibt er neu. |
| Gänseblümchen (*Bellis*) | Kleine Rosette aus spatelförmigen Blättern, weiße Blüte mit gelber Mitte. | Kommt bei sehr kurzem Schnitt und festem Boden. | Den Mäher höher stellen und Rosetten einzeln ausstechen. |
| Breitwegerich (*Plantago major*) | Breite, runde Blätter mit kräftigen Längsadern, flach am Boden, lange grüne Ähre. | Deutliches Zeichen für festgetretenen Boden. | Rosette ausstechen und die Stelle mit der Grabegabel lockern. |
| Spitzwegerich (*Plantago lanceolata*) | Schmale, lange Blätter mit Längsadern, braune Ähre auf langem Stiel. | Hält Trockenheit aus und wächst auf magerem Boden. | Rosette samt Wurzel ausstechen, danach das Gras düngen und dichter werden lassen. |
| Vogelmiere (*Stellaria media*) | Zarte Matten, kleine eiförmige Blätter, weiße Sternblüten, eine Haarreihe am Stängel. | Zeigt lockeren, feuchten Boden mit viel Stickstoff. | Matten flach abziehen und offene Erde sofort einsäen. |
| Hornkraut (*Cerastium*) | Dunkelgrüne, dicht behaarte Blättchen in flachen Matten, kleine weiße Blüten. | Breitet sich in schwachem, oft zu tief gemähtem Rasen aus. | Matten mit dem Rechen aufrichten, abmähen und nachsäen. |
| Ehrenpreis (*Veronica*) | Kleine rundliche Blätter an fadendünnen Trieben, hellblaue Blüten. | Liebt feuchte Stellen im Halbschatten. | Triebe vollständig ausrechen, Schnittgut nicht liegen lassen: Aus Stückchen wachsen neue Pflanzen. |
| Braunelle (*Prunella*) | Eiförmige Blätter an kantigen Trieben, violette Blüten in kurzen Kolben. | Fühlt sich in feuchtem, lückigem Rasen wohl. | Kriechtriebe anheben, mit der flachen Wurzel herausziehen, Lücke einsäen. |
| Kriechender Günsel (*Ajuga*) | Glänzende, oft rötliche Blätter, blaue Blüten in aufrechten Kerzen, Ausläufer. | Zeigt frischen Boden im Schatten von Bäumen und Hecken. | Ausläufer verfolgen und Tochterrosetten mit herausnehmen; Schattenrasen nachsäen. |
| Schafgarbe (*Achillea*) | Sehr fein gefiederte, weiche Blätter mit würzigem Geruch, weiße Dolden. | Zeichen für Trockenheit und wenig Nährstoffe. | Flache Wurzelausläufer nach Regen mit der Grabegabel heben und tiefgründig wässern. |
| Gundermann (*Glechoma*) | Runde, gekerbte Blätter an langen Kriechtrieben, blauviolette Blüten, starker Geruch. | Kommt aus schattigen, feuchten Rändern in den Rasen. | Lange Triebe abheben und samt den Wurzeln an jedem Knoten ausrechen. |
| Hahnenfuß (*Ranunculus repens*) | Dreiteilig eingeschnittene, oft hell gefleckte Blätter, glänzend gelbe Blüten. | Zeigt nassen, schweren Boden. | Mit allen Ausläufern ausstechen und die Stelle belüften, damit Wasser abzieht. |
| Scharbockskraut (*Ficaria*) | Herzförmige, glänzende Blätter ab Februar, gelbe Sternblüten, verschwindet im Mai. | Wächst auf feuchtem Boden unter Laubbäumen. | Im Frühling mitsamt den kleinen Wurzelknollen ausheben, jede Knolle treibt neu. |
| Jakobskreuzkraut (*Jacobaea vulgaris*) | Tief zerteilte, krause Blattrosette, im zweiten Jahr hohe Stängel mit vielen gelben Blüten. | Siedelt auf offenen Stellen in magerem, selten gemähtem Gras. | Vor der Blüte mit Wurzel ausstechen und in den Restmüll geben. |
| Schachtelhalm (*Equisetum*) | Grüne, gegliederte Triebe mit quirligen Ästen wie kleine Tannen. | Zeigt Staunässe in der Tiefe und dichten Untergrund. | Triebe immer wieder abschneiden und den Boden tief lockern; die Wurzeln reichen zu weit hinab. |
| Johanniskraut (*Hypericum*) | Gelbe Sternblüten, kleine Blätter mit hellen Punkten im Gegenlicht. | Steht auf trockenen, sonnigen und mageren Flächen. | Stöcke vor der Samenbildung ausstechen und danach regelmäßig mähen. |
| Fingerhirse (*Digitaria*) | Breite, gelbgrüne Halme flach am Boden, Ähren wie gespreizte Finger. | Keimt ab Mai in warmen, trockenen Lücken. | Vor August ausziehen, bevor Samen reifen; im September dicht nachsäen. |
| Einjährige Rispe (*Poa annua*) | Hellgrüne kleine Büschel, die auch bei kurzem Schnitt weißlich blühen. | Füllt Lücken bei häufigem, flachem Gießen und festem Boden. | Seltener, dafür durchdringend wässern und Büschel vor dem Nachsäen ausrechen. |
| Quecke (*Elymus repens*) | Graugrüne, breite Halme in Horsten, darunter lange weiße Ausläufer. | Mag tiefgründigen, nährstoffreichen Boden. | Horst großzügig ausgraben und jedes Stück der weißen Ausläufer absammeln. |
| Borstenhirse (*Setaria*) | Weiche, borstige Ähren wie kleine Flaschenbürsten, Halme am Grund oft rötlich. | Tritt im Sommer in neu angelegtem, lückigem Rasen auf. | Beim Mähen Ähren auffangen; der erste Frost beendet die Pflanze. |
| Distel (*Cirsium*) | Stachelige, wellige Blätter, später violette Blütenköpfe. | Zeigt tiefen, nährstoffreichen und oft verdichteten Boden. | Junge Rosetten mit dicken Handschuhen und langem Stecher herausholen, Nachtriebe alle paar Wochen kappen. |
| Kleiner Sauerampfer (*Rumex acetosella*) | Pfeilförmige kleine Blätter, rötliche Blütenrispen, dünne gelbe Wurzelausläufer. | Zeigt sauren, sandigen und armen Boden. | Erst den pH-Wert testen und bei Bedarf kalken, dann die Ausläufer ausrechen. |
| Ampfer (*Rumex obtusifolius*) | Große, längliche Blätter mit rötlicher Mittelrippe, lange Pfahlwurzel. | Kommt auf schwerem, überdüngtem Boden vor. | Den oberen Teil der Pfahlwurzel mindestens 15 cm tief ausgraben. |
| Brennnessel (*Urtica*) | Gezähnte Blätter an vierkantigen Stängeln, brennt bei Berührung. | Zeigt sehr viel Stickstoff und frische Feuchte. | Mit festen Handschuhen die gelben Wurzelstränge herausziehen und den Rand sauber abstechen. |
| Ackerwinde (*Convolvulus arvensis*) | Pfeilförmige Blätter an windenden Trieben, weiß-rosa Trichterblüten. | Wurzelt sehr tief in warmem, lehmigem Boden. | Triebe über Monate bei jedem Austrieb abreißen, das erschöpft die Wurzel. |
| Hirtentäschel (*Capsella*) | Rosette mit gelappten Blättern, weiße Blütchen, herzförmige Früchte. | Nutzt offene Erde nach der Neuansaat. | Meist genügt der erste Schnitt, größere Rosetten vorher auszupfen. |
| Behaartes Schaumkraut (*Cardamine hirsuta*) | Kleine Rosette aus runden Fiederblättchen, schmale Schoten, die beim Berühren springen. | Keimt im Herbst auf feuchter, nackter Erde. | Früh im Jahr auszupfen, solange noch keine Schoten da sind. |
| Ferkelkraut (*Hypochaeris*) | Rau behaarte, buchtige Rosette, gelbe Blüten auf dünnen, verzweigten Stielen. | Steht auf magerem, leicht saurem Sandboden. | Rosette mit der fleischigen Wurzel ausstechen; öfter mähen verhindert Samen. |
| Habichtskraut (*Hieracium pilosella*) | Schmale Blätter mit langen Haaren und heller Unterseite, zitronengelbe Blüten. | Zeigt Hunger: sehr nährstoffarmer, trockener Boden. | Matten abstechen und das Gras im Frühjahr und Herbst düngen. |
| Herbst-Löwenzahn (*Scorzoneroides autumnalis*) | Schmale, tief gezähnte Rosette, gelbe Blüten erst ab Juli an gegabelten Stielen. | Verträgt Tritt und feuchten, schweren Boden. | Im Hochsommer vor der Blüte ausstechen und den Boden belüften. |
| Kriechendes Fingerkraut (*Potentilla reptans*) | Blätter mit fünf Fingern, gelbe Blüten mit fünf Blättern, lange Ausläufer. | Breitet sich auf verdichtetem Lehm mit offenen Stellen aus. | Mutterpflanze mit tiefer Wurzel ausgraben und die Ausläufer abziehen. |
| Sauerklee (*Oxalis corniculata*) | Kleeähnliche, herzförmige Blättchen, oft rötlich, kleine gelbe Blüten. | Wandert aus Beeten und Pflasterfugen in trockene Lücken ein. | Vorsichtig ganz auszupfen, bevor die Kapseln ihre Samen wegschleudern. |
| Vogelknöterich (*Polygonum aviculare*) | Drahtige, flach liegende Triebe mit kleinen schmalen Blättern, winzige Blüten in den Achseln. | Wächst fast nur auf stark betretenen Wegen und Spielflächen. | Weg verlegen oder Trittplatten legen, Boden lockern und mit Strapazierrasen einsäen. |
| Hornklee (*Lotus corniculatus*) | Fünf kleine Blättchen, gelbe, oft rötlich überlaufene Blüten in Dolden. | Zeigt trockenen, kalkhaltigen und mageren Boden. | Die tiefe Wurzel ausstechen; Blütentriebe mit dem Rechen aufstellen und abmähen. |
| Taubnessel (*Lamium*) | Herzförmige, gezähnte Blätter, die nicht brennen, rosa oder weiße Lippenblüten. | Mag humusreiche, frische Erde am Beetrand. | Flache Wurzeln von Hand herausziehen und die Rasenkante erneuern. |
| Mastkraut (*Sagina*) | Moosähnliche Polster aus nadelfeinen Blättchen, winzige weiße Blüten. | Zeigt dauerhaft feuchte, sehr kurz gemähte Flächen. | Polster mit einem Messer abheben, Boden belüften, Schnitthöhe anheben. |
| Veilchen (*Viola*) | Herzförmige Blätter in Büscheln, violette Blüten im zeitigen Frühjahr. | Deutet auf humosen Boden im lichten Schatten. | Dicke Wurzelstöcke ausstechen, Ausläufer entfernen und Schattenrasen einsäen. |
| Wilde Möhre (*Daucus*) | Fein geteilte Blätter, große weiße Dolde, oft mit dunklem Punkt in der Mitte. | Besiedelt trockene, kalkreiche und wenig gemähte Flächen. | Im ersten Jahr samt Pfahlwurzel ziehen; ähnliche Dolden sind sehr giftig, darum nie ohne Handschuhe. |
| Wolfsmilch (*Euphorbia*) | Gelbgrüne Blüten, weißer Milchsaft beim Abreißen. | Steht in sonnigen, trockenen Lücken und an Rändern. | Mit Handschuhen vor der Samenreife herausziehen, der Milchsaft darf nicht auf die Haut. |
| Storchschnabel (*Geranium*) | Rundliche, tief geteilte Blätter, rosa Blüten, Früchte wie ein Schnabel. | Keimt in schütterem Rasen auf warmem Boden. | Einjährige Pflanzen vor der Fruchtreife auszupfen und den Rasen vor dem Sommer schließen. |
| Giersch (*Aegopodium*) | Blätter aus dreimal drei Teilen, dreikantiger Stiel, weiße Dolden. | Kommt aus schattigen Beeten mit stickstoffreicher Erde. | Rasenkante tief abstechen, weiße Wurzeln auslesen; wöchentliches Mähen schwächt den Rest. |

**Zeigerwerte für andere Pflanzen**
- Wächst oft, wo dem Gras Stickstoff fehlt.
- Mag nährstoffreichen Boden.
- Deutet auf verdichteten Boden.
- Deutet auf feuchten Boden.
- Kommt mit Trockenheit besser zurecht als Gras.
- Kommt häufig auf saurem Boden vor; Sicherheit gibt nur ein Bodentest.
- Breitet sich aus, wenn sehr kurz gemäht wird.
- Nutzt Lücken im Rasen.
- Fühlt sich im Schatten wohler als Gras.

**Maßnahmen**
- Lücken dicht nachsäen, damit nichts Neues keimt
- Das Gras zur nächsten Düngezeit stärken, nicht bei Trockenheit
- Den pH-Wert mit einem Bodentest prüfen, erst dann kalken
- Nach Regen mit der ganzen Wurzel ausstechen
- Flache Triebe mit dem Rechen aufrichten und ausziehen
- Jeden neuen Austrieb gleich wieder abstechen
- Entfernen, bevor Samen reifen
- Höher mähen, etwa 4 bis 5 cm, das beschattet den Boden
- Selten, aber durchdringend wässern statt oft und wenig
- Den Boden mit der Grabegabel lockern und belüften
- Früh entfernen und in den Restmüll geben

**Proben zu den Ursachen**
- Zähl die Sonnenstunden an der Stelle. Unter vier am Tag ist zu wenig für normalen Rasen.
- Stich mit dem Spaten hinein: Geht es schwer, ist der Boden verdichtet.
- Steht einen Tag nach dem Regen noch Wasser, läuft es dort schlecht ab.
- Ein Bodentest aus dem Gartenmarkt zeigt den pH-Wert. Erst danach kalken.
- Ist das Gras auf der ganzen Fläche blass und der Boden feucht, fehlt eher Dünger.
- Steck einen Finger in den Boden: Ist er tief hinein trocken, fehlt Wasser.
- Vergleiche mit einer halbschattigen Stelle: Ist das Gras dort grün, war es die Hitze.
- Miss die Halme: Unter vier Zentimetern ist zu kurz. Ausgefranste Spitzen heißen stumpfes Messer.
- Schau, ob die Stelle auf einem Weg oder einer Spielfläche liegt.
- Urinflecken sind rund, mit dunkelgrünem Rand. Frische Flecken gleich mit viel Wasser spülen. Lockere Erdhügel stammen vom Maulwurf.
- Heb ein Stück Rasen an: Weiße, gekrümmte Larven fressen die Wurzeln.
- Zieh an einem Halm am Rand: Flecken auf dem Blatt oder ein fauliger Grund sprechen für eine Krankheit.
- Schneide ein Stück heraus: Ist die braune Filzschicht dicker als ein Zentimeter, vertikutieren.
- Fotografiere die Stelle in zwei Wochen noch einmal und vergleiche.
