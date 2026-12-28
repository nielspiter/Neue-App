# Entdeckerfuchs, Lauf 5, 28.12.2026

## Stand
- App-Zweig `claude/pruefung-entdeckerfuchs`, voller Commit `6c954343ee5354b754f46b3926fe6a0eb634afbe` (davor `12c894769987ee67acd48a0fb6c474cd65ec9c71`).
- Prüfzweig `claude/pruef-entdeckerfuchs5` (`8e177485c934ff343bea6e083cd833ba40b752b9`): nur CI-Lauf **52278020202** (Bau und Tests), läuft, Ergebnis offen. Keine neuen Fotos.
- Stehen gelassen wie verlangt: Prüflauf 52272176179 und Fotos 52272191567, beide gehören zum Stand **vor** diesem Lauf. Bei beiden wartet der App-Bau noch.
- Unter Linux nachgerechnet (Regeln, Lexikon, Listen, Texte): 78 Testfunktionen, 0 Fehler, auch mit Region USA. Proxy 170 von 170. `check_strings.py`: Übersetzungen OK. **Ansichten und Datenbank-Tests sind nicht übersetzt**, das zeigt erst die CI.
- Langsamste eigene Tests unter Linux: `testEveryEntryReachesTheChild` 17 Sekunden, `testEverySentencePassesTheGuard` 11 bis 17 Sekunden. Zusammen mit den übrigen Lexikon-Tests rund 45 Sekunden, auf dem Intel-Mac wohl mehr.

## Punkte
Gegenprobe: Neue Tests gegen alte Regeln und alte Texte. Jeder mit * markierte Test schlägt dort an.

| Punkt | Änderung | Test |
|---|---|---|
| E1 | Speiseeis in allen Sprachen ohne Schild. Wörter mit zwei Bedeutungen („Glace“, „IJs“) gelten nur als harmlos, wenn die KI „Essen“ meldet und das Wort vorn steht. „Glace“ als Ding, im Freien oder selbst eingetippt, „plaque de glace“, „Eisfläche“ und Plastiktüten behalten das Schild | * `testIceCreamIsNotTheFrozenLake` |
| E1 Test | Jeder Eintrag unter jedem Namen in acht Sprachen: eigener Text und Rätsel, oder das Schild steht mit Grund in `rightlyShielded`. Steht dort etwas ohne Schild, schlägt der Test auch an. Das Schild wird je Name für jede Art geprüft, der Text beim ersten Namen für jede und sonst für eine Art | * `testEveryEntryReachesTheChild` |
| Weitere solche Fälle | Ohne Schild: Strandball, Grashalm (en), Meerestier (en), Krabbe, Hummer und Seepferdchen (es, it, pt), Kellerassel (en, pt), Haustür (pt), Wendeltreppe, Wildfrucht (pl), Klettergerüst (pl), Treppe als Bauwerk (es, it, pt), Wanze als Tier (fr) | derselbe |
| Fachlich | Hundertfüßer-Namen in en, es, it, pt, nl gestrichen, dazu „Wij“ (pl); Schwein und Spiegel gestrichen (jetzt Nestbau und Rüsselscheibe); Zebrastreifen „wahrscheinlich“; „die meisten Pinguine“; gerührt wird nur „Eiscreme“; „hellere rote Lichter“ beim Bremsen | * `testCorrectedFactsStayCorrected` (Hundertfüßer, Schwein, Zebra); Pinguin, Eis und Bremslicht nur gelesen |
| Schilder neu | Teelicht, Entkalker, Laserpointer, Skolopender, Sekundenkleber, Pfefferspray, Hahnenfuß, Schöllkraut, Wolfsmilch, offener Gullydeckel, Wasserperlen (pt) in acht Sprachen | * `testMissedDangersCarryTheShield` |
| Schilder weg | Schultüte, Heißluftballon, Seesaw, Jigsaw puzzle, Streetcar, Sea star, Pill bug, Segelboot und Straßenbahn (pt), Seepferdchen (es) | * `testHarmlessThingsCarryNoFalseShield` |
| Werkzeug | Eigener Text nur noch unter den Namen im Eintrag (Werkzeug, Spaten …). Messer, Säge, Axt, Bohrmaschine zeigen immer die Sätze zur Gefahr, auch wenn die KI nichts meldet | * `testDangerousToolsKeepTheDangerSentences` |
| Bierflesje | samt weiterer Bier-Wörter abgelehnt (nl) | * `testDutchBearIsNotRefused` |
| Text | Fisch (fr), Eichhörnchen, Kaninchen, Spielzeugauto und 11 weitere Einträge nennen jetzt ihr Tier oder Ding; Regenbogen mit zweitem Bogen; Spielplatz mit Rutsche und Reibung; Haushalt für die Kleinen konkreter | * `testBigParagraphStandsOnItsOwn`, jetzt auch mit „Ihre“, „Seine“, „Manche haben“ in acht Sprachen |
| U1 | 25 neue Einträge in acht Sprachen: jetzt 138 Funde und 35 Gruppen. Kaulquappe wieder dabei; eigene Sätze für die Tiere mit dem gemeinsamen Säugetier-Text; Wohnung und Stadt | * `testAnimalsHaveTheirOwnText`, * `testLexiconIsCompleteInEveryLanguage` |

## Alt gegen neu (Fund 40)
204.303 Fälle, alte gegen neue Regeln: alle Wörter der Warnlisten, Prüflisten und Lexikonnamen in acht Sprachen, je mit neun Arten, dazu 48.000 zufällige Paare und sinnlose, leere und überlange Namen.
- **203 strenger, 400 milder.** Alle milderen Stellen durchgesehen: Jede geht auf eines der gewollten harmlosen Wörter oben zurück, kein Gefahrenwort ist allein milder geworden.
- Zufallspaare aus harmlosem Wort und Gefahrenwort („Sea star belladonna“) verlieren nur den Anteil des harmlosen Worts, der Rest warnt weiter.
- Drei Stellen hängen am Vorschlag der KI: „Glace“ und „IJs“ als Essen, „Jigsaw“ als Spielzeug, „Escalera/Scala/Escada“ als Bauwerk. Meldet die KI selbst Gefahr, gilt das Schild trotzdem.
- „Beach ball“ und „Ballon de plage“ sind ganz ohne Hinweis, wie der Ball sonst auch.
- Warnlisten: 0 von 1200 und 0 von 1080 gefährlichen Funden ohne Hinweis (unverändert). Harmlose ganz ohne Hinweis: 175 von 640 (vorher 173) und 274 von 688. Falsche Schilder dort 4 statt 8: Jigsaw (en, nur als Ding), Plastikbecher (es, it), Wachsmalstift (pl).

## Messung mit der alten Liste (90 Dinge, `Tests/EverydayFinds.swift`, unverändert)
| Fall | eigener Eintrag | Gruppentext | nur allgemein |
|---|---|---|---|
| passende Kennung, ebenso älterer Dienst | 51 (vorher 41) | 30 (35) | **9** (14) |
| KI meldet „none“, obwohl der Name im Lexikon steht | 0 | 74 | 16 (17) |

Nur allgemein: Badewanne, Weihnachtsbaum, Springbrunnen, Statue, Gullydeckel, Einkaufswagen, Fliegenpilz, Bach, Sonnenuntergang.
**Grenzen:** eigene Liste, nur Deutsch, angenommene KI-Antworten. Ich kannte die Liste beim Auswählen der Einträge, die Zahl ist also geschönt. Maßstab bleibt die Liste des Prüfers.

## Geänderte alte Tests
- `testEveryEntryReachesTheChild` neu geschrieben: vorher nur der erste Name, Schilder still übersprungen. Strenger.
- `testLexiconIsCompleteInEveryLanguage`: mindestens 138 statt 113.
- `testBigParagraphStandsOnItsOwn`, `testMissedDangersCarryTheShield`, `testHarmlessThingsCarryNoFalseShield`, `testDangerousToolsKeepTheDangerSentences`, `testDutchBearIsNotRefused`: nur ergänzt.
- Keiner entfernt oder gelockert.

## Entscheidungen
- Badewanne behält Schild und Gefahren-Sätze: Ihr eigener Text macht Lust aufs Baden und passt nicht unter ein Schild. Der Eintrag bleibt dadurch unsichtbar.
- Straßenschild auf Englisch behält das Schild (steht an der Straße), zeigt aber den eigenen Text ohne Rätsel.
- Rolltreppe (es, it, pt), Schornstein (fr, es, it: heißt auch Kamin), Spiegel, Vase, Seeigel (en, es, it, pt, nl) behalten das Schild. Auf Deutsch, Französisch und Polnisch hat der Seeigel weiter nur den freundlichen Hinweis.
- Springbrunnen und Krankenwagen weggelassen: keine tragfähige Quelle.
- `FindRules.version` 5: gespeicherte Funde werden einmal nach den neuen Regeln geprüft.
- Kern unverändert. Außerhalb der App nur `kids.ts` geändert: 25 neue Kennungen.

## Offen
- Rezept `kids` vor dem Hochladen veröffentlichen, ebenso die berichtigte Datenschutzseite. Beides nicht getan.
- Kein Muttersprachler hat die sieben Übersetzungen gelesen.
- Quellen: Die Seiten ließen sich hier nicht öffnen. Geprüft ist nur, was die Suche als Inhalt der Seite zeigte.
- Flusspferd und Nashorn tragen kein Schild, nur „nicht anfassen“ (wie der Elefant). War nicht Teil des Auftrags, bitte entscheiden.
- „Mille-pattes“ (fr) heißt im Alltag auch der Hundertfüßer; der Name blieb.
- Bei rund 29 der alten Funde steht die Rätsel-Antwort nicht in den zwei Sätzen für 3 bis 5 Jahre; nicht geändert.

## Neue Einträge mit Quelle, alle fachlich gegenzulesen
Gezeigt ist der Absatz für 9 bis 11 Jahre; der Rest steht in `Resources/Lexikon/lexikon-de.txt`.

| Eintrag | Sätze | Quelle |
|---|---|---|
| Meerschweinchen (`guinea_pig`) | Neugeborene Meerschweinchen haben schon offene Augen und laufen bald herum. Meerschweinchen stammen aus den Bergen Südamerikas, den Anden. Wilde Meerschweinchen leben in Gruppen zusammen. | https://www.lernhelfer.de/schuelerlexikon/biologie/artikel/meerschweinchen · https://www.wissen.de/lebt-das-meerschweinchen-eigentlich-im-meer · https://www.spektrum.de/magazin/meerschweinchen-als-sozialstrategen/1014862 |
| Hamster (`hamster`) | Der Feldhamster sammelt im Bau einen Vorrat für den Winter. Feldhamster leben meistens allein. Vom Hamster kommt das Wort hamstern, das heißt: viel Vorrat anlegen. | https://www.nabu.de/natur-und-artenwissen/saeugetiere/portraets-saeugetiere/laut-werden-fuer-den-feldhamster · https://www.lernhelfer.de/schuelerlexikon/biologie/artikel/hamster · https://nlwkn.niedersachsen.de/download/50641 |
| Hirsch (`deer`) | Das Reh ist nicht die Frau vom Hirsch, sondern eine eigene Tierart. Junge Rehe und junge Rothirsche haben helle Flecken im Fell, so sind sie gut getarnt. Bei den meisten Hirscharten trägt nur das Männchen ein Geweih. | https://www.srf.ch/kids/eltern/einfach-erklaert-ist-das-ein-reh-oder-ein-hirsch · https://www.berchtesgaden.de/nationalpark/tiere/der-rothirsch · https://www.nabu.de/tiere-und-pflanzen/saeugetiere/sonstige-saeugetiere/30840.html (jährlicher Abwurf nur für den Rothirsch gefunden; „nur das Männchen“: Allgemeinwissen) |
| Nashorn (`rhino`) | Schlamm auf der Haut schützt Nashörner vor Sonne und Insekten. Manche Vögel picken Insekten von der Haut der Nashörner. Das Horn vom Nashorn besteht aus Keratin, wie Haare und Fingernägel. | https://www.wwf.de/fileadmin/fm-wwf/Publikationen-PDF/Spitzmaulnashorn_2020_final.pdf · https://www.ifaw.org/de/tiere/panzernashorn |
| Känguru (`kangaroo`) | Ein neugeborenes Känguru ist winzig und kommt ganz allein in den Beutel. Die Sehnen in den Beinen federn, das spart beim Hüpfen Kraft. Kängurus sind Beuteltiere, das Junge wächst im Beutel heran. | https://www.planet-wissen.de/natur/wildtiere/beuteltiere/index.html · https://wissen.de/artikel/warum-koennen-kaengurus-so-weit-und-ausdauernd-huepfen · https://www.australia.com/de-de/things-to-do/wildlife/kangaroo-interesting-facts.html |
| Fuchs (`fox`) | Füchse hören Mäuse sogar unter dem Schnee. Füchse leben auch in Städten, dort finden sie viel Futter. Füchse fressen Mäuse, Regenwürmer und auch Früchte. | https://www.spektrum.de/kolumne/eulbergs-toenende-tierwelt-der-rotfuchs/2245693 · https://www.berlin.de/ba-lichtenberg/auf-einen-blick/freizeit/gruen/wildtiere/artikel.1305322.php (Nahrung: Allgemeinwissen) |
| Ziege (`goat`) | Ziegen haben waagerechte Pupillen und sehen damit fast rundherum. In Marokko klettern Ziegen sogar auf Bäume und fressen die Früchte. Ziegen sind Wiederkäuer wie Kühe und kauen ihr Futter noch einmal. | https://news.berkeley.edu/?p=51557 · https://www.nationalgeographic.com/animals/article/moroccos-tree-climbing-goats |
| Esel (`donkey`) | Der Hausesel stammt vom Afrikanischen Wildesel ab. Über die großen Ohren gibt der Esel Wärme ab. Ein Esel ist nicht stur: Er bleibt stehen und prüft erst den Weg. | https://www.planet-wissen.de/natur/haustiere/esel/index.html · https://www.srf.ch/wissen/natur-tiere/natur-tiere-wundertier-esel-seine-besten-features-in-bildern |
| Seehund (`seal`) | Mit den Barthaaren spüren Seehunde, wo ein Fisch geschwommen ist. Seehunde können lange die Luft anhalten und tief tauchen. Junge Seehunde ohne Mutter heißen Heuler, weil sie laut rufen. | https://idw-online.de/de/news666627 · https://hamsterkiste.de/1402 · https://wissenschaft.de/artikel/spuerhunde-mit-sensiblem-bart (Name „Heuler“: Allgemeinwissen) |
| Flusspferd (`hippo`) | Flusspferde sind mit den Walen verwandt und nicht mit den Pferden. Unter Wasser kann das Flusspferd Ohren und Nase verschließen. Mit Augen, Ohren und Nase oben am Kopf bemerkt ein Flusspferd im Wasser alles. | https://www.wissen.de/lexikon/flusspferde · https://admin.zoo-hannover.de/media/themenheft-flusspferde-zooschule-2020.pdf |
| Erdmännchen (`meerkat`) | Sieht der Wächter einen Feind, ruft er laut, und alle laufen in den Bau. Wilde Erdmännchen leben in trockenen Gegenden im Süden von Afrika. Oft wohnen Erdmännchen in Höhlen, die andere Tiere gegraben haben. | https://www.beobachter.ch/umwelt/flora-fauna/erdmannchen-sie-ist-der-boss · https://wissenschaft.de/artikel/kriegstanz-der-erdmaennchen · https://lex.dk/surikat |
| Eule (`owl`) | Eulen können ihre Augen nicht bewegen, darum drehen sie den ganzen Kopf. Weiche Federn mit Fransen machen den Flug der Eule leise. Knochen und Haare ihrer Beute spucken Eulen als Ballen aus, er heißt Gewölle. | https://www.planet-wissen.de/natur/voegel/eulen/index.html · https://www.wissen.de/bildwb/weshalb-koennen-eulen-lautlos-fliegen |
| Papagei (`parrot`) | Beim Papagei zeigen zwei Zehen nach vorn und zwei nach hinten. Beim Klettern nutzen Papageien den Schnabel wie ein drittes Bein. Papageien gelten als klug und lernen schnell. | https://www.planet-wissen.de/natur/voegel/papageien/index.html · https://cob.silverchair.com/jeb/article/225/17/JEB243510/276475/Birds-get-a-leg-up-from-their-beaks |
| Kaulquappe (`tadpole`) | Kaulquappen atmen mit Kiemen, später wächst ihnen eine Lunge. Mit winzigen Raspelzähnchen fressen viele Kaulquappen Algen. Am Ende verschwindet der Schwanz, und der kleine Frosch geht an Land. | https://www.spektrum.de/lexikon/biologie-kompakt/kaulquappe/6280 · https://www.planet-wissen.de/natur/reptilien_und_amphibien/froesche_und_kroeten/metamorphose-100.html · https://dewiki.de/Lexikon/Kaulquappe |
| Spinnennetz (`spider_web`) | Winzige Klebetropfen halten im Radnetz die Insekten fest. Die Kreuzspinne frisst ihr altes Netz und baut aus dem Stoff ein neues. Staub macht ein Netz mit der Zeit stumpf, dann klebt es nicht mehr. | https://www.nabu.de/natur-und-artenwissen/spinnentiere/baumeister-auf-acht-beinen · https://www.lernhelfer.de/schuelerlexikon/biologie/artikel/spinnentiere-netzbau · https://www.srf.ch/sendungen/me-biodiversitaet/ich-bin-die-kreuzspinne-und-fresse-manchmal-meinen-partner-auf |
| Vogelnest (`bird_nest`) | Schwalben bauen ihr Nest aus Lehm und Speichel. Der Buchfink tarnt sein Nest außen mit Flechten. Innen ist ein Nest oft mit Federn und Haaren gepolstert. | https://www.friedrich-verlag.de/friedrich-plus/grundschule/kunst/malen-zeichnen-co/nestbau-schalenknacken-und-federschlag-23090 · https://www.nabu.de/downloads/2-tiere-und-pflanzen/voegel/mehlschwalbennest.pdf |
| Schokolade (`chocolate`) | Die Maya und Azteken machten aus Kakao ein Getränk, oft mit scharfen Gewürzen. Bei den Azteken waren Kakaobohnen auch Geld. Der Kakaobaum wächst nur, wo es immer warm und feucht ist. | https://www.alimentarium.org/de/wissen/der-kakaobaum · https://www.planet-wissen.de/kultur/voelker/azteken/azteken-kakao-100.html |
| Blitz (`lightning`) | Das Licht ist schneller als der Schall, darum kommt der Donner nach dem Blitz. Der Blitz macht die Luft sehr heiß, sie dehnt sich aus, und das ist der Donner. Folgt der Donner schnell auf den Blitz, ist das Gewitter nah. | https://www.srf.ch/sendungen/school/physik-chemie-biologie/gewitter-verstehen-wie-blitze-entstehen-und-was-donner-bedeutet · https://www.lernhelfer.de/schuelerlexikon/physik/artikel/donner |
| Staubsauger (`vacuum_cleaner`) | Ein Filter hält den Staub fest, die Luft strömt wieder hinaus. Einer der ersten Staubsauger war so groß, dass ihn Pferde zogen. Früher stand der Staubsauger auf der Straße, und Schläuche führten ins Haus. | https://www.history.com/articles/vacuum-cleaner-invention · https://en.wikipedia.org/wiki/Vacuum_cleaner |
| Waschmaschine (`washing_machine`) | Früher rieben Menschen die Wäsche auf einem Waschbrett. Der Waschtag war früher sehr anstrengend und dauerte oft lange. Die ersten Waschmaschinen wurden mit der Hand gedreht. | https://www.planet-wissen.de/gesellschaft/sauberkeit/waesche_waschen/index.html · https://wissenschaft.de/artikel/waesche-einfuellen-waschmittel (Schleudern, von Hand gedrehte Maschinen: Allgemeinwissen) |
| Globus (`globe`) | Der älteste erhaltene Erdglobus steht in Nürnberg. Eine flache Karte verzerrt die Erde, ein Globus zeigt die Formen richtig. Ein Globus steht schräg, weil auch die Achse der Erde schräg steht. | https://www.spektrum.de/news/martin-behaim-der-mann-der-die-welt-auf-eine-kugel-bannte/2208461 (verzerrte Karte, schräge Achse: Schulwissen, kein eigener Treffer) |
| Brettspiel (`board_game`) | Schon im alten Ägypten gab es ein Brettspiel, es hieß Senet. Im Grab des Pharaos Tutanchamun lagen Spielbretter. Wer Schach spielt, plant mehrere Züge voraus. | https://www.planet-wissen.de/gesellschaft/spiele_und_spielzeug/brettspiele_spass_seit_jahrtausenden/pwiesenetdasaeltestebrettspiel100.html · https://www.metmuseum.org/de/essays/board-games-from-ancient-egypt-and-the-near-east |
| Käse (`cheese`) | Bakterien im Käse bilden Gas, daraus werden die Löcher. Die Flüssigkeit, die beim Käsemachen übrig bleibt, heißt Molke. Käse gibt es aus der Milch von Kühen, Schafen und Ziegen. | https://www.planet-wissen.de/gesellschaft/lebensmittel/kaese/index.html · https://web.de/magazine/wissen/wissenschaft-technik/nachgefragt-loecher-kaese-17350412 |
| Verkehrsschild (`road_sign`) | Das Stoppschild ist auch von hinten an seiner Form zu erkennen. Das Stoppschild sieht in sehr vielen Ländern fast gleich aus. Auch mit Schnee darauf verrät die Form, dass es ein Stoppschild ist. | https://www.auto-motor-und-sport.de/verkehr/weltweit-gleich-warum-hat-ein-stoppschild-acht-ecken/ |
| Briefkasten (`mailbox`) | Die Postleitzahl zeigt der Maschine, wohin ein Brief soll. Die Maschine druckt einen Strichcode auf den Brief. Vom Briefzentrum fahren die Briefe weiter in die richtige Gegend. | https://www.deutschepost.de/de/s/so-funktioniert-die-deutsche-post-heute/vom-briefkasten-zur-haustuer.html |

Ersatz beim Schwein (Nestbau der Sau, Rüsselscheibe): https://www.planet-wissen.de/natur/haustiere/schweine/pwiewissensfragen100.html · https://www.tierschutzmachtschule.at/download/1094.pdf. Zweiter Regenbogen und Reibung auf der Rutsche: Schulphysik, keine eigene Quelle.
