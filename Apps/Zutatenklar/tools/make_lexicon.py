import json, sys
# Regeln je Ernährung: ok, unclear, no, ok_strict_unclear (normal passt, streng fraglich), unclear_strict_no
OK, UN, NO, OS, US = "ok", "unclear", "no", "ok_strict_unclear", "unclear_strict_no"
E = []
def add(id, e, keys, de, en, origins, h, k, v, vg, wde, wen, ade="", aen="", group="additive"):
    E.append(dict(id=id, e=e, keys=keys, de=de, en=en, origins=origins, halal=h, kosher=k, vegetarian=v, vegan=vg,
                  why_de=wde, why_en=wen, ask_de=ade, ask_en=aen, group=group))

FAT_DE = "Wird aus Fettsäuren hergestellt. Die können aus Pflanzenfett oder aus tierischem Fett stammen, auch vom Schwein. Die Packung sagt es meist nicht."
FAT_EN = "Made from fatty acids, which can come from plant fat or animal fat, including pork. The pack usually does not say which."
def fat(id, e, keys, de, en):
    add(id, e, keys, de, en, ["plant", "animal_unspecified"], UN, UN, UN, UN, FAT_DE, FAT_EN,
        f"Stammt die Zutat „{de}“ ({e}) in Ihrem Produkt aus pflanzlichen oder aus tierischen Fetten, und wenn tierisch, von welchem Tier?",
        f"Is the ingredient “{en}” ({e}) in your product made from plant or animal fats, and if animal, from which animal?")

add("e120", "E120", ["karmin", "karminsäure", "echtes karmin", "cochenille", "carmine", "cochineal", "carminic acid"],
    "Karmin (Echtes Karmin)", "Carmine (cochineal)", ["insect"], US, NO, NO, NO,
    "Roter Farbstoff aus Schildläusen. Ob Insekten erlaubt sind, sehen die Rechtsschulen verschieden. Nicht vegetarisch.",
    "Red colour made from scale insects. Schools of thought differ on insects. Not vegetarian.")
add("e441", "", ["gelatine", "gelatin", "speisegelatine", "kollagen", "collagen", "kollagenhydrolysat"],
    "Gelatine", "Gelatine", ["pork", "beef", "fish"], UN, UN, NO, NO,
    "Meist aus Schwein oder Rind, seltener aus Fisch. Die Tierart steht oft nicht auf der Packung.",
    "Usually from pork or beef, sometimes fish. The animal is often not stated on the pack.",
    "Aus welchem Tier stammt die Gelatine in Ihrem Produkt, und ist sie halal oder koscher zertifiziert?",
    "Which animal is the gelatine in your product made from, and is it halal or kosher certified?")
fat("e470a", "E470a", ["natrium-, kalium- und calciumsalze von speisefettsäuren"], "Salze von Speisefettsäuren", "Salts of fatty acids")
fat("e470b", "E470b", ["magnesiumsalze von speisefettsäuren"], "Magnesiumsalze von Speisefettsäuren", "Magnesium salts of fatty acids")
fat("e471", "E471", ["mono- und diglyceride", "mono- und diglyceride von speisefettsäuren", "mono- and diglycerides", "mono and diglycerides"],
    "Mono- und Diglyceride von Speisefettsäuren", "Mono- and diglycerides of fatty acids")
fat("e472a", "E472a", ["essigsäureester", "essigsäureester von mono- und diglycerid"], "Essigsäureester von Mono- und Diglyceriden", "Acetic acid esters of mono- and diglycerides")
fat("e472b", "E472b", ["milchsäureester", "milchsäureester von mono- und diglycerid"], "Milchsäureester von Mono- und Diglyceriden", "Lactic acid esters of mono- and diglycerides")
fat("e472c", "E472c", ["citronensäureester", "zitronensäureester", "citronensäureester von mono- und diglycerid", "zitronensäureester von mono- und diglycerid"], "Citronensäureester von Mono- und Diglyceriden", "Citric acid esters of mono- and diglycerides")
fat("e472e", "E472e", ["mono- und diacetylweinsäureester", "diacetylweinsäureester", "datem"], "Mono- und Diacetylweinsäureester", "Mono- and diacetyl tartaric acid esters")
fat("e473", "E473", ["zuckerester von speisefettsäuren"], "Zuckerester von Speisefettsäuren", "Sucrose esters of fatty acids")
fat("e475", "E475", ["polyglycerinester von speisefettsäuren"], "Polyglycerinester von Speisefettsäuren", "Polyglycerol esters of fatty acids")
fat("e477", "E477", ["propylenglycolester"], "Propylenglycolester von Speisefettsäuren", "Propane-1,2-diol esters of fatty acids")
fat("e481", "E481", ["natriumstearoyl-2-lactylat", "natriumstearoyllactylat", "sodium stearoyl lactylate"], "Natriumstearoyl-2-lactylat", "Sodium stearoyl-2-lactylate")
fat("e482", "E482", ["calciumstearoyl-2-lactylat", "calcium stearoyl lactylate"], "Calciumstearoyl-2-lactylat", "Calcium stearoyl-2-lactylate")
fat("e491", "E491", ["sorbitanmonostearat", "sorbitan monostearate"], "Sorbitanmonostearat", "Sorbitan monostearate")
fat("e492", "E492", ["sorbitantristearat", "sorbitan tristearate"], "Sorbitantristearat", "Sorbitan tristearate")
fat("e570", "E570", ["stearinsäure", "fettsäuren", "stearic acid"], "Fettsäuren (Stearinsäure)", "Fatty acids (stearic acid)")
add("e476", "E476", ["polyglycerin-polyricinoleat", "pgpr"], "Polyglycerin-Polyricinoleat", "Polyglycerol polyricinoleate", ["plant"], OS, OS, OK, OS,
    "Meist aus Rizinusöl. Das Glycerin darin kann selten tierisch sein.", "Usually from castor oil. The glycerol in it can rarely be animal.")
add("e422", "E422", ["glycerin", "glycerol", "glyzerin"], "Glycerin", "Glycerol", ["plant", "animal_unspecified", "synthetic_or_mineral"], UN, UN, UN, UN,
    "Kann aus Pflanzenöl, aus tierischem Fett oder chemisch hergestellt sein.", "Can be made from plant oil, animal fat or synthetically.",
    "Woraus wird das Glycerin (E422) in Ihrem Produkt gewonnen?", "What is the glycerol (E422) in your product made from?")
add("e542", "E542", ["knochenphosphat", "speisknochenphosphat", "bone phosphate"], "Knochenphosphat", "Edible bone phosphate", ["animal_unspecified"], UN, UN, NO, NO,
    "Wird aus Tierknochen hergestellt.", "Made from animal bones.",
    "Von welchem Tier stammt das Knochenphosphat (E542)?", "Which animal is the bone phosphate (E542) from?")
add("e901", "E901", ["bienenwachs", "beeswax"], "Bienenwachs", "Beeswax", ["bee"], OK, OK, OK, NO,
    "Wachs von Bienen, oft als Überzug von Süßigkeiten. Nicht vegan.", "Wax made by bees, often a coating on sweets. Not vegan.", group="additive")
add("e904", "E904", ["schellack", "shellac"], "Schellack", "Shellac", ["insect"], OS, OS, OS, NO,
    "Harz, das Lackschildläuse ausscheiden; Überzug für Süßes und Obst. Die meisten Auslegungen erlauben es, strenge nicht.",
    "Resin secreted by lac insects, used to glaze sweets and fruit. Most interpretations allow it, strict ones do not.")
add("e913", "E913", ["lanolin", "wollfett"], "Lanolin (Wollfett)", "Lanolin (wool grease)", ["animal_unspecified"], OK, OS, OK, NO,
    "Fett aus Schafwolle, auch Ausgangsstoff für Vitamin D3. Das Tier wird dafür nicht geschlachtet.",
    "Grease from sheep's wool, also the source of vitamin D3. The animal is not slaughtered for it.")
add("e920", "E920", ["l-cystein", "cystein", "l-cysteine", "cysteine"], "L-Cystein", "L-cysteine", ["animal_unspecified", "synthetic_or_mineral", "microbial"], UN, UN, UN, UN,
    "Mehlbehandlungsmittel in Backwaren. Kann aus Federn oder Haaren, aber auch mikrobiell hergestellt sein.",
    "Flour treatment agent in baked goods. Can come from feathers or hair, or be made by microbes.",
    "Wie wird das L-Cystein (E920) in Ihrem Produkt hergestellt: aus Federn oder Haaren oder mikrobiell?",
    "How is the L-cysteine (E920) in your product made: from feathers or hair, or by fermentation?")
add("e966", "E966", ["lactit", "lactitol"], "Lactit", "Lactitol", ["dairy"], OK, OK, OK, NO,
    "Zuckeraustauschstoff aus Milchzucker. Nicht vegan.", "Sweetener made from milk sugar. Not vegan.")
add("e1105", "E1105", ["lysozym", "lysozyme"], "Lysozym", "Lysozyme", ["egg"], OK, OK, OK, NO,
    "Konservierungsstoff aus Hühnereiweiß, oft in Käse. Nicht vegan.", "Preservative from hen's egg white, often in cheese. Not vegan.")
add("e1510", "E1510", ["ethanol", "alkohol", "alcohol", "trinkalkohol", "weingeist"], "Alkohol (Ethanol)", "Alcohol (ethanol)", ["alcohol"], NO, OK, OK, OK,
    "Alkohol als Zutat. Für die meisten, die halal essen, ausgeschlossen.", "Alcohol as an ingredient. Ruled out for most people who eat halal.")
add("e627", "E627", ["dinatriumguanylat", "guanylat", "disodium guanylate"], "Dinatriumguanylat", "Disodium guanylate", ["microbial", "fish", "animal_unspecified"], OS, OS, UN, UN,
    "Geschmacksverstärker. Meist aus Hefe, kann aber aus Fisch oder Fleisch stammen.", "Flavour enhancer. Usually from yeast, but can come from fish or meat.",
    "Stammt das Dinatriumguanylat (E627) aus Hefe oder aus Fisch oder Fleisch?", "Is the disodium guanylate (E627) made from yeast, or from fish or meat?")
add("e631", "E631", ["dinatriuminosinat", "inosinat", "disodium inosinate"], "Dinatriuminosinat", "Disodium inosinate", ["microbial", "fish", "animal_unspecified"], OS, OS, UN, UN,
    "Geschmacksverstärker. Oft aus Fleisch oder Fisch, manchmal aus Stärke vergoren.", "Flavour enhancer. Often from meat or fish, sometimes fermented from starch.",
    "Stammt das Dinatriuminosinat (E631) aus Fleisch, Fisch oder pflanzlicher Fermentation?", "Is the disodium inosinate (E631) made from meat, fish or plant fermentation?")
add("e635", "E635", ["dinatrium-5'-ribonukleotid", "ribonukleotide", "ribonucleotides"], "Dinatrium-5'-ribonukleotid", "Disodium 5'-ribonucleotides", ["microbial", "fish", "animal_unspecified"], OS, OS, UN, UN,
    "Mischung aus E627 und E631, Herkunft wie bei diesen.", "A mix of E627 and E631, same possible sources.")
add("e322", "E322", ["lecithin", "lecithine", "lezithin", "sojalecithin", "sonnenblumenlecithin"], "Lecithin", "Lecithin", ["plant", "egg"], OK, OK, OK, OS,
    "Meist aus Soja oder Sonnenblumen, selten aus Ei.", "Usually from soy or sunflower, rarely from egg.")
add("e160a", "E160a", ["beta-carotin", "carotin", "beta-carotene"], "Beta-Carotin", "Beta-carotene", ["plant", "synthetic_or_mineral"], OK, OK, OK, OS,
    "Gelber Farbstoff. Als Pulver manchmal mit Gelatine als Träger.", "Yellow colour. As a powder sometimes carried in gelatine.")
add("vitd3", "", ["vitamin d3", "cholecalciferol", "cholecalciferol (vitamin d3)"], "Vitamin D3", "Vitamin D3", ["animal_unspecified", "plant"], OK, OS, OK, UN,
    "Meist aus Schafwolle (Lanolin) gewonnen, selten aus Flechten.", "Mostly made from sheep's wool (lanolin), rarely from lichen.",
    "Woraus wird das Vitamin D3 in Ihrem Produkt gewonnen?", "What is the vitamin D3 in your product made from?")
add("aroma", "", ["aroma", "aromen", "natürliches aroma", "natürliche aromen", "aromaextrakt", "flavouring", "flavourings", "flavoring", "natural flavouring", "natural flavour", "butteraroma", "aromi", "aromes", "aromas", "aromaty"],
    "Aroma", "Flavouring", ["plant", "animal_unspecified", "alcohol", "microbial"], OS, OS, OS, OS,
    "Aromen werden oft in Alkohol gelöst, und die Herkunft steht nicht drauf. Meist pflanzlich oder hergestellt.",
    "Flavourings are often dissolved in alcohol, and the source is not stated. Usually plant-based or produced.",
    "Enthält das Aroma in Ihrem Produkt Alkohol als Trägerstoff oder Bestandteile tierischer Herkunft?",
    "Does the flavouring in your product contain alcohol as a carrier, or anything of animal origin?", group="ingredient")
add("rennet", "", ["lab", "kälberlab", "tierisches lab", "rennet", "animal rennet"], "Lab (Kälberlab)", "Rennet", ["animal_unspecified"], UN, UN, NO, NO,
    "Lab zum Dicklegen von Käse stammt ohne Zusatz meist aus dem Kälbermagen.", "Rennet without a qualifier usually comes from calves' stomachs.",
    "Verwenden Sie tierisches Lab oder mikrobielles Lab, und wenn tierisch, von halal oder koscher geschlachteten Tieren?",
    "Do you use animal or microbial rennet, and if animal, from halal or kosher slaughtered animals?", group="ingredient")
add("microrennet", "", ["mikrobielles lab", "labaustauschstoff", "labersatz", "microbial rennet", "vegetarian rennet"], "Mikrobielles Lab", "Microbial rennet", ["microbial"], OK, OK, OK, OK,
    "Lab aus Mikroorganismen statt aus dem Kälbermagen.", "Rennet made by microorganisms instead of from calves.", group="ingredient")
add("cheese", "", ["käse", "hartkäse", "parmesan", "parmigiano", "grana padano", "pecorino", "emmentaler", "gouda", "schafskäse", "ziegenkäse", "feta", "mozzarella", "cheddar", "cheese"], "Käse", "Cheese", ["dairy"], UN, UN, UN, NO,
    "Käse wird oft mit tierischem Lab hergestellt; welches Lab, steht selten auf der Packung.", "Cheese is often made with animal rennet; which one is rarely stated.",
    "Wird der Käse in Ihrem Produkt mit tierischem oder mikrobiellem Lab hergestellt?", "Is the cheese in your product made with animal or microbial rennet?", group="ingredient")
DAIRY_DE, DAIRY_EN = "Milchprodukt. Nicht vegan. Für koscher: gilt als milchig.", "Dairy. Not vegan. For kosher: counts as dairy (milchig)."
add("dairy", "", ["milch", "vollmilch", "magermilch", "milchpulver", "vollmilchpulver", "magermilchpulver", "butter", "butterreinfett", "sahne", "rahm", "joghurt", "quark", "molke", "molkenpulver", "molkenerzeugnis", "süßmolkenpulver", "milchzucker", "laktose", "lactose", "kasein", "casein", "milcheiweiß", "milchprotein", "buttermilch", "kondensmilch", "sauerrahm", "schmand", "crème fraîche", "kefir", "milk", "whole milk powder", "skimmed milk powder", "cream", "whey", "yoghurt", "milk protein"],
    "Milch und Milchprodukte", "Milk and dairy", ["dairy"], OK, OK, OK, NO, DAIRY_DE, DAIRY_EN, group="ingredient")
add("plantmilk", "", ["kokosmilch", "mandelmilch", "hafermilch", "sojamilch", "kakaobutter", "erdnussbutter", "sheabutter", "kokosnussmilch", "coconut milk", "cocoa butter", "peanut butter", "milchsäure", "milchsäurebakterien", "lactic acid", "fleischtomate", "fleischtomaten", "honigmelone", "eisbergsalat", "eistee"],
    "Klingt tierisch, ist pflanzlich", "Sounds animal-based, is plant-based", ["plant", "microbial"], OK, OK, OK, OK,
    "Der Name klingt nach Milch, Fleisch oder Honig, die Zutat ist aber pflanzlich oder vergoren (z. B. Kakaobutter, Kokosmilch, Milchsäure E270).",
    "The name sounds like dairy, meat or honey, but the ingredient is plant-based or fermented (e.g. cocoa butter, coconut milk, lactic acid E270).", group="ingredient")
add("egg", "", ["ei", "eier", "hühnerei", "hühnereier", "vollei", "volleipulver", "eigelb", "eigelbpulver", "eiklar", "eiklarpulver", "hühnereiweiß", "egg", "eggs", "egg yolk", "egg white"],
    "Ei", "Egg", ["egg"], OK, OK, OK, NO, "Vom Huhn. Vegetarisch, aber nicht vegan.", "From hens. Vegetarian, but not vegan.", group="ingredient")
add("honey", "", ["honig", "honey", "blütenhonig", "propolis", "gelée royale"], "Honig", "Honey", ["bee"], OK, OK, OK, NO,
    "Von Bienen. Für die meisten Veganer ausgeschlossen.", "Made by bees. Ruled out by most vegans.", group="ingredient")
PORK_DE, PORK_EN = "Vom Schwein.", "From pork."
add("pork", "", ["schwein", "schweinefleisch", "schweinegelatine", "schweinefett", "schmalz", "schweineschmalz", "speck", "bauchspeck", "schinken", "lachsschinken", "schweinespeck", "schwarte", "pork", "bacon", "ham", "lard", "pork gelatine", "pork gelatin"],
    "Schwein", "Pork", ["pork"], NO, NO, NO, NO, PORK_DE, PORK_EN, group="ingredient")
add("beef", "", ["rind", "rindfleisch", "rindergelatine", "rindertalg", "talg", "rinderfett", "kalb", "kalbfleisch", "beef", "tallow", "veal", "beef gelatine"],
    "Rind", "Beef", ["beef"], UN, UN, NO, NO,
    "Rind ist erlaubt, wenn richtig geschlachtet. Ob das so ist, steht nicht auf der Zutatenliste.",
    "Beef is allowed if properly slaughtered. Whether it was is not on the ingredient list.",
    "Stammt das Rindfleisch aus halal oder koscher zertifizierter Schlachtung?", "Is the beef from halal or kosher certified slaughter?", group="ingredient")
add("poultry", "", ["huhn", "hähnchen", "hähnchenfleisch", "hühnerfleisch", "hühnerfett", "pute", "putenfleisch", "putenschinken", "truthahnschinken", "geflügelschinken", "putenspeck", "truthahn", "geflügel", "geflügelfleisch", "ente", "chicken", "turkey", "poultry", "duck"],
    "Geflügel", "Poultry", ["poultry"], UN, UN, NO, NO,
    "Geflügel ist erlaubt, wenn richtig geschlachtet. Ob das so ist, steht nicht auf der Zutatenliste.",
    "Poultry is allowed if properly slaughtered. Whether it was is not on the ingredient list.",
    "Stammt das Geflügel aus halal oder koscher zertifizierter Schlachtung?", "Is the poultry from halal or kosher certified slaughter?", group="ingredient")
add("meat", "", ["lamm", "lammfleisch", "hammel", "schaffleisch", "ziegenfleisch", "wildfleisch", "fleisch", "fleischextrakt", "fleischbrühe", "tierisches fett", "tierische fette", "lamb", "mutton", "goat", "meat", "meat extract", "animal fat"],
    "Fleisch oder tierisches Fett", "Meat or animal fat", ["other_meat", "animal_unspecified"], UN, UN, NO, NO,
    "Tierisch. Tierart oder Schlachtung stehen nicht immer dabei.", "Animal. The species or slaughter is not always stated.",
    "Von welchem Tier stammt die Zutat, und ist die Schlachtung halal oder koscher zertifiziert?", "Which animal is this from, and is the slaughter halal or kosher certified?", group="ingredient")
add("fish", "", ["fisch", "fischgelatine", "fischöl", "lachs", "thunfisch", "sardellen", "sardelle", "kabeljau", "hering", "makrele", "fish", "fish oil", "salmon", "tuna", "anchovy", "anchovies", "cod"],
    "Fisch", "Fish", ["fish"], OK, UN, NO, NO,
    "Fisch passt nach allen Auslegungen zu halal. Für koscher braucht der Fisch Flossen und Schuppen; die Art steht nicht immer dabei.",
    "Fish fits halal under all interpretations. For kosher the fish needs fins and scales; the species is not always stated.",
    "Welche Fischart ist in Ihrem Produkt enthalten?", "Which species of fish is in your product?", group="ingredient")
add("shellfish", "", ["garnelen", "garnele", "krabben", "shrimps", "scampi", "muscheln", "miesmuscheln", "tintenfisch", "kalmar", "krebs", "hummer", "austern", "shrimp", "prawn", "prawns", "mussels", "squid", "crab", "lobster", "oyster"],
    "Meeresfrüchte", "Shellfish and seafood", ["shellfish"], OS, NO, NO, NO,
    "Für koscher ausgeschlossen. Halal nach den meisten Auslegungen, nach hanafitischer nicht.",
    "Not kosher. Halal for most schools, not for the Hanafi school.", group="ingredient")
add("wine", "", ["wein", "rotwein", "weißwein", "sekt", "sherry", "portwein", "marsala", "weinbrand", "cognac", "brandy", "wine", "red wine", "white wine", "port"],
    "Wein und Weinbrand", "Wine and brandy", ["alcohol"], NO, UN, OK, OS,
    "Alkohol aus Trauben. Für halal ausgeschlossen; für koscher braucht Wein eine Aufsicht. Wein wird manchmal mit tierischen Stoffen geklärt.",
    "Alcohol made from grapes. Not halal; for kosher wine needs supervision. Wine is sometimes fined with animal products.",
    "Ist der Wein in Ihrem Produkt koscher zertifiziert, und wird er mit tierischen Stoffen geklärt?", "Is the wine in your product kosher certified, and is it fined with animal products?", group="ingredient")
add("spirits", "", ["rum", "likör", "bier", "whisky", "whiskey", "wodka", "kirschwasser", "obstbrand", "gin", "amaretto", "eierlikör", "liqueur", "beer", "vodka"],
    "Bier und Spirituosen", "Beer and spirits", ["alcohol"], NO, OS, OK, OS,
    "Alkohol als Zutat. Für halal ausgeschlossen.", "Alcohol as an ingredient. Not halal.", group="ingredient")
add("grape", "", ["traubensaft", "traubensaftkonzentrat", "traubenmost", "grape juice", "grape juice concentrate"], "Traubensaft", "Grape juice", ["plant"], OK, UN, OK, OK,
    "Pflanzlich. Für koscher brauchen Traubenerzeugnisse eine Aufsicht.", "Plant-based. For kosher, grape products need supervision.", group="ingredient")
add("winevinegar", "", ["weinessig", "weingeistessig", "rotweinessig", "weißweinessig", "balsamico", "aceto balsamico", "balsamessig", "wine vinegar", "balsamic vinegar"],
    "Weinessig", "Wine vinegar", ["plant"], OS, UN, OK, OK,
    "Essig ist kein Alkohol mehr; die meisten Auslegungen erlauben ihn. Für koscher braucht er als Traubenerzeugnis eine Aufsicht.",
    "Vinegar is no longer alcohol; most interpretations allow it. For kosher, as a grape product, it needs supervision.", group="ingredient")
add("insectprotein", "", ["insektenmehl", "mehlwurm", "grille", "heuschrecke", "insect flour", "cricket"], "Insekten", "Insects", ["insect"], US, NO, NO, NO,
    "Zutat aus Insekten. Ob erlaubt, sehen die Rechtsschulen verschieden; Heuschrecken gelten meist als erlaubt.",
    "Made from insects. Schools differ; locusts are usually allowed.", group="ingredient")
# Unbedenkliche, häufige E-Nummern (für das Lexikon)
def safe(id, e, keys, de, en, wde, wen, origins=["plant"]):
    add(id, e, keys, de, en, origins, OK, OK, OK, OK, wde, wen)
safe("e100", "E100", ["kurkumin", "curcumin"], "Kurkumin", "Curcumin", "Gelber Farbstoff aus der Gelbwurz.", "Yellow colour from turmeric.")
safe("e150a", "E150a", ["zuckerkulör", "einfache zuckerkulör", "caramel colour"], "Zuckerkulör", "Plain caramel", "Brauner Farbstoff aus erhitztem Zucker.", "Brown colour made from heated sugar.")
safe("e150d", "E150d", ["ammoniumsulfit-zuckerkulör"], "Ammoniumsulfit-Zuckerkulör", "Sulphite ammonia caramel", "Brauner Farbstoff aus Zucker, z. B. in Cola.", "Brown colour from sugar, e.g. in cola.")
safe("e160c", "E160c", ["paprikaextrakt", "capsanthin", "paprika extract"], "Paprikaextrakt", "Paprika extract", "Roter Farbstoff aus Paprika.", "Red colour from peppers.")
safe("e162", "E162", ["rote bete rot", "betanin", "beetroot red"], "Rote-Bete-Rot", "Beetroot red", "Roter Farbstoff aus Roter Bete, pflanzliche Alternative zu Karmin.", "Red colour from beetroot, a plant alternative to carmine.")
safe("e163", "E163", ["anthocyane", "anthocyanins"], "Anthocyane", "Anthocyanins", "Farbstoff aus Beeren, Trauben oder Rotkohl. Aus Traubenschalen kann er für koscher eine Aufsicht brauchen.", "Colour from berries, grapes or red cabbage. From grape skins it may need kosher supervision.")
safe("e170", "E170", ["calciumcarbonat", "calcium carbonate"], "Calciumcarbonat", "Calcium carbonate", "Kalk, mineralisch.", "Chalk, mineral.", ["synthetic_or_mineral"])
safe("e200", "E200", ["sorbinsäure", "sorbic acid"], "Sorbinsäure", "Sorbic acid", "Konservierungsstoff, chemisch hergestellt.", "Preservative, made synthetically.", ["synthetic_or_mineral"])
safe("e202", "E202", ["kaliumsorbat", "potassium sorbate"], "Kaliumsorbat", "Potassium sorbate", "Konservierungsstoff, chemisch hergestellt.", "Preservative, made synthetically.", ["synthetic_or_mineral"])
safe("e211", "E211", ["natriumbenzoat", "sodium benzoate"], "Natriumbenzoat", "Sodium benzoate", "Konservierungsstoff, chemisch hergestellt.", "Preservative, made synthetically.", ["synthetic_or_mineral"])
safe("e250", "E250", ["natriumnitrit", "nitritpökelsalz", "sodium nitrite"], "Natriumnitrit", "Sodium nitrite", "Pökelsalz für Wurst. Der Stoff selbst ist mineralisch; auf die Wurst kommt es an.", "Curing salt for sausages. The substance is mineral; what matters is the meat.", ["synthetic_or_mineral"])
safe("e270", "E270", ["milchsäure", "lactic acid"], "Milchsäure", "Lactic acid", "Wird durch Gärung aus Zucker gewonnen, nicht aus Milch.", "Made by fermenting sugar, not from milk.", ["microbial"])
safe("e290", "E290", ["kohlendioxid", "kohlensäure", "carbon dioxide"], "Kohlendioxid", "Carbon dioxide", "Kohlensäure, mineralisch.", "Carbon dioxide, mineral.", ["synthetic_or_mineral"])
safe("e300", "E300", ["ascorbinsäure", "vitamin c", "ascorbic acid"], "Ascorbinsäure (Vitamin C)", "Ascorbic acid (vitamin C)", "Vitamin C, meist durch Gärung hergestellt.", "Vitamin C, mostly made by fermentation.", ["microbial"])
safe("e306", "E306", ["tocopherol", "tocopherole", "vitamin e", "tocopherols"], "Tocopherole (Vitamin E)", "Tocopherols (vitamin E)", "Vitamin E aus Pflanzenölen.", "Vitamin E from plant oils.")
safe("e330", "E330", ["citronensäure", "zitronensäure", "citric acid"], "Citronensäure", "Citric acid", "Säuerungsmittel, durch Gärung hergestellt.", "Acidity regulator, made by fermentation.", ["microbial"])
safe("e331", "E331", ["natriumcitrat", "natriumcitrate", "sodium citrate"], "Natriumcitrate", "Sodium citrates", "Salze der Citronensäure.", "Salts of citric acid.", ["synthetic_or_mineral"])
safe("e406", "E406", ["agar-agar", "agar"], "Agar-Agar", "Agar", "Geliermittel aus Algen, pflanzliche Alternative zu Gelatine.", "Gelling agent from seaweed, a plant alternative to gelatine.")
safe("e407", "E407", ["carrageen", "carrageenan"], "Carrageen", "Carrageenan", "Verdickungsmittel aus Rotalgen.", "Thickener from red seaweed.")
safe("e410", "E410", ["johannisbrotkernmehl", "locust bean gum", "carob gum"], "Johannisbrotkernmehl", "Locust bean gum", "Verdickungsmittel aus Samen des Johannisbrotbaums.", "Thickener from carob seeds.")
safe("e412", "E412", ["guarkernmehl", "guar gum"], "Guarkernmehl", "Guar gum", "Verdickungsmittel aus der Guarbohne.", "Thickener from guar beans.")
safe("e414", "E414", ["gummi arabicum", "akaziengummi", "gum arabic", "acacia gum"], "Gummi arabicum", "Gum arabic", "Pflanzensaft der Akazie.", "Sap of the acacia tree.")
safe("e415", "E415", ["xanthan", "xanthan gum"], "Xanthan", "Xanthan gum", "Verdickungsmittel, durch Bakterien aus Zucker gewonnen.", "Thickener made by bacteria from sugar.", ["microbial"])
safe("e440", "E440", ["pektin", "pektine", "pectin"], "Pektin", "Pectin", "Geliermittel aus Äpfeln oder Zitrusschalen.", "Gelling agent from apples or citrus peel.")
safe("e450", "E450", ["diphosphate", "diphosphates"], "Diphosphate", "Diphosphates", "Backtriebmittel, mineralisch.", "Raising agent, mineral.", ["synthetic_or_mineral"])
safe("e500", "E500", ["natriumcarbonate", "natron", "natriumhydrogencarbonat", "sodium carbonates", "baking soda"], "Natriumcarbonate (Natron)", "Sodium carbonates", "Backtriebmittel, mineralisch.", "Raising agent, mineral.", ["synthetic_or_mineral"])
safe("e621", "E621", ["mononatriumglutamat", "glutamat", "monosodium glutamate"], "Mononatriumglutamat", "Monosodium glutamate", "Geschmacksverstärker, durch Gärung aus Zucker oder Stärke hergestellt.", "Flavour enhancer, made by fermenting sugar or starch.", ["microbial"])
safe("e950", "E950", ["acesulfam k", "acesulfam-k", "acesulfame k"], "Acesulfam-K", "Acesulfame K", "Süßstoff, chemisch hergestellt.", "Sweetener, made synthetically.", ["synthetic_or_mineral"])
safe("e951", "E951", ["aspartam", "aspartame"], "Aspartam", "Aspartame", "Süßstoff, chemisch hergestellt.", "Sweetener, made synthetically.", ["synthetic_or_mineral"])
safe("e955", "E955", ["sucralose"], "Sucralose", "Sucralose", "Süßstoff, chemisch hergestellt.", "Sweetener, made synthetically.", ["synthetic_or_mineral"])
safe("e960", "E960", ["steviolglycoside", "stevia", "steviol glycosides"], "Steviolglycoside", "Steviol glycosides", "Süßstoff aus der Stevia-Pflanze.", "Sweetener from the stevia plant.")
safe("e965", "E965", ["maltit", "maltitol"], "Maltit", "Maltitol", "Zuckeraustauschstoff aus Stärke.", "Sugar substitute made from starch.")
safe("e1442", "E1442", ["hydroxypropyliertes distärkephosphat", "modifizierte stärke", "modified starch"], "Modifizierte Stärke", "Modified starch", "Aus Mais-, Kartoffel- oder Weizenstärke.", "From maize, potato or wheat starch.")

# Runde 2: häufige Zutaten, die sonst nur als KI-Vermutung erscheinen würden
add("vanillaextract", "", ["vanilleextrakt", "bourbon-vanilleextrakt", "vanilla extract"], "Vanilleextrakt", "Vanilla extract", ["plant", "alcohol"], OS, OK, OK, OK,
    "Wird meist mit Alkohol ausgezogen; im fertigen Produkt bleibt wenig davon. Die Auslegungen unterscheiden sich.",
    "Usually extracted with alcohol; little remains in the finished product. Interpretations differ.",
    "Enthält der Vanilleextrakt in Ihrem Produkt Alkohol?", "Does the vanilla extract in your product contain alcohol?", group="ingredient")
add("soysauce", "", ["sojasauce", "sojasoße", "soja sauce", "soy sauce", "shoyu"], "Sojasauce", "Soy sauce", ["plant", "microbial"], OS, OS, OK, OK,
    "Gebraut aus Soja und Weizen; beim Gären entsteht etwas Alkohol, manchmal wird Alkohol zugesetzt.",
    "Brewed from soy and wheat; fermentation creates some alcohol, and alcohol is sometimes added.",
    "Wird der Sojasauce in Ihrem Produkt Alkohol zugesetzt?", "Is alcohol added to the soy sauce in your product?", group="ingredient")
add("mirin", "", ["mirin", "reiswein", "sake", "rice wine"], "Reiswein (Mirin, Sake)", "Rice wine (mirin, sake)", ["alcohol"], NO, OS, OK, OK,
    "Alkohol aus Reis. Für halal ausgeschlossen.", "Alcohol made from rice. Not halal.", group="ingredient")
add("e334", "E334", ["weinsäure", "l-weinsäure", "tartaric acid"], "Weinsäure", "Tartaric acid", ["plant"], OK, OS, OK, OK,
    "Säuerungsmittel, meist aus Rückständen der Weinherstellung. Kein Alkohol; für koscher kann die Herkunft aus Wein zählen.",
    "Acidity regulator, mostly from wine-making residues. No alcohol; for kosher the wine origin can matter.")
add("e336", "E336", ["kaliumtartrat", "weinstein", "cream of tartar", "potassium tartrate"], "Kaliumtartrate (Weinstein)", "Potassium tartrates (cream of tartar)", ["plant"], OK, OS, OK, OK,
    "Backtriebmittel aus Weinstein, einem Rückstand der Weinherstellung.", "Raising agent from cream of tartar, a wine-making residue.")
safe("e101", "E101", ["riboflavin", "lactoflavin"], "Riboflavin (Vitamin B2)", "Riboflavin (vitamin B2)", "Gelber Farbstoff, meist durch Gärung hergestellt.", "Yellow colour, mostly made by fermentation.", ["microbial"])
safe("e160b", "E160b", ["annatto", "bixin", "norbixin"], "Annatto", "Annatto", "Orangeroter Farbstoff aus Samen des Annattostrauchs.", "Orange-red colour from annatto seeds.")
safe("e172", "E172", ["eisenoxide", "eisenhydroxide", "iron oxides"], "Eisenoxide", "Iron oxides", "Mineralische Farbstoffe.", "Mineral colours.", ["synthetic_or_mineral"])
safe("e903", "E903", ["carnaubawachs", "carnauba wax"], "Carnaubawachs", "Carnauba wax", "Pflanzliches Wachs von Palmblättern, Überzug für Süßes.", "Plant wax from palm leaves, a glaze for sweets.")
safe("e1520", "E1520", ["propylenglykol", "propylene glycol"], "Propylenglykol", "Propylene glycol", "Trägerstoff für Aromen, chemisch hergestellt.", "Carrier for flavourings, made synthetically.", ["synthetic_or_mineral"])
add("e1518", "E1518", ["glycerintriacetat", "triacetin"], "Glycerintriacetat", "Triacetin", ["plant", "animal_unspecified", "synthetic_or_mineral"], OS, OS, OS, OS,
    "Trägerstoff aus Glycerin und Essigsäure; das Glycerin kann selten tierisch sein.", "Carrier made from glycerol and acetic acid; the glycerol can rarely be animal.")
add("e640", "E640", ["glycin", "glycine"], "Glycin", "Glycine", ["synthetic_or_mineral", "animal_unspecified"], OK, OS, OS, OS,
    "Geschmacksverstärker, heute meist chemisch hergestellt, früher aus Gelatine.", "Flavour enhancer, today mostly made synthetically, formerly from gelatine.")

# Prüfung
for x in E:
    for kk in x["keys"]:
        assert kk == kk.lower(), kk
ids = [x["id"] for x in E]; assert len(ids) == len(set(ids))
json.dump({"version": "2026-11", "valid_until": "2027-11", "entries": E}, open(sys.argv[1], "w"), ensure_ascii=False, indent=1)
print(len(E), "Einträge")
