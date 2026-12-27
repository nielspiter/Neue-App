# Lexikon-Kandidaten für Zutatenklar (Vorbereitung ZK-7)

Paket DA-0024. Stand der Liste: 6.12.2026. Nur Doku: `Resources/Lexicon.json` und `tools/make_lexicon.py` sind nicht geändert.

> **Nachtrag 27.12.2026:** Die häufigen Kandidaten sind seit der Tabellen-Fassung 2026-12 aufgenommen (`tools/zusatzstoffe.py`). Eindeutige Stoffe
> (Salze, Mineralien, Algen, Zellulose, Stärke, Süßstoffe) stehen als unbedenklich darin, was je nach Herkunft verschieden ist, als offen mit Grund.
> Die Quellen sind weiter nicht live geprüft, das fachkundige Gegenlesen steht aus. Die Zahlen unten beschreiben den Stand vom 6.12.

## 1 Was diese Liste ist

- 142 Kandidaten, die im Lexikon heute fehlen (97 Einträge, Version 2026-11). Sie sind **kein** Lexikon-Inhalt, sondern eine Arbeitsliste für ZK-7 nach Niels' Ja und fachkundigem Gegenlesen.
- Beschreibung sachlich wie im bestehenden Lexikon: Herkunft und Zweck, keine Gesundheitsurteile, kein „halal“/„haram“-Urteil, keine Bewertung von Risiken.
- **Häufigkeit** ist eine **Schätzung** des Verfassers (Eindruck aus dem deutschen Handel, keine Zählung, keine Datenbank). Stufen: häufig, gelegentlich, selten.
- Spalte **Gegenlesen = ja**: Herkunft kann pflanzlich oder tierisch sein (oder ist strittig). Diese Einträge brauchen für `halal`/`kosher`/`vegetarian`/`vegan` eine fachkundige Einstufung; hier steht bewusst keine.
- Die Quellen sind **nicht live geprüft**: In der Arbeitsumgebung war der Zugriff auf eur-lex.europa.eu und food.ec.europa.eu gesperrt (HTTP 403). Die Einordnung (Zusatzstoff, Name, E-Nummer, Zweck) stammt aus dem Wissen des Verfassers. **Vor ZK-7 muss jede Zeile gegen die Unionsliste geprüft werden.** Der Abruf-Stand der Quellen ist deshalb offen und je Quelle unten vermerkt.

## 2 Quellen (Kürzel in der Tabelle)

| Kürzel | Quelle | Link | Stand |
| --- | --- | --- | --- |
| Q1 | Verordnung (EG) Nr. 1333/2008, Anhang II (Unionsliste der Lebensmittelzusatzstoffe). Ergänzend: Unionsdatenbank der Zusatzstoffe https://food.ec.europa.eu/food-safety/food-improvement-agents/additives/database_en; Reinheitskriterien Verordnung (EU) Nr. 231/2012 https://eur-lex.europa.eu/eli/reg/2012/231/oj | https://eur-lex.europa.eu/eli/reg/2008/1333/oj | Rechtsakt in der jeweils geltenden Fassung; Fassung und Abrufdatum **nicht geprüft (Zugriff gesperrt)**, Einordnung nach Wissensstand des Verfassers 6.12.2026 |
| Q3 | Verordnung (EG) Nr. 1332/2008 über Lebensmittelenzyme | https://eur-lex.europa.eu/eli/reg/2008/1332/oj | Rechtsakt in der jeweils geltenden Fassung; Fassung und Abrufdatum **nicht geprüft (Zugriff gesperrt)**, Einordnung nach Wissensstand des Verfassers 6.12.2026 |
| Q4 | Verordnung (EU) Nr. 1169/2011 (Lebensmittelinformation, Zutatenverzeichnis, Anhang VII) | https://eur-lex.europa.eu/eli/reg/2011/1169/oj | Rechtsakt in der jeweils geltenden Fassung; Fassung und Abrufdatum **nicht geprüft (Zugriff gesperrt)**, Einordnung nach Wissensstand des Verfassers 6.12.2026 |
| Q5 | Verordnung (EG) Nr. 1334/2008 über Aromen | https://eur-lex.europa.eu/eli/reg/2008/1334/oj | Rechtsakt in der jeweils geltenden Fassung; Fassung und Abrufdatum **nicht geprüft (Zugriff gesperrt)**, Einordnung nach Wissensstand des Verfassers 6.12.2026 |
| Q6 | Keine amtliche Einzelquelle gefunden; Beschreibung allgemein bekannt, beim Gegenlesen mit einer Behörden- oder Fachquelle belegen | – | Rechtsakt in der jeweils geltenden Fassung; Fassung und Abrufdatum **nicht geprüft (Zugriff gesperrt)**, Einordnung nach Wissensstand des Verfassers 6.12.2026 |

Zur Erinnerung an die EFSA: Die Neubewertungen der Zusatzstoffe stehen auf https://www.efsa.europa.eu/de/topics/topic/food-additives. Sie werden hier nicht zitiert, weil das Lexikon keine Sicherheitsurteile enthält.

## 3 Wie Dubletten ausgeschlossen wurden

1. Alle E-Nummern der Kandidaten wurden gegen die E-Nummern der 97 Lexikon-Einträge (`e`-Feld, Eintrag `e450` = nur E450) verglichen: keine Übereinstimmung.
2. Alle deutschen und englischen Namen sowie alle Schreibweisen (Spalte „Schreibweisen“) wurden gegen alle Suchbegriffe (`keys`) und Namen (`de`, `en`) des Lexikons verglichen (ohne Groß-/Kleinschreibung): keine Übereinstimmung.
3. Per Hand geprüft, dass Sammel-Einträge des Lexikons nichts Gleiches abdecken: z. B. `plantmilk` (Milchsäure als Wort), `dairy` (Molke, Kasein), `fish` (Fischöl), `meat` (Fleischextrakt), `e500` (Natron), `e471`-Familie (Mono-/Diglyceride).
4. Bewusst **nicht** aufgenommen, weil schon vorhanden: alle E-Nummern des Lexikons, nämlich E100, E101, E120, E150A, E150D, E160A, E160B, E160C, E162, E163, E170, E172, E200, E202, E211, E250, E270, E290, E300, E306, E322, E330, E331, E334, E336, E406, E407, E410, E412, E414, E415, E422, E440, E450, E470A, E470B, E471, E472A, E472B, E472C, E472E, E473, E475, E476, E477, E481, E482, E491, E492, E500, E542, E570, E621, E627, E631, E635, E640, E901, E903, E904, E913, E920, E950, E951, E955, E960, E965, E966, E1105, E1442, E1510, E1518, E1520.
5. Bewusst **nicht** aufgenommen, weil in der EU nicht (mehr) zugelassen oder ohne Packungsbezug: z. B. E128, E131, E924. E171 ist aufgenommen, weil der Name auf älteren Packungen und Importen noch steht; der Hinweis dazu steht in der Zeile.

## 4 Kandidaten

Spalten: Nr | E-Nr | Name DE | Name EN | Kategorie | Sachliche Beschreibung | Häufigkeit (Schätzung) | Quelle | Gegenlesen | Schreibweisen (Vorschlag für `keys`)

| Nr | E-Nr | Name DE | Name EN | Kategorie | Beschreibung | Häufigkeit (Schätzung) | Quelle | Gegenlesen | Schreibweisen |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | E102 | Tartrazin | Tartrazine | Farbstoff | Gelber Farbstoff, synthetisch hergestellt. Auf der Packung steht ein Zusatzhinweis zur Aktivität und Aufmerksamkeit von Kindern, wenn er mit bestimmten anderen Farbstoffen kombiniert ist. | häufig | Q1 | nein | tartrazin, tartrazine |
| 2 | E104 | Chinolingelb | Quinoline yellow | Farbstoff | Gelber Farbstoff, synthetisch hergestellt. | gelegentlich | Q1 | nein | chinolingelb, quinoline yellow |
| 3 | E110 | Gelborange S | Sunset yellow FCF | Farbstoff | Orangefarbener Farbstoff, synthetisch hergestellt. | häufig | Q1 | nein | gelborange s, sunset yellow |
| 4 | E122 | Azorubin | Azorubine (carmoisine) | Farbstoff | Roter Farbstoff, synthetisch hergestellt. | gelegentlich | Q1 | nein | azorubin, carmoisin, azorubine |
| 5 | E124 | Cochenillerot A (Ponceau 4R) | Ponceau 4R (cochineal red A) | Farbstoff | Roter Farbstoff, synthetisch hergestellt. Der Name klingt nach Cochenille (E120), er ist aber ein anderer Stoff. | gelegentlich | Q1 | nein | cochenillerot a, ponceau 4r |
| 6 | E129 | Allurarot AC | Allura red AC | Farbstoff | Roter Farbstoff, synthetisch hergestellt. | häufig | Q1 | nein | allurarot, allura red |
| 7 | E132 | Indigotin | Indigo carmine | Farbstoff | Blauer Farbstoff, synthetisch hergestellt. | gelegentlich | Q1 | nein | indigotin, indigokarmin, indigo carmine |
| 8 | E133 | Brillantblau FCF | Brilliant blue FCF | Farbstoff | Blauer Farbstoff, synthetisch hergestellt. | gelegentlich | Q1 | nein | brillantblau, brilliant blue |
| 9 | E140 | Chlorophylle und Chlorophylline | Chlorophylls and chlorophyllins | Farbstoff | Grüner Farbstoff aus Pflanzen (z. B. Gras, Luzerne, Brennnessel). | gelegentlich | Q1 | nein | chlorophyll, chlorophyllin |
| 10 | E141 | Kupferkomplexe der Chlorophylle | Copper complexes of chlorophylls | Farbstoff | Grüner Farbstoff, aus Chlorophyll gewonnen und mit Kupfer verbunden. | gelegentlich | Q1 | nein | kupferkomplexe der chlorophylle, kupferchlorophyllin |
| 11 | E150b | Sulfitlaugen-Zuckerkulör | Caustic sulphite caramel | Farbstoff | Brauner Farbstoff, durch Erhitzen von Zucker hergestellt (Verfahren mit Sulfit). | selten | Q1 | nein | sulfitlaugen-zuckerkulör |
| 12 | E150c | Ammoniak-Zuckerkulör | Ammonia caramel | Farbstoff | Brauner Farbstoff, durch Erhitzen von Zucker hergestellt (Verfahren mit Ammoniak). | gelegentlich | Q1 | nein | ammoniak-zuckerkulör |
| 13 | E153 | Pflanzenkohle | Vegetable carbon | Farbstoff | Schwarzer Farbstoff aus verkohltem Pflanzenmaterial. | selten | Q1 | nein | pflanzenkohle, vegetable carbon |
| 14 | E160d | Lycopin | Lycopene | Farbstoff | Roter Farbstoff, vor allem aus Tomaten oder durch Fermentation gewonnen. | selten | Q1 | nein | lycopin, lycopene |
| 15 | E161b | Lutein | Lutein | Farbstoff | Gelber Farbstoff aus Pflanzen, z. B. Studentenblumen (Tagetes). | selten | Q1 | nein | lutein |
| 16 | E171 | Titandioxid | Titanium dioxide | Farbstoff | Weißer Farbstoff. In der EU seit 2022 nicht mehr als Lebensmittelzusatz zugelassen, kann aber auf Produkten außerhalb der EU oder älteren Packungen stehen. | selten | Q1 | nein | titandioxid, titanium dioxide |
| 17 | E174 | Silber | Silver | Farbstoff | Silberner Farbstoff für Überzüge und Dekor. | selten | Q1 | nein | silber |
| 18 | E175 | Gold | Gold | Farbstoff | Goldener Farbstoff für Überzüge und Dekor. | selten | Q1 | nein | gold, blattgold |
| 19 | E151 | Brillantschwarz BN | Brilliant black BN | Farbstoff | Schwarzer Farbstoff, synthetisch hergestellt. | selten | Q1 | nein | brillantschwarz, brilliant black |
| 20 | E155 | Braun HT | Brown HT | Farbstoff | Brauner Farbstoff, synthetisch hergestellt. | selten | Q1 | nein | braun ht, brown ht |
| 21 | E181 | Tannine | Tannins | Farbstoff / Hilfsstoff | Pflanzlicher Gerbstoff, z. B. aus Eichengallen; wird u. a. bei Getränken eingesetzt. | selten | Q1 | nein | tannine, tannin |
| 22 | E203 | Calciumsorbat | Calcium sorbate | Konservierungsstoff | Salz der Sorbinsäure (E200). | selten | Q1 | nein | calciumsorbat |
| 23 | E210 | Benzoesäure | Benzoic acid | Konservierungsstoff | Konservierungsstoff, synthetisch hergestellt; kommt auch natürlich in manchen Früchten vor. | gelegentlich | Q1 | nein | benzoesäure, benzoic acid |
| 24 | E212 | Kaliumbenzoat | Potassium benzoate | Konservierungsstoff | Salz der Benzoesäure. | gelegentlich | Q1 | nein | kaliumbenzoat |
| 25 | E220 | Schwefeldioxid | Sulphur dioxide | Konservierungsstoff | Konservierungsstoff, z. B. in Trockenfrüchten und Wein; ab 10 mg/kg als Allergen „Sulfite“ zu kennzeichnen. | häufig | Q1 | nein | schwefeldioxid, geschwefelt, sulphur dioxide |
| 26 | E221 | Natriumsulfit | Sodium sulphite | Konservierungsstoff | Sulfit; als Allergen „Sulfite“ zu kennzeichnen (ab 10 mg/kg). | selten | Q1 | nein | natriumsulfit |
| 27 | E223 | Natriumdisulfit | Sodium metabisulphite | Konservierungsstoff | Sulfit; als Allergen „Sulfite“ zu kennzeichnen (ab 10 mg/kg). | gelegentlich | Q1 | nein | natriumdisulfit, natriummetabisulfit |
| 28 | E224 | Kaliumdisulfit | Potassium metabisulphite | Konservierungsstoff | Sulfit, häufig bei Wein; als Allergen „Sulfite“ zu kennzeichnen (ab 10 mg/kg). | gelegentlich | Q1 | nein | kaliumdisulfit, kaliummetabisulfit |
| 29 | E234 | Nisin | Nisin | Konservierungsstoff | Wird durch Bakterien (Fermentation) gebildet; das Nährmedium kann Milchbestandteile enthalten. | selten | Q1 | ja | nisin |
| 30 | E235 | Natamycin | Natamycin | Konservierungsstoff | Wird durch Fermentation gewonnen; häufig auf der Rinde von Käse. | gelegentlich | Q1 | nein | natamycin, pimaricin |
| 31 | E242 | Dimethyldicarbonat | Dimethyl dicarbonate | Konservierungsstoff | Konservierungsstoff für Getränke, zerfällt nach kurzer Zeit. | selten | Q1 | nein | dimethyldicarbonat |
| 32 | E249 | Kaliumnitrit | Potassium nitrite | Konservierungsstoff | Pökelstoff für Fleisch- und Wurstwaren. | selten | Q1 | nein | kaliumnitrit |
| 33 | E251 | Natriumnitrat | Sodium nitrate | Konservierungsstoff | Pökelstoff, v. a. für Fleisch und Käse. | gelegentlich | Q1 | nein | natriumnitrat |
| 34 | E252 | Kaliumnitrat | Potassium nitrate | Konservierungsstoff | Pökelstoff (Salpeter), v. a. für Fleisch und Käse. | selten | Q1 | nein | kaliumnitrat, salpeter |
| 35 | E260 | Essigsäure | Acetic acid | Säuerungsmittel / Konservierungsstoff | Säure, die Essig seinen Geschmack gibt; wird durch Gärung oder synthetisch hergestellt. | häufig | Q1 | nein | essigsäure, acetic acid |
| 36 | E262 | Natriumacetate | Sodium acetates | Säureregulator / Konservierungsstoff | Salze der Essigsäure. | gelegentlich | Q1 | nein | natriumacetat, natriumdiacetat |
| 37 | E280 | Propionsäure | Propionic acid | Konservierungsstoff | Konservierungsstoff, v. a. für Brot und Backwaren. | gelegentlich | Q1 | nein | propionsäure |
| 38 | E281 | Natriumpropionat | Sodium propionate | Konservierungsstoff | Salz der Propionsäure. | gelegentlich | Q1 | nein | natriumpropionat |
| 39 | E282 | Calciumpropionat | Calcium propionate | Konservierungsstoff | Salz der Propionsäure, häufig in verpacktem Brot. | häufig | Q1 | nein | calciumpropionat |
| 40 | E296 | Äpfelsäure | Malic acid | Säuerungsmittel | Säure, die natürlich in Äpfeln vorkommt; für Lebensmittel meist synthetisch hergestellt. | häufig | Q1 | nein | äpfelsäure, malic acid |
| 41 | E297 | Fumarsäure | Fumaric acid | Säuerungsmittel | Säure, in Pflanzen vorkommend; wird auch durch Fermentation oder synthetisch gewonnen. | selten | Q1 | nein | fumarsäure |
| 42 | E301 | Natriumascorbat | Sodium ascorbate | Antioxidationsmittel | Salz der Ascorbinsäure (Vitamin C). | gelegentlich | Q1 | nein | natriumascorbat |
| 43 | E304 | Fettsäureester der Ascorbinsäure (Ascorbylpalmitat) | Fatty acid esters of ascorbic acid (ascorbyl palmitate) | Antioxidationsmittel | Verbindung von Ascorbinsäure mit Fettsäuren. Die Fettsäuren können pflanzlich oder tierisch sein. | selten | Q1 | ja | ascorbylpalmitat, ascorbylstearat |
| 44 | E307 | alpha-Tocopherol | alpha-Tocopherol | Antioxidationsmittel | Form von Vitamin E. | gelegentlich | Q1 | nein | alpha-tocopherol |
| 45 | E310 | Propylgallat | Propyl gallate | Antioxidationsmittel | Antioxidationsmittel, synthetisch hergestellt; v. a. in Fetten und Ölen. | selten | Q1 | nein | propylgallat |
| 46 | E315 | Isoascorbinsäure (Erythorbinsäure) | Erythorbic acid | Antioxidationsmittel | Isomer der Ascorbinsäure, v. a. in Fleischwaren. | selten | Q1 | nein | isoascorbinsäure, erythorbinsäure |
| 47 | E316 | Natriumisoascorbat | Sodium erythorbate | Antioxidationsmittel | Salz der Isoascorbinsäure, v. a. in Fleischwaren. | gelegentlich | Q1 | nein | natriumisoascorbat, natriumerythorbat |
| 48 | E319 | tert-Butylhydrochinon (TBHQ) | tert-Butylhydroquinone (TBHQ) | Antioxidationsmittel | Antioxidationsmittel, synthetisch hergestellt. | selten | Q1 | nein | tbhq, tert-butylhydrochinon |
| 49 | E320 | Butylhydroxyanisol (BHA) | Butylated hydroxyanisole (BHA) | Antioxidationsmittel | Antioxidationsmittel, synthetisch hergestellt. | selten | Q1 | nein | bha, butylhydroxyanisol |
| 50 | E321 | Butylhydroxytoluol (BHT) | Butylated hydroxytoluene (BHT) | Antioxidationsmittel | Antioxidationsmittel, synthetisch hergestellt; z. B. in Kaugummi. | selten | Q1 | nein | bht, butylhydroxytoluol |
| 51 | E325 | Natriumlactat | Sodium lactate | Säureregulator | Salz der Milchsäure; der Name bezieht sich auf die Säure, nicht auf Milch. Meist durch Fermentation von Zucker gewonnen. | gelegentlich | Q1 | nein | natriumlactat, natriumlaktat |
| 52 | E326 | Kaliumlactat | Potassium lactate | Säureregulator | Salz der Milchsäure, meist in Fleischwaren. | selten | Q1 | nein | kaliumlactat |
| 53 | E327 | Calciumlactat | Calcium lactate | Säureregulator | Salz der Milchsäure. | selten | Q1 | nein | calciumlactat |
| 54 | E332 | Kaliumcitrate | Potassium citrates | Säureregulator | Salze der Citronensäure. | selten | Q1 | nein | kaliumcitrat |
| 55 | E333 | Calciumcitrate | Calcium citrates | Säureregulator | Salze der Citronensäure. | gelegentlich | Q1 | nein | calciumcitrat |
| 56 | E338 | Phosphorsäure | Phosphoric acid | Säuerungsmittel | Säure, v. a. in Colagetränken. | gelegentlich | Q1 | nein | phosphorsäure |
| 57 | E339 | Natriumphosphate | Sodium phosphates | Säureregulator / Schmelzsalz | Salze der Phosphorsäure, z. B. in Schmelzkäse und Wurst. | gelegentlich | Q1 | nein | natriumphosphat, natriumphosphate |
| 58 | E340 | Kaliumphosphate | Potassium phosphates | Säureregulator | Salze der Phosphorsäure. | selten | Q1 | nein | kaliumphosphat |
| 59 | E341 | Calciumphosphate | Calcium phosphates | Trennmittel / Säureregulator | Salze der Phosphorsäure; Ausgangsstoff kann mineralisch sein. Knochenphosphat (E542) ist ein eigener Eintrag. | gelegentlich | Q1 | ja | calciumphosphat, tricalciumphosphat |
| 60 | E355 | Adipinsäure | Adipic acid | Säuerungsmittel | Säure, synthetisch hergestellt; z. B. in Backpulver und Getränkepulvern. | selten | Q1 | nein | adipinsäure |
| 61 | E363 | Bernsteinsäure | Succinic acid | Säuerungsmittel | Säure, in Pflanzen vorkommend; wird durch Fermentation oder synthetisch gewonnen. | selten | Q1 | nein | bernsteinsäure |
| 62 | E400 | Alginsäure | Alginic acid | Verdickungsmittel | Wird aus Braunalgen gewonnen. | selten | Q1 | nein | alginsäure |
| 63 | E401 | Natriumalginat | Sodium alginate | Verdickungsmittel | Salz der Alginsäure, aus Braunalgen. | gelegentlich | Q1 | nein | natriumalginat, alginat |
| 64 | E404 | Calciumalginat | Calcium alginate | Verdickungsmittel | Salz der Alginsäure, aus Braunalgen. | selten | Q1 | nein | calciumalginat |
| 65 | E405 | Propylenglycolalginat | Propane-1,2-diol alginate | Verdickungsmittel | Aus Alginat (Braunalgen) und Propylenglycol hergestellt. | selten | Q1 | nein | propylenglycolalginat |
| 66 | E413 | Traganth | Tragacanth | Verdickungsmittel | Pflanzliches Gummi aus Sträuchern der Gattung Astragalus. | selten | Q1 | nein | traganth, tragant |
| 67 | E416 | Karayagummi | Karaya gum | Verdickungsmittel | Pflanzliches Gummi aus dem Karaya-Baum. | selten | Q1 | nein | karayagummi |
| 68 | E417 | Taragummi | Tara gum | Verdickungsmittel | Aus den Samen des Tara-Strauchs. | selten | Q1 | nein | taragummi, tara gum |
| 69 | E418 | Gellan | Gellan gum | Verdickungsmittel | Wird durch Fermentation mit Bakterien gewonnen; z. B. in Pflanzendrinks. | gelegentlich | Q1 | nein | gellan, gellan gum |
| 70 | E425 | Konjak | Konjac | Verdickungsmittel | Aus der Konjakwurzel. | selten | Q1 | nein | konjak, konjac, glucomannan |
| 71 | E460 | Cellulose | Cellulose | Verdickungsmittel / Trennmittel | Pflanzenfaser, z. B. aus Holz oder Baumwolle; häufig in geriebenem Käse als Trennmittel. | gelegentlich | Q1 | nein | cellulose, mikrokristalline cellulose |
| 72 | E461 | Methylcellulose | Methyl cellulose | Verdickungsmittel | Aus Cellulose hergestellt. | gelegentlich | Q1 | nein | methylcellulose |
| 73 | E464 | Hydroxypropylmethylcellulose | Hydroxypropyl methyl cellulose | Verdickungsmittel | Aus Cellulose hergestellt; auch als Kapselhülle. | selten | Q1 | nein | hydroxypropylmethylcellulose, hpmc |
| 74 | E466 | Carboxymethylcellulose | Carboxy methyl cellulose | Verdickungsmittel | Aus Cellulose hergestellt. | gelegentlich | Q1 | nein | carboxymethylcellulose, cellulosegummi, cmc |
| 75 | E1404 | Oxidierte Stärke | Oxidised starch | Modifizierte Stärke | Mit Oxidationsmittel behandelte Stärke. | selten | Q1 | nein | oxidierte stärke |
| 76 | E1414 | Acetyliertes Distärkephosphat | Acetylated distarch phosphate | Modifizierte Stärke | Chemisch veränderte Stärke. | selten | Q1 | nein | acetyliertes distärkephosphat |
| 77 | E1422 | Acetyliertes Distärkeadipat | Acetylated distarch adipate | Modifizierte Stärke | Chemisch veränderte Stärke. | gelegentlich | Q1 | nein | acetyliertes distärkeadipat |
| 78 | E1450 | Stärkenatriumoctenylsuccinat | Starch sodium octenyl succinate | Modifizierte Stärke | Chemisch veränderte Stärke. | selten | Q1 | nein | stärkenatriumoctenylsuccinat |
| 79 | E1200 | Polydextrose | Polydextrose | Füllstoff | Wird aus Glucose und Sorbit hergestellt. | selten | Q1 | nein | polydextrose |
| 80 | E432 | Polysorbat 20 | Polysorbate 20 | Emulgator | Wird aus Sorbit, Fettsäure und Ethylenoxid hergestellt. Die Fettsäure kann pflanzlich oder tierisch sein. | selten | Q1 | ja | polysorbat 20 |
| 81 | E433 | Polysorbat 80 | Polysorbate 80 | Emulgator | Wird aus Sorbit, Ölsäure und Ethylenoxid hergestellt. Die Ölsäure kann pflanzlich oder tierisch sein. | selten | Q1 | ja | polysorbat 80 |
| 82 | E435 | Polysorbat 60 | Polysorbate 60 | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | polysorbat 60 |
| 83 | E436 | Polysorbat 65 | Polysorbate 65 | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | polysorbat 65 |
| 84 | E442 | Ammoniumphosphatide | Ammonium phosphatides | Emulgator | Wird meist aus Pflanzenölen (z. B. Raps) hergestellt, v. a. in Schokolade. | selten | Q1 | nein | ammoniumphosphatide |
| 85 | E474 | Zuckerglyceride | Sucroglycerides | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | zuckerglyceride |
| 86 | E483 | Stearyltartrat | Stearyl tartrate | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | stearyltartrat |
| 87 | E493 | Sorbitanmonolaurat | Sorbitan monolaurate | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | sorbitanmonolaurat |
| 88 | E494 | Sorbitanmonooleat | Sorbitan monooleate | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | sorbitanmonooleat |
| 89 | E495 | Sorbitanmonopalmitat | Sorbitan monopalmitate | Emulgator | Kann aus pflanzlichen oder tierischen Fetten hergestellt sein; die Packung nennt es meist nicht. | selten | Q1 | ja | sorbitanmonopalmitat |
| 90 | E445 | Glycerinester aus Wurzelharz | Glycerol esters of wood rosins | Emulgator | Aus Harz von Nadelbäumen; v. a. in Getränken mit Zitrusaroma. | selten | Q1 | nein | glycerinester aus wurzelharz |
| 91 | E444 | Saccharoseacetatisobutyrat | Sucrose acetate isobutyrate | Emulgator / Stabilisator | Aus Zucker und Säuren hergestellt; v. a. in Getränken. | selten | Q1 | nein | saccharoseacetatisobutyrat |
| 92 | E900 | Dimethylpolysiloxan | Polydimethylsiloxane | Entschäumer / Trennmittel | Silikonverbindung; verhindert Schaum, z. B. in Frittieröl. | selten | Q1 | nein | dimethylpolysiloxan |
| 93 | E902 | Candelillawachs | Candelilla wax | Überzugsmittel | Pflanzliches Wachs von der Candelilla-Pflanze. | selten | Q1 | nein | candelillawachs, candelilla wax |
| 94 | E905 | Mikrokristalline Wachse | Microcrystalline wax | Überzugsmittel | Wachs aus Erdöl. | selten | Q1 | nein | mikrokristalline wachse |
| 95 | E941 | Stickstoff | Nitrogen | Packgas / Treibgas | Gas, z. B. zum Verpacken. | selten | Q1 | nein | stickstoff |
| 96 | E942 | Distickstoffmonoxid | Nitrous oxide | Treibgas | Gas für Sprühsahne. | gelegentlich | Q1 | nein | distickstoffmonoxid, lachgas |
| 97 | E948 | Sauerstoff | Oxygen | Packgas | Gas, z. B. zum Verpacken. | selten | Q1 | nein | sauerstoff |
| 98 | E501 | Kaliumcarbonate | Potassium carbonates | Säureregulator | Salze der Kohlensäure; z. B. bei Kakao. | selten | Q1 | nein | kaliumcarbonat |
| 99 | E503 | Ammoniumcarbonate | Ammonium carbonates | Backtriebmittel | Hirschhornsalz. | gelegentlich | Q1 | nein | ammoniumcarbonat, hirschhornsalz |
| 100 | E504 | Magnesiumcarbonate | Magnesium carbonates | Trennmittel | Salz der Kohlensäure. | selten | Q1 | nein | magnesiumcarbonat |
| 101 | E508 | Kaliumchlorid | Potassium chloride | Salzersatz | Salz, auch als Kochsalzersatz. | selten | Q1 | nein | kaliumchlorid |
| 102 | E509 | Calciumchlorid | Calcium chloride | Festigungsmittel | Salz, z. B. in Konserven und Käse. | gelegentlich | Q1 | nein | calciumchlorid |
| 103 | E516 | Calciumsulfat | Calcium sulphate | Festigungsmittel | Gips; z. B. bei Tofu. | selten | Q1 | nein | calciumsulfat |
| 104 | E551 | Siliciumdioxid | Silicon dioxide | Trennmittel | Mineral; hält Pulver rieselfähig. | häufig | Q1 | nein | siliciumdioxid, siliziumdioxid, kieselsäure |
| 105 | E553b | Talkum | Talc | Trennmittel / Überzug | Mineral. | selten | Q1 | nein | talkum |
| 106 | E575 | Glucono-delta-lacton | Glucono-delta-lactone | Säuerungsmittel | Wird aus Glucose gewonnen; z. B. bei Tofu und Fleischwaren. | selten | Q1 | nein | glucono-delta-lacton, gdl |
| 107 | E620 | Glutaminsäure | Glutamic acid | Geschmacksverstärker | Aminosäure; meist durch Fermentation gewonnen. | gelegentlich | Q1 | nein | glutaminsäure |
| 108 | E622 | Monokaliumglutamat | Monopotassium glutamate | Geschmacksverstärker | Salz der Glutaminsäure. | selten | Q1 | nein | monokaliumglutamat |
| 109 | E626 | Guanylsäure | Guanylic acid | Geschmacksverstärker | Kann aus Hefe oder aus tierischen Quellen stammen. | selten | Q1 | ja | guanylsäure |
| 110 | E630 | Inosinsäure | Inosinic acid | Geschmacksverstärker | Kann aus Fleisch, Fisch oder durch Fermentation stammen. | selten | Q1 | ja | inosinsäure |
| 111 | E420 | Sorbit | Sorbitol | Süßungsmittel | Zuckeralkohol, aus Glucose hergestellt. | häufig | Q1 | nein | sorbit, sorbitol, sorbitsirup |
| 112 | E421 | Mannit | Mannitol | Süßungsmittel | Zuckeralkohol. | selten | Q1 | nein | mannit, mannitol |
| 113 | E952 | Cyclamat | Cyclamic acid and its salts | Süßungsmittel | Süßstoff, synthetisch hergestellt. | gelegentlich | Q1 | nein | cyclamat, cyclamate |
| 114 | E953 | Isomalt | Isomalt | Süßungsmittel | Zuckeralkohol, aus Zucker hergestellt. | gelegentlich | Q1 | nein | isomalt |
| 115 | E954 | Saccharin | Saccharin | Süßungsmittel | Süßstoff, synthetisch hergestellt. | selten | Q1 | nein | saccharin |
| 116 | E957 | Thaumatin | Thaumatin | Süßungsmittel | Süßes Eiweiß aus der Katemfe-Frucht. | selten | Q1 | nein | thaumatin |
| 117 | E959 | Neohesperidin DC | Neohesperidine DC | Süßungsmittel | Süßstoff, aus Zitrusschalen gewonnen und chemisch verändert. | selten | Q1 | nein | neohesperidin dc |
| 118 | E961 | Neotam | Neotame | Süßungsmittel | Süßstoff, synthetisch hergestellt. | selten | Q1 | nein | neotam |
| 119 | E962 | Aspartam-Acesulfam-Salz | Salt of aspartame-acesulfame | Süßungsmittel | Süßstoff aus Aspartam und Acesulfam. | selten | Q1 | nein | aspartam-acesulfam-salz |
| 120 | E967 | Xylit | Xylitol | Süßungsmittel | Zuckeralkohol, z. B. aus Birkenrinde oder Maiskolben. | häufig | Q1 | nein | xylit, xylitol, birkenzucker |
| 121 | E968 | Erythrit | Erythritol | Süßungsmittel | Zuckeralkohol, durch Fermentation gewonnen. | häufig | Q1 | nein | erythrit, erythritol |
| 122 | E999 | Quillajaextrakt | Quillaia extract | Schaumbildner | Aus der Rinde des Seifenrindenbaums; v. a. in Getränken. | selten | Q1 | nein | quillajaextrakt |
| 123 | E1521 | Polyethylenglycol | Polyethylene glycol | Überzugsmittel | Synthetisch hergestellt; v. a. in Nahrungsergänzung. | selten | Q1 | nein | polyethylenglycol |
| 124 | – | Pepsin | Pepsin | Enzym | Enzym, das aus Schweine- oder Rindermagen gewonnen werden kann; auch mikrobielle Enzyme gibt es. | selten | Q3 | ja | pepsin |
| 125 | – | Lipase | Lipase | Enzym | Enzym aus tierischen Quellen (z. B. Kalb) oder durch Mikroorganismen gewonnen; z. B. bei Käse. | selten | Q3 | ja | lipase, lipasen |
| 126 | – | Trypsin / Pankreatin | Trypsin / pancreatin | Enzym | Enzyme aus der Bauchspeicheldrüse, meist von Schwein oder Rind. | selten | Q3 | ja | trypsin, pankreatin, pancreatin |
| 127 | – | Blut, Blutplasma | Blood, blood plasma | Zutat | Tierisches Blut oder Blutbestandteile, z. B. in Blutwurst oder als Bindemittel. | selten | Q4 | ja | blut, blutplasma, blutmehl, schweineblut |
| 128 | – | Innereien | Offal (liver, kidney) | Zutat | Organe wie Leber oder Niere; z. B. in Leberwurst und Pastete. | gelegentlich | Q4 | ja | leber, niere, innereien, leberwurst, offal |
| 129 | – | Fischsauce | Fish sauce | Zutat | Würzsauce aus vergorenem Fisch; in vielen asiatischen Gerichten. | gelegentlich | Q6 | nein | fischsauce, fish sauce |
| 130 | – | Worcestersauce | Worcestershire sauce | Zutat | Würzsauce, enthält meist Sardellen und Essig. | gelegentlich | Q6 | ja | worcestersauce, worcestershire sauce |
| 131 | – | Austernsauce | Oyster sauce | Zutat | Würzsauce aus Austernextrakt. | gelegentlich | Q6 | nein | austernsauce, oyster sauce |
| 132 | – | Surimi (Fischpaste) | Surimi (fish paste) | Zutat | Fischpaste, z. B. in Krabbenstäbchen. | gelegentlich | Q6 | nein | surimi, fischpaste, krebsfleischimitat |
| 133 | – | Hausenblase | Isinglass | Hilfsstoff | Aus der Schwimmblase von Fischen; z. B. zum Klären von Wein und Bier. | selten | Q6 | ja | hausenblase, isinglass, fischblase |
| 134 | – | Fischrogen, Kaviar | Fish roe, caviar | Zutat | Eier von Fischen. | selten | Q4 | nein | fischrogen, kaviar, rogen, caviar |
| 135 | – | Krillöl | Krill oil | Zutat | Öl aus Krebstieren (Krill). | selten | Q6 | nein | krillöl, krill oil |
| 136 | – | Margarine | Margarine | Zutat | Streichfett aus Pflanzenölen; enthält teils Milchbestandteile. | häufig | Q6 | nein | margarine |
| 137 | – | Proteinhydrolysat | Protein hydrolysate | Zutat | Eiweiß, das in Bausteine gespalten wurde; kann aus Soja, Weizen, Milch oder Fleisch stammen. | gelegentlich | Q4 | ja | proteinhydrolysat, hydrolysiertes eiweiß, hydrolysiertes pflanzeneiweiß |
| 138 | – | Hefeextrakt | Yeast extract | Zutat | Extrakt aus Hefe; würzt herzhaft. | häufig | Q4 | nein | hefeextrakt, yeast extract |
| 139 | – | Raucharoma | Smoke flavouring | Aroma | Aroma aus Holzrauch. | gelegentlich | Q5 | nein | raucharoma, raucharoma, smoke flavouring |
| 140 | – | Rumaroma | Rum flavouring | Aroma | Aroma mit Rumgeschmack; kann Alkohol als Trägerstoff enthalten. | gelegentlich | Q5 | ja | rumaroma, rum-aroma, rum flavouring |
| 141 | – | Branntweinessig (Spritessig) | Spirit vinegar | Zutat | Essig aus Alkohol (Gärung). | gelegentlich | Q6 | nein | branntweinessig, spritessig, alkoholessig, spirit vinegar |
| 142 | – | Malzextrakt | Malt extract | Zutat | Extrakt aus gemälztem Getreide; enthält meist Gluten. | gelegentlich | Q6 | nein | malzextrakt, malt extract, gerstenmalz |

## 5 Offene Zweifel

- Quellen nicht live geprüft (siehe Abschnitt 1). Besonders prüfen: E171 (nicht mehr zugelassen), E1521, E181 (Einstufung als Farbstoff oder Hilfsstoff), E474, E425.
- Zeilen mit Quelle Q6 haben **keine Behördenquelle**; für sie muss beim Gegenlesen eine Quelle gefunden oder die Zeile gestrichen werden.
- Enzyme (Pepsin, Lipase, Trypsin) haben keine E-Nummer und werden in der Packung selten genannt; ob sie ins Lexikon sollen, ist offen.
- Häufigkeit ist geschätzt; für die Reihenfolge in ZK-7 wäre eine echte Zählung (z. B. aus den Prüfungen der Nutzer, nur lokal, nicht auswertbar) nicht möglich, die Reihenfolge ist daher eine Annahme.
- Passt jeder Eintrag zum Zweck der App (Ernährungsregeln)? Rein technische Stoffe ohne Herkunftsfrage (z. B. Gase, Mineralien, Süßstoffe) helfen bei „Was ist das?“, aber nicht bei der Eignung. Niels kann diese Gruppe für ZK-7 streichen; die Liste bleibt dann bei rund 30 Einträgen mit Herkunftsfrage (Spalte Gegenlesen = ja, plus tierische Zutaten).
