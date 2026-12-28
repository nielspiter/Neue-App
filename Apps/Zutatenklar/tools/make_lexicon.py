"""Baut Resources/Lexicon.json. Aufruf in Apps/Zutatenklar: python3 tools/make_lexicon.py Resources
Schreibt auch die übersetzten Namen der zweiten Runde (tools/zusatzstoffe.py) in Resources/lexicon.<sprache>.json."""
import json, os, sys
from zusatzstoffe import entries as second_round
import alltag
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

add("e120", "E120", ["karmin", "karminsäure", "echtes karmin", "cochenille", "carmine", "cochineal", "carminic acid", "koszenil", "cochonilha", "cocciniglia", "cochinilla", "acide carminique", "ácido carmínico", "acido carminico", "karmijnzuur", "natural red 4"],
    "Karmin (Echtes Karmin)", "Carmine (cochineal)", ["insect"], US, NO, NO, NO,
    "Roter Farbstoff aus Schildläusen. Ob Insekten erlaubt sind, sehen die Rechtsschulen verschieden. Nicht vegetarisch.",
    "Red colour made from scale insects. Schools of thought differ on insects. Not vegetarian.")
add("e441", "", ["gelatine", "gelatin", "speisegelatine", "kollagen", "collagen", "kollagenhydrolysat"],
    "Gelatine", "Gelatine", ["pork", "beef", "fish"], UN, UN, NO, NO,
    "Meist aus Schwein oder Rind, seltener aus Fisch. Die Tierart steht oft nicht auf der Packung.",
    "Usually from pork or beef, sometimes fish. The animal is often not stated on the pack.",
    "Aus welchem Tier stammt die Gelatine in Ihrem Produkt?",
    "Which animal is the gelatine in your product made from?")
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
add("e904", "E904", ["schellack", "shellac"], "Schellack", "Shellac", ["insect"], US, OS, US, NO,
    # „Unklar“ statt Entwarnung (Inhaber; SOLL.md, Sperrfehler 2). Koscher bleibt üblich erlaubt (STAR-K, Rav Moshe Feinstein 1965).
    "Harz, das Lackschildläuse ausscheiden; Überzug für Süßes und Obst. Die Auslegungen unterscheiden sich.",
    "Resin secreted by lac insects, used to glaze sweets and fruit. Interpretations differ.")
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
add("e627", "E627", ["dinatriumguanylat", "guanylat", "disodium guanylate"], "Dinatriumguanylat", "Disodium guanylate", ["microbial", "fish", "animal_unspecified"], UN, UN, UN, UN,
    "Geschmacksverstärker. Meist aus Hefe, kann aber aus Fisch oder Fleisch stammen.", "Flavour enhancer. Usually from yeast, but can come from fish or meat.",
    "Stammt das Dinatriumguanylat (E627) aus Hefe oder aus Fisch oder Fleisch?", "Is the disodium guanylate (E627) made from yeast, or from fish or meat?")
add("e631", "E631", ["dinatriuminosinat", "inosinat", "disodium inosinate"], "Dinatriuminosinat", "Disodium inosinate", ["microbial", "fish", "animal_unspecified"], UN, UN, UN, UN,
    "Geschmacksverstärker. Oft aus Fleisch oder Fisch, manchmal aus Stärke vergoren.", "Flavour enhancer. Often from meat or fish, sometimes fermented from starch.",
    "Stammt das Dinatriuminosinat (E631) aus Fleisch, Fisch oder pflanzlicher Fermentation?", "Is the disodium inosinate (E631) made from meat, fish or plant fermentation?")
add("e635", "E635", ["dinatrium-5'-ribonukleotid", "ribonukleotide", "ribonucleotides"], "Dinatrium-5'-ribonukleotid", "Disodium 5'-ribonucleotides", ["microbial", "fish", "animal_unspecified"], UN, UN, UN, UN,
    "Mischung aus E627 und E631, Herkunft wie bei diesen.", "A mix of E627 and E631, same possible sources.",
    "Stammt das E635 in Ihrem Produkt aus Fleisch, Fisch oder pflanzlicher Fermentation?", "Is the E635 in your product made from meat, fish or plant fermentation?")
add("e322", "E322", ["lecithin", "lecithine", "lezithin", "sojalecithin", "sonnenblumenlecithin"], "Lecithin", "Lecithin", ["plant", "egg"], OK, OK, OK, OS,
    "Meist aus Soja oder Sonnenblumen, selten aus Ei.", "Usually from soy or sunflower, rarely from egg.")
add("e160a", "E160a", ["beta-carotin", "carotin", "beta-carotene"], "Beta-Carotin", "Beta-carotene", ["plant", "synthetic_or_mineral"], OK, OK, OK, OS,
    "Gelber Farbstoff. Als Pulver manchmal mit Gelatine als Träger.", "Yellow colour. As a powder sometimes carried in gelatine.")
add("vitd3", "", ["vitamin d3", "cholecalciferol", "cholecalciferol (vitamin d3)"], "Vitamin D3", "Vitamin D3", ["animal_unspecified", "plant"], OK, OS, OK, UN,
    "Meist aus Schafwolle (Lanolin) gewonnen, selten aus Flechten.", "Mostly made from sheep's wool (lanolin), rarely from lichen.",
    "Woraus wird das Vitamin D3 in Ihrem Produkt gewonnen?", "What is the vitamin D3 in your product made from?")
add("aroma", "", ["aroma", "aromen", "natürliches aroma", "natürliche aromen", "aromaextrakt", "flavouring", "flavourings", "flavoring", "natural flavouring", "natural flavour", "aromi", "aromes", "aromas", "aromaty"],
    "Aroma", "Flavouring", ["plant", "animal_unspecified", "alcohol", "microbial"], OS, OS, OS, OS,
    "Aromen werden oft in Alkohol gelöst, und die Herkunft steht nicht drauf. Meist pflanzlich oder hergestellt.",
    "Flavourings are often dissolved in alcohol, and the source is not stated. Usually plant-based or produced.",
    "Enthält das Aroma in Ihrem Produkt Alkohol als Trägerstoff oder Bestandteile tierischer Herkunft?",
    "Does the flavouring in your product contain alcohol as a carrier, or anything of animal origin?", group="ingredient")
add("rennet", "", ["lab", "kälberlab", "tierisches lab", "rennet", "animal rennet"], "Lab (Kälberlab)", "Rennet", ["animal_unspecified"], UN, UN, NO, NO,
    "Lab zum Dicklegen von Käse stammt ohne Zusatz meist aus dem Kälbermagen.", "Rennet without a qualifier usually comes from calves' stomachs.",
    "Verwenden Sie tierisches Lab oder mikrobielles Lab, und wenn tierisch, von halal oder koscher geschlachteten Tieren?",
    "Do you use animal or microbial rennet, and if animal, from halal or kosher slaughtered animals?", group="ingredient")
add("microrennet", "", ["mikrobielles lab", "labaustauschstoff", "lab-austauschstoff", "labersatz", "microbial rennet", "vegetarian rennet"], "Mikrobielles Lab", "Microbial rennet", ["microbial"], OK, OK, OK, OK,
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
add("insectprotein", "", ["insektenmehl", "mehlwurm", "mehlwürmer", "hausgrille", "grillenmehl", "grillenpulver", "heuschrecke", "insect flour", "cricket flour", "cricket powder", "acheta domesticus"], "Insekten", "Insects", ["insect"], US, NO, NO, NO,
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
add("vanillaextract", "", ["vanilleextrakt", "bourbon-vanilleextrakt", "vanilla extract"], "Vanilleextrakt", "Vanilla extract", ["plant", "alcohol"], US, OK, OK, OK,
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
add("e1518", "E1518", ["glycerintriacetat", "triacetin"], "Glycerintriacetat", "Triacetin", ["plant", "animal_unspecified", "synthetic_or_mineral"], UN, UN, UN, UN,
    "Trägerstoff aus Glycerin und Essigsäure; das Glycerin kann selten tierisch sein.", "Carrier made from glycerol and acetic acid; the glycerol can rarely be animal.")
add("e640", "E640", ["glycin", "glycine"], "Glycin", "Glycine", ["synthetic_or_mineral", "animal_unspecified"], OK, OS, OS, OS,
    "Geschmacksverstärker, heute meist chemisch hergestellt, früher aus Gelatine.", "Flavour enhancer, today mostly made synthetically, formerly from gelatine.")

# Weitere Suchwörter: Zusammensetzungen und die Wörter auf Packungen aus Frankreich, Spanien, Italien, Portugal, den
# Niederlanden und Polen. Ab 5 Zeichen auch in Zusammensetzungen gesucht, kürzere nur als ganzes Wort.
MORE = {
 "aroma": ["flavouring", "arome naturel", "aroma natural", "aroma naturale", "aromat naturalny"],
 "e1510": ["alcool", "alcol", "spirytus", "etanol", "éthanol"],
 "cheese": ["fromage", "queso", "formaggio", "queijo", "emmental", "frischkäse", "schmelzkäse", "käsepulver", "weichkäse", "schnittkäse", "bergkäse", "edamer", "camembert", "brie", "gorgonzola", "roquefort", "gruyère", "fromages", "quesos", "formaggi", "queijos", "kaaspoeder", "geitenkaas", "roomkaas", "smeltkaas", "ser", "sery", "queso de vaca", "queijo de vaca"],
 "dairy": ["butterschmalz", "ghee", "skyr", "slagroom", "crème", "natas", "caséine", "caseina", "caseïne", "caseïnaat", "karnemelk", "melkvet", "maślanka", "twaróg", "butterfett", "süßrahmbutter", "schlagsahne", "ricotta", "mascarpone", "milk powder", "buttermilk", "cream", "yogurt", "lait", "lait de vache", "beurre", "babeurre", "yaourt", "lactosérum", "leche", "leche de vaca", "mantequilla", "nata", "yogur", "suero de leche", "caseína", "caseinato", "lactosa", "latte", "burro", "panna", "siero di latte", "lattosio", "leite", "leite de vaca", "manteiga", "iogurte", "soro de leite", "melk", "melkpoeder", "melkeiwit", "melksuiker", "boter", "room", "wei", "weipoeder", "mleko", "mleka", "mleko w proszku", "mleczn", "mleczk", "masło", "śmietan", "jogurt", "serwatk", "laktoza", "kaseinat", "caseinate", "caséinate"],
 "plantmilk": ["tofu", "sojaschnetzel", "sojagranulat", "sojafleisch", "reismilch", "cashewmilch", "dinkelmilch", "erbsenmilch", "haselnussmilch", "mandelbutter", "cashewbutter", "kokosbutter", "kokoscreme", "almond milk", "oat milk", "soy milk", "soya milk", "rice milk", "coconut cream", "oat cream", "almond butter", "shea butter", "lait de coco", "lait d'amande", "lait d'avoine", "lait de soja", "beurre de cacao", "beurre de karité", "beurre de cacahuète", "leche de coco", "leche de almendra", "leche de avena", "leche de soja", "manteca de cacao", "manteca de karité", "latte di cocco", "latte di mandorla", "latte di avena", "latte di soia", "burro di cacao", "burro di karité", "burro di arachidi", "leite de coco", "leite de amêndoa", "leite de aveia", "leite de soja", "manteiga de cacau", "manteiga de karité", "manteiga de amendoim", "kokosmelk", "amandelmelk", "havermelk", "sojamelk", "cacaoboter", "sheaboter", "mleko kokosowe", "mleczko kokosowe", "mleko migdałowe", "mleko sojowe", "mleko owsiane", "masło kakaowe", "masło shea", "masło orzechowe"],
 "egg": ["hühnereiklar", "hühnereiklarpulver", "hühnereigelb", "hühnereigelbpulver", "hühnervollei", "hühnereiweißpulver", "eipulver", "eiweißpulver", "trockenei", "trockeneiweiß", "frischei", "flüssigei", "freilandei", "eiernudeln", "eierteigwaren", "eierlikör", "eierlikor", "eiersalat", "œuf", "œufs", "oeuf", "oeufs", "huevo", "huevos", "uovo", "uova", "tuorlo", "albume", "ovo", "ovos", "clara de ovo", "gema de ovo", "eieren", "eipoeder", "eigeel", "jajo", "jaja", "jajka", "jajeczn", "żółtko", "białko jaja"],
 "honey": ["honigwein", "bloemenhoning", "miel", "miele", "mel", "honing", "miód", "miodu"],
 "pork": ["porc", "jambon", "saindoux", "lardons", "cerdo", "jamón", "tocino", "panceta", "manteca de cerdo", "maiale", "suino", "prosciutto", "pancetta", "strutto", "guanciale", "porco", "presunto", "toucinho", "varken", "varkensvlees", "spek", "reuzel", "wieprz", "szynk", "boczek", "słonina", "smalec", "wildschwein", "griebenschmalz", "grieben", "hams"],
 "beef": ["rinder", "rindfett", "rindertalg", "rinderbrühe", "boeuf", "bœuf", "ternera", "vacuno", "buey", "manzo", "vitello", "carne de vaca", "vitela", "novilho", "rund", "rundvlees", "kalfsvlees", "wołow", "cielęcin"],
 "poultry": ["hühner", "gans", "gänsefett", "gänseschmalz", "entenschmalz", "hühnerschmalz", "entenfett", "poulet", "volaille", "dinde", "jambon de dinde", "jambon de poulet", "pollo", "pavo", "jamón de pavo", "tacchino", "frango", "kip", "kippenvlees", "kalkoen", "kurcza", "kurczą", "turkey ham", "chicken ham", "turkey bacon", "chicken bacon", "drób", "drobiow", "indyk", "indycz"],
 "meat": ["wurst", "salami", "mortadella", "chorizo", "salchicha", "saucisse", "saucisson", "salame", "salsiccia", "linguiça", "kiełbas", "viande", "carne", "vlees", "vleesextract", "mięso", "mięsn", "agneau", "cordero", "agnello", "borrego", "graisse animale", "grasa animal", "grasso animale", "gordura animal", "dierlijk vet", "tłuszcz zwierzęcy", "manteca", "hirsch", "leberkäse"],
 "fish": ["poissons", "pesci", "fische", "seelachs", "forelle", "sardine", "kaviar", "surimi", "fish sauce", "poisson", "pescado", "pesce", "peixe", "vis", "visolie", "ryba", "ryby", "ryb", "saumon", "salmón", "salmone", "salmão", "zalm", "łosoś", "thon", "atún", "tonno", "atum", "tonijn", "tuńczyk", "anchois", "anchoa", "acciugh", "anchova", "ansjovis", "bacalao", "merluza"],
 "shellfish": ["krustentier", "krill", "crevette", "gambas", "camarones", "camarón", "gamberi", "gamberetti", "camarão", "garnaal", "garnalen", "krewetk", "moules", "mejillones", "cozze", "mosselen", "crustac", "calamar", "langosta"],
 "wine": ["honigwein", "glühwein", "champagner", "champagne", "prosecco", "wermut", "vin", "vin blanc", "vin rouge", "vino", "vinho", "wijn", "wino"],
 "spirits": ["rhum", "ron", "bière", "cerveza", "birra", "cerveja", "piwo", "licor", "liquore", "likier"],
 "winevinegar": ["vinaigre d'alcool", "vinagre de alcohol", "vinagre de álcool", "aceto di alcol", "aceto d'alcol", "alcoholazijn", "ocet spirytusowy", "spirit vinegar", "alcohol vinegar"],
 "e441": ["gélatine", "gelatina", "żelatyna", "colágeno", "collagene", "collagène", "collageen", "kolagen"],
}
# Wörter aus MORE, die auf Deutsch oder Niederländisch auch in Zusammensetzungen stehen. Alles andere aus MORE ist Französisch, Spanisch,
# Italienisch, Portugiesisch, Polnisch oder Englisch und gilt nur als ganzes Wort („latte“ steckt sonst in „Blätterteig“).
COMPOUND = set("""frischkäse schmelzkäse käsepulver weichkäse schnittkäse bergkäse edamer camembert gorgonzola emmental kaaspoeder geitenkaas roomkaas smeltkaas
 slagroom bloemenhoning hühnereiklar hühnereiklarpulver hühnereigelb hühnereigelbpulver hühnervollei hühnereiweißpulver butterschmalz butterfett süßrahmbutter schlagsahne mascarpone ricotta melkpoeder melkeiwit melksuiker melkvet
 karnemelk boter weipoeder kaseinat caseïnaat reismilch cashewmilch dinkelmilch erbsenmilch haselnussmilch mandelbutter cashewbutter kokosbutter kokoscreme kokosmelk
 amandelmelk havermelk sojamelk cacaoboter sheaboter sojaschnetzel sojagranulat sojafleisch eipulver eiweißpulver trockenei trockeneiweiß frischei flüssigei
 freilandei eiernudeln eierteigwaren eierlikör eiersalat eipoeder honigwein varken varkensvlees reuzel wildschwein griebenschmalz rinder rindfett rindertalg
 rinderbrühe rundvlees kalfsvlees hühner gänsefett gänseschmalz entenschmalz hühnerschmalz entenfett kippenvlees kalkoen wurst salami mortadella vlees
 vleesextract hirsch leberkäse fische seelachs forelle sardine kaviar surimi zalm tonijn ansjovis krustentier garnaal garnalen mosselen glühwein champagner
 prosecco wermut alcoholazijn gélatine collageen kolagen karmijn""".split())
# Wortstämme (Polnisch und einige lateinische): Sie gelten am Wortanfang („wieprz“ → „wieprzowina“).
STEMS = """mleczn mleczk indyk kurcza kurczą śmietan serwatk jajeczn wieprz szynk wołow cielęcin drobiow indycz kiełbas mięsn krewetk crustac acciugh calamar""".split()
# Schmalz allein ist vom Schwein; „Zwiebelschmalz“ und „Apfelschmalz“ gibt es auch aus Pflanzenfett.
OPEN_INSIDE = ["schmalz"]
# „Crème“ ist auf Französisch Sahne, sonst oft nur eine Creme.
OPEN_ALWAYS = ["crème"] + alltag.OPEN_ALWAYS
# Englische und feste Wörter der ersten Listen, ebenfalls nur ganz.
WHOLE = set("""carmine cochineal|carminic acid|cochonilha|cocciniglia|cochinilla|acide carminique|ácido carmínico|acido carminico|natural red 4|gelatin|beeswax|shellac
 alcohol|flavouring|flavourings|flavoring|natural flavouring|natural flavour|aromi|aromes|aromas|aromaty|rennet|animal rennet|microbial rennet|vegetarian rennet
 cheese|cheddar|crème fraîche|whole milk powder|skimmed milk powder|cream|whey|yoghurt|milk protein|coconut milk|cocoa butter|peanut butter|lactic acid|egg yolk
 egg white|honey|propolis|gelée royale|bacon|pork gelatine|pork gelatin|tallow|beef gelatine|chicken|turkey|poultry|mutton|meat extract|animal fat|fish oil|salmon
 anchovy|anchovies|shrimp|shrimps|scampi|prawn|prawns|mussels|squid|lobster|oyster|sherry|marsala|cognac|brandy|red wine|white wine|whisky|whiskey|liqueur|vodka
 amaretto|grape juice|grape juice concentrate|wine vinegar|balsamic vinegar|insect flour|cricket flour|cricket powder|vanilla extract|soy sauce|rice wine|shoyu|mirin
 vitamin c|vitamin e|natron|agar|glycine|stearic acid|pgpr|datem|essig""".replace("\n", "|").split("|"))
WHOLE = {w.strip() for w in WHOLE if w.strip()} | {"carmine", "cochineal"}
WHOLE.discard("carmine cochineal")
WHOLE |= {k for keys in MORE.values() for k in keys if k not in COMPOUND and k not in STEMS}

RESOURCES = sys.argv[1]
LANGUAGES = ["fr", "es", "it", "pt", "nl", "pl"]
translations = {lang: json.load(open(os.path.join(RESOURCES, f"lexicon.{lang}.json"))) for lang in LANGUAGES}
fat_why = {"de": FAT_DE, "en": FAT_EN, **{lang: translations[lang]["e471"]["why"] for lang in LANGUAGES}}
SECOND, second_names, second_whole = second_round(fat_why)
E += SECOND
WHOLE |= second_whole

for entry in E:
    entry["keys"] += [k for k in MORE.pop(entry["id"], []) if k not in entry["keys"]]
assert not MORE, MORE.keys()

# Dritte Runde (tools/alltag.py): Schreibweisen des Alltags und berichtigte Texte.
by_id = {entry["id"]: entry for entry in E}
for id, keys in alltag.ALL_KEYS.items():
    by_id[id]["keys"] += [k for k in keys if k not in by_id[id]["keys"]]
    WHOLE |= {k for k in keys if k not in alltag.COMPOUND}
for id, texts in alltag.TEXTS.items():
    by_id[id].update(why_de=texts["why"][0], why_en=texts["why"][1], ask_de=texts["ask"][0], ask_en=texts["ask"][1])
    for i, lang in enumerate(LANGUAGES, 2):
        second_names[lang][id] = {**translations[lang][id], "why": texts["why"][i], "ask": texts["ask"][i]}

for id, ask in alltag.ASKS.items():
    by_id[id].update(ask_de=ask[0], ask_en=ask[1])
    for i, lang in enumerate(LANGUAGES, 2):
        second_names[lang][id] = {**translations[lang][id], "ask": ask[i]}
for id, (keys, origins, halal, kosher, vegetarian, vegan, names, why, ask) in alltag.HOMONYMS.items():
    E.append(dict(id=id, e="", keys=keys, de=names[0], en=names[1], origins=origins, halal=halal, kosher=kosher, vegetarian=vegetarian, vegan=vegan,
                  why_de=why[0], why_en=why[1], ask_de=ask[0], ask_en=ask[1], group="ingredient"))
    WHOLE |= set(keys)
    for i, lang in enumerate(LANGUAGES, 2):
        second_names[lang][id] = {"name": names[i], "why": why[i], "ask": ask[i]}

# Schlichte Lebensmittel, deren Name schon sagt, dass sie pflanzlich, mineralisch oder vergoren sind. Eine Zutat gilt nur
# dann als schlicht, wenn JEDES ihrer Wörter hier steht. Alles andere bleibt „fraglich“, auch wenn die KI „pflanzlich“ vermutet.
# `parts`: Wortteile für Zusammensetzungen (Deutsch, Niederländisch: „Weizen|voll|korn|mehl“). `words`: ganze Wörter.
PARTS = """
zucker rohr rohrohr roh puder rüben invert vanille vanillin salz meer stein siede speise tafel jod wasser trink quell mineral mehl weizen dinkel
roggen hafer gerste gersten hirse reis mais buchweizen kichererbsen kichererbse erbsen erbse linsen linse bohnen bohne soja sojabohnen quinoa amaranth
hartweizen weich vollkorn voll korn grieß kleie flocken stärke kartoffel kartoffeln tapioka maniok malz gluten keime keim protein eiweiß faser fasern
öl sonnenblumen raps oliven kokos palm palmkern erdnuss sesam lein distel kürbiskern fett pflanzen pflanzenfett pflanzenöl kerne kern samen saat
nuss nüsse hasel wal mandel mandeln cashew cashewkerne pistazien pistazie macadamia pekan erdnüsse haselnüsse walnüsse kokosnuss raspel leinsamen chia mohn
sonnenblumenkerne kürbiskerne kakao masse pulver mager kaffee tee grün schwarz tomaten tomate tomatenmark mark püree konzentrat saft stücke stück würfel
zwiebel zwiebeln knoblauch karotten karotte möhren möhre sellerie lauch porree paprika gurken gurke zucchini aubergine aubergine spinat kohl rot weiß blumen
brokkoli kürbis pilze champignons champignon rucola salat gemüse obst frucht früchte beeren beere apfel äpfel birnen birne orangen orange zitronen zitrone
limetten limette mango bananen banane ananas erdbeeren erdbeere himbeeren himbeere heidelbeeren heidelbeere blaubeeren johannisbeeren johannisbeere kirschen
kirsche pflaumen aprikosen aprikose pfirsich pfirsiche feigen feige datteln dattel rosinen cranberries cranberry holunder schalen schale
gewürze gewürz kräuter pfeffer chili kurkuma ingwer zimt muskat kümmel koriander kreuzkümmel basilikum oregano thymian rosmarin petersilie schnittlauch dill
majoran lorbeer nelken kardamom anis fenchel senf körner safran curry bockshornklee hefe extrakt back sirup glukose glucose fruktose fructose dextrose maltose
maltodextrin dextrin agaven ahorn dicksaft tofu tempeh algen nori kapern essiggurken apfelessig süßkartoffel süßkartoffeln rettich meerrettich spargel artischocken
granatapfel melone minze hibiskus hanf lupinen lupine wein trauben traube zuckerrüben inulin zichorie zichorien natron calcium kalzium magnesium eisen zink jodid jodat kalium natrium chlorid
suiker rietsuiker zout zeezout water bloem tarwe tarwebloem volkoren rogge haver haver vlokken rijst maïs zetmeel aardappel aardappelen olie zonnebloem koolzaad olijf raapzaad
kokos noten hazelnoten amandelen cacao massa poeder tomaat tomaten ui uien uipoeder knoflook wortel wortelen selderij prei groenten kruiden specerijen peper gember kaneel
gist extract glucosestroop stroop bonen erwten linzen appel peer sinaasappel citroen aardbeien framboos frambozen sap puree concentraat zaden zaad mout gerst gerstemout
""".split()
WORDS = """
und mit aus von der die das den dem in auf ganz ganze gemahlen gemahlener gemahlene getrocknet getrocknete getrockneter geröstet geröstete gehackt gehackte passiert passierte geschält
geschälte gepoppt gepuffte gepufft raffiniert raffiniertes nativ natives extra kaltgepresst gehärtet ganz bio natürlich natürliches jodiert jodiertes jodsalz wechselnden anteilen verhältnis verschiedene grüne rote gelbe weiße schwarze
of and with the in ground dried roasted toasted chopped whole wholemeal wholegrain organic refined virgin raw brown white black red green yellow iodised iodized crushed peeled flaked
sugar cane salt sea water flour wheat rye oat oats barley rice corn maize buckwheat millet quinoa spelt bran starch semolina durum potato potatoes tapioca malt malted extract yeast
oil sunflower rapeseed canola olive palm kernel coconut peanut peanuts sesame linseed flaxseed flax soy soya soybean soybeans vegetable vegetables fat nuts nut hazelnuts hazelnut almonds almond cashews cashew
walnuts walnut pistachios pistachio pecans seeds seed cocoa mass powder coffee tea tomato tomatoes paste puree concentrate juice pieces onion onions garlic carrot carrots celery leek leeks paprika
pepper peppers cucumber spinach cabbage broccoli pumpkin mushrooms mushroom fruit fruits apple apples pear pears orange lemon lime mango banana bananas pineapple strawberries strawberry raspberries
raspberry blueberries blueberry cherries cherry plums apricots apricot peach figs dates raisins sultanas cranberries spices spice herbs herb turmeric ginger cinnamon nutmeg cumin coriander basil oregano thyme
rosemary parsley chives dill bay cloves cardamom fennel mustard saffron chilli chili beans peas chickpeas lentils lentil pea bean protein fibre fiber glucose fructose syrup dextrose maltodextrin inulin agave maple tofu seaweed
et de du des la le les d'olive d'arachide d'ail d'oignon d'avoine au aux en à sucre canne sel mer marin eau farine blé seigle avoine orge riz maïs sarrasin épeautre son amidon semoule fécule pomme pommes terre malt levure extrait
huile tournesol colza olive palme coco arachide arachides sésame lin soja végétale végétales végétal graisse noix noisettes noisette amandes amande cajou pistaches graines cacao pâte maigre poudre café thé tomate tomates purée concentré jus
oignon oignons ail carotte carottes céleri poireau poireaux légumes légume fruits poire orange citron fraises fraise framboises framboise cerises cerise raisins secs épices épice herbes poivre curcuma gingembre cannelle muscade coriandre basilic thym romarin
persil moutarde piment haricots pois chiches lentilles sirop fructose agave complète complet rouge vert noir blanc séché séchée moulu
y con del el los las al azúcar caña sal marina agua harina trigo centeno avena cebada arroz maíz salvado almidón sémola patata patatas fécula malta levadura extracto aceite girasol colza oliva palma cacahuete cacahuetes sésamo lino
vegetal vegetales grasa nueces avellanas avellana almendras almendra anacardos pistachos semillas pasta magro polvo café té concentrado zumo cebolla ajo zanahoria apio puerro verduras hortalizas fruta frutas manzana pera naranja limón fresa fresas
frambuesa cereza especias hierbas pimienta pimentón cúrcuma jengibre canela nuez moscada comino cilantro albahaca orégano tomillo romero perejil mostaza guindilla judías guisantes garbanzos lentejas jarabe glucosa fructosa dextrosa maltodextrina integral virgen
e di da con dello della del delle zucchero canna sale marino acqua farina frumento grano tenero duro segale orzo riso mais crusca amido semola patate patata fecola malto lievito estratto olio girasole colza oliva extravergine vergine arachidi sesamo lino
vegetale vegetali grasso noci nocciole nocciola mandorle mandorla anacardi pistacchi semi pasta magro polvere caffè tè pomodoro pomodori concentrato succo cipolla cipolle aglio carota carote sedano porro verdure frutta mela pera arancia limone fragole fragola
lampone ciliegia spezie erbe pepe curcuma zenzero cannella moscata coriandolo basilico origano timo rosmarino prezzemolo senape peperoncino fagioli piselli ceci lenticchie sciroppo glucosio fruttosio destrosio maltodestrina integrale bianco nero rosso
o a do da dos das com açúcar sal marinho em fermento farinha farinhas cana água trigo centeio aveia cevada arroz milho farelo amido batata batatas malte levedura extrato óleo girassol colza oliva azeite amendoim amendoins sésamo linhaça gordura nozes avelãs avelã amêndoas amêndoa caju pistácios
sementes pó chá concentrado sumo cebola alho cenoura aipo legumes maçã laranja limão morango morangos framboesa cereja especiarias ervas pimenta curcuma gengibre canela coentros manjericão orégãos tomilho alecrim salsa mostarda feijão ervilhas grão bico lentilhas xarope glucose frutose
en van met het een gemalen gedroogd gedroogde geroosterd geroosterde gehakt biologisch biologische plantaardige plantaardig gejodeerd
i z ze w cukier trzcinowy sól morska woda mąka pszenna pszenica żytnia owsiane owsiany owies płatki jęczmień jęczmienny ryż ryżowa kukurydza kukurydziana kukurydziany gryka otręby skrobia ziemniaczana ziemniaki słód słodowy drożdże ekstrakt olej słonecznikowy rzepakowy
oliwa oliwek palmowy kokosowy sezam siemię lniane soja sojowe tłuszcz roślinny orzechy laskowe orzeszki ziemne migdały nerkowca nasiona kakao miazga kakaowa proszek kawa herbata pomidory pomidorowy koncentrat przecier sok cebula czosnek marchew seler por warzywa owoce jabłko jabłka
gruszka pomarańcza cytryna truskawki maliny wiśnie rodzynki przyprawy zioła pieprz papryka kurkuma imbir cynamon gałka muszkatołowa kminek kolendra bazylia oregano tymianek rozmaryn pietruszka gorczyca chili fasola groszek ciecierzyca soczewica syrop glukozowy fruktoza
glukoza dekstroza maltodekstryna suszony suszone suszona mielony mielona czarny
""".split()
# Diese Wörter allein beweisen nichts („Fett“, „Eiweiß“, „Extrakt“, „natürlich“): mindestens ein anderes muss dabei sein.
WEAK = """
fett eiweiß protein faser fasern öl extrakt pulver masse mark püree konzentrat saft stück stücke würfel schale schalen kerne kern samen speise tafel back siede roh mager voll rot weiß grün schwarz weich
und mit aus von der die das den dem in auf ganz ganze bio natürlich natürliches nativ natives extra raffiniert raffiniertes gehärtet gemahlen gemahlener gemahlene getrocknet getrocknete getrockneter geröstet geröstete
of and with the ground dried roasted toasted chopped whole organic refined virgin raw brown white black red green yellow crushed peeled flaked extract oil fat mass powder paste puree concentrate juice pieces fibre fiber
et de du des la le les au aux en à extrait huile graisse pâte maigre poudre purée concentré jus agave complète complet rouge vert noir blanc séché séchée moulu
y con del el los las al extracto aceite grasa pasta magro polvo concentrado zumo integral virgen e di da dello della delle estratto olio vergine grasso polvere concentrato succo integrale bianco nero rosso
o a do dos das com extrato óleo gordura pó sumo en van met het een gemalen gedroogd gedroogde geroosterd geroosterde gehakt biologisch biologische extract olie massa poeder sap puree concentraat
i z ze w ekstrakt olej tłuszcz miazga proszek koncentrat przecier sok suszony suszone suszona mielony mielona czarny gałka terre mer bay grão nuez noce
""".split()
# Bezeichnungen, die eine Zutat nur beschreiben: Klassen der Zusatzstoffe („Säuerungsmittel“) und Verarbeitung („entrahmt“).
# Sie beweisen allein nichts, machen eine bekannte Zutat aber auch nicht fraglich.
LABELS = """
agente agentes agenti agent rivestimento
säuerungsmittel säureregulator säureregulatoren emulgator emulgatoren stabilisator stabilisatoren verdickungsmittel geliermittel farbstoff farbstoffe konservierungsstoff
konservierungsstoffe antioxidationsmittel süßungsmittel backtriebmittel trennmittel überzugsmittel feuchthaltemittel festigungsmittel geschmacksverstärker füllstoff schmelzsalz schmelzsalze
mehlbehandlungsmittel rieselhilfe trägerstoff schaumverhüter schaummittel treibgas packgas süßstoff süßstoffe zuckeraustauschstoff entrahmt entrahmte teilentrahmt pasteurisiert pasteurisierte
frisch frische frischer frisches fein feine feiner grob mild milde milder konzentriert konzentriertes gezuckert ungesüßt gesalzen gesalzene ungesalzen halb erzeugnis zubereitung mischung misch
fettarm fettarme fettarmer löslich lösliches geräuchert geräucherte geräucherter gekocht gekochte gekochter gegart gegarte gebraten gebratene filet filets hack mager magere
pflanzlich pflanzliche pflanzliches pflanzlicher vegan vegane veganer veganes echt echtes echte einfach einfache raps enthält aufgeschlagen modifiziert modifizierte kulturen kultur bakterien säure
rauch grill haut bestandteil bestandteile bestandteilen anteil gesamt aufguss reifung type typ stark entölt entölter entöltes leicht reduziert angereichert dehydriert gepökelt paniert
acidity acid regulator regulators acidulant emulsifier emulsifiers stabiliser stabilisers stabilizer stabilizers thickener thickeners thickening gelling agent agents colour colours color colors preservative
preservatives antioxidant antioxidants sweetener sweeteners raising leavening anti caking anticaking glazing humectant firming enhancer bulking carrier skimmed semi pasteurised pasteurized fresh fine
concentrated condensed dehydrated salted unsalted smoked cooked roast minced contains from low free full reduced soluble cultured cultures culture solids plain natural pure clarified evaporated sweetened
acidifiant acidifiants correcteur correcteurs acidité d'acidité émulsifiant émulsifiants stabilisant stabilisants épaississant épaississants gélifiant gélifiants colorant colorants conservateur conservateurs
antioxydant antioxydants édulcorant édulcorants poudres lever levante enrobage d'enrobage humectant affermissant exhausteur antiagglomérant écrémé écrémée demi entier entière frais fraîche pasteurisé
pasteurisée concentrée réhydraté fumé fumée cuit cuite doux douce contient naturel naturelle naturels naturelles solides ferments fermenté
acidulante acidulantes corrector correctores acidez emulgente emulgentes estabilizante estabilizantes espesante espesantes gelificante gelificantes colorante colorantes conservador conservadores conservante
conservantes antioxidante antioxidantes edulcorante edulcorantes gasificante gasificantes antiaglomerante recubrimiento humectante potenciador potenciadores desnatada desnatado semidesnatada entera entero
fresco fresca pasteurizada pasteurizado concentrada ahumado cocido cocida contiene naturales sólidos fermentos
acidificante correttore correttori acidità emulsionante emulsionanti stabilizzante stabilizzanti addensante addensanti gelificanti coloranti conservanti antiossidante antiossidanti edulcoranti lievitante lievitanti
lievitazione antiagglomerante rivestimento esaltatore scremato intero intera pastorizzato pastorizzata affumicato cotto cruda crudo contiene naturale naturali fermenti freschi
regulador reguladores emulsionantes estabilizador estabilizadores espessante espessantes corante corantes levedante levedantes revestimento intensificador magro meio gordo inteiro pasteurizado fumado cozido
contém natural naturais fermentos
voedingszuur voedingszuren zuurteregelaar zuurteregelaars emulgatoren stabilisatoren verdikkingsmiddel verdikkingsmiddelen geleermiddel kleurstof kleurstoffen conserveermiddel conserveermiddelen
antioxidanten zoetstof zoetstoffen rijsmiddel rijsmiddelen antiklontermiddel glansmiddel glansmiddelen smaakversterker smaakversterkers halfvolle volle vol magere mager gepasteuriseerd gepasteuriseerde verse vers
gerookt gerookte gekookt gekookte bevat natuurlijk natuurlijke gezouten ongezouten ingedikt
regulator regulatory kwasowości emulgatory stabilizator stabilizatory substancja substancje zagęszczająca zagęszczające żelująca barwnik barwniki konserwująca konserwujące konserwant przeciwutleniacz przeciwutleniacze
słodząca słodzące spulchniająca spulchniające przeciwzbrylająca glazurująca glazurujące wzmacniacz odtłuszczone odtłuszczony pełne pełny pełnotłuste pasteryzowane pasteryzowana świeże świeży świeża
wędzony wędzona gotowany gotowana zawiera naturalny naturalna naturalne zagęszczony zagęszczone częściowo roślinna roślinne roślinnego
""".split()
LABELS += alltag.LABELS
WORDS += LABELS + alltag.WORDS
WEAK += LABELS
# „Pflanzlich“ sagt selbst, woher etwas kommt: „pflanzliches Öl (Raps)“, „huile végétale“, „grasa vegetal“.
PLANT = """pflanzlich pflanzliche pflanzliches pflanzlicher vegetable végétal végétale végétales végétaux vegetal vegetales vegetais vegetale vegetali plantaardig plantaardige
 roślinny roślinna roślinne roślinnego roślinnych roślinnym""".split()
WORDS += PLANT + "kidney graisses huiles aceites grasas grasa oli grassi óleos gorduras oliën vetten vet oleje tłuszcze".split()
WEAK += """flakes isolate reduced plantbased vegan flocons purée protéines protéine râpée râpé gomme vegan végane végétal proteína proteínas rallado granos negra vegano vegana veganos proteine
 grattugiato vegani fiocchi crema ralado preta vegetais eiwit blaadjes geraspte zwarte veganistische plantaardig proszku białko białka wegańska wegańskie wegański wiórki rind""".split()
PARTS += [w for w in """erzeugnis zubereitung mischung misch frisch säure bakterien kulturen kultur filet rauch halb gersten grütze stoff rahm haltige haltig brot sojaöl rapsöl olivenöl
 sonnenblumenöl maiskeim traubenkern weizenkeim hart""".split() if w != "rahm"]
WEAK += "erzeugnis zubereitung mischung misch frisch säure bakterien kulturen kultur filet rauch halb stoff haltige haltig brot hart".split()
# Häufige schlichte Zutaten, die bisher als unbekannt galten (Nachprüfung N8).
PARTS += """koch jodsalz gelbwurz kreuz piment chicorée pastinaken steckrüben wirsing radieschen kresse estragon wacholder kokosraspel haferdrink reisdrink kochsalz traubenzucker blatt blätter seitan tempeh
 shiitake kidney kidneybohnen austernpilz austernpilze steinpilze pfifferlinge butternuss butternut kohlrabi fettarmes flachs schrot mehle""".split()
WEAK += "blatt blätter schrot mehle fettarmes".split()
WORDS += """kochsalz siedesalz speisesalz steinsalz jodsalz traubenzucker milchfrei weintrauben traubenkerne
 table rock grape grapes fibres chicory parsnip beetroot corn cornflour cornstarch sweetcorn
 table gemme bicarbonate betterave raisin raisins amidons chicorée avoine cacahuètes cacahuète
 común bicarbonato fresas remolacha achicoria maicena anís uva uvas copos jarabes frutos
 fiocchi iodato bicarbonato barbabietola cicoria uva uve pomodorini
 flocos mesa iodado bicarbonato beterraba chicória uva uvas frutos
 keukenzout tafelzout biet bieten cichorei druiven havervlokken tarwezetmeel maïszetmeel aardappelzetmeel zonnebloemolie raapolie palmolie kokosolie olijfolie pinda's pindas walnoten cashewnoten palmvet
 kuchenna spożywcza jodowana burak buraki cykoria winogrona płatki skrobi pszenne pszenny kukurydziane ryżowy włoskie nerkowce palmowa kokosowe
 rolled flakes squash kidney seitan isolate desiccated eggplant aubergine shiitake rind orange lemon reduced plantbased vegan
 flocons maltodextrine purée épinards laitue haricots rouges protéines protéine râpée râpé noix origan dattes gomme guar pleurotes champignon champignons vegan végane végétal d'orge d'olive
 espinacas lechuga proteína proteínas guisante rallado setas champiñones granos negra frambuesas pasas dátiles vegano vegana veganos
 sale spinaci lattuga proteine pisello glutine grattugiato funghi noce lamponi uvetta datteri vegano vegana vegani cocco d'orzo d'avena fiocchi crema
 azeite cacau cajus espinafres alface proteína proteínas ervilha ralado cogumelos preta noz noz-moscada passas tâmaras framboesas vegetais vegano vegana alho-francês francês
 tarwemeel volkoren maltodextrine spinazie blaadjes sla kikkererwten kidneybonen eiwit erwteneiwit soja-eiwit haverdrank geraspte oesterzwammen mosterdzaad zwarte peper nootmuskaat rozijnen dadels vegan
 veganistische plantaardig
 pełnoziarnista semolina pszenicy durum słodu jęczmiennego proszku szpinak sałata białko białka grochu sojowe wegańska wegańskie wegański wiórki pieczarki boczniaki drożdżowy cytryny jabłkowy daktyle
""".split()
PLAIN = {"parts": sorted(set(PARTS) - {"wein"}), "words": sorted(set(WORDS) - {"salsa", "peperoni", "anice"}), "weak": sorted((set(WEAK) | set("kidney öle graisses huiles aceites grasas grasa oli grassi óleos gorduras oliën vetten vet oleje tłuszcze".split())) - {"agave", "raps"} - set(PLANT)),
         "names": alltag.ALL_NAMES}

# Prüfung
for x in E:
    for kk in x["keys"]:
        assert kk == kk.lower(), kk
ids = [x["id"] for x in E]; assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1]
numbers = [x["e"] for x in E if x["e"]]; assert len(numbers) == len(set(numbers))
MATCHING = {"whole": sorted(WHOLE), "stems": STEMS, "open_inside": OPEN_INSIDE, "open_always": OPEN_ALWAYS}
json.dump({"version": "2026-12", "valid_until": "2027-11", "entries": E, "plain": PLAIN, "matching": MATCHING},
          open(os.path.join(RESOURCES, "Lexicon.json"), "w"), ensure_ascii=False, indent=1)
for lang in LANGUAGES:
    merged = {**translations[lang], **second_names[lang]}
    missing = [i for i in ids if i not in merged]
    assert not missing, (lang, missing)
    with open(os.path.join(RESOURCES, f"lexicon.{lang}.json"), "w") as out:
        out.write(json.dumps(merged, ensure_ascii=False, indent=2) + "\n")
print(len(E), "Einträge")
