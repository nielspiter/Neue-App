"""Dritte Runde der Zutaten-Tabelle (Nachprüfung 28.12.2026, M2 und M4): Alltägliches in acht Sprachen.

`NAMES`: ganze Namen, die für sich feststehen („Öl“, „Tahini“, „masa madre“). Sie gelten nur, wenn der Abschnitt genau so heißt;
ein Wort mehr, und sie zählen nicht. „Öl“ allein ist belegbar pflanzlich: Tierische Öle müssen auf der Packung so heißen oder das
Tier nennen (Verordnung (EU) Nr. 1169/2011, Anhang VII Teil A Nr. 8; USA: 21 CFR 101.4(b)(14)).
`KEYS`: weitere Schreibweisen für vorhandene Einträge der Tabelle.
"""

NAMES = {
"de": """tomatenfruchtfleisch|fleischtomaten|fleischtomate|ochsenherztomaten|minzblätter|eissalat|butterkohl|buttersalat|butterbohnen|butterpilze|kokosfleisch|honigtaumelone|austernseitlinge|rote-bete-saftkonzentrat
 |öl|öle|speiseöle|speiseöl|bratöl|brauner zucker|weißer zucker|trockenhefe|frischhefe|backhefe|sauerteig|natursauerteig|roggensauerteig|weizensauerteig|dinkelsauerteig|sauerteigpulver
 schwarzer pfeffer|weißer pfeffer|grüner pfeffer|bunter pfeffer|cayennepfeffer|gewürzextrakte|gewürzextrakt|kräuterextrakte|kräuterextrakt|sesampaste|sesammus|tahin|tahini|tahina
 couscous|bulgur|kokosblütenzucker|sternanis|anissamen|sauerkirschen|sauerkirschsaft|holunderbeersaftkonzentrat|holunderbeeren|spirulina|spirulinakonzentrat|spirulinaextrakt|aroniasaft|aronia
 paranüsse|zitrusfaser|zitrusfasern|flohsamenschalen|flohsamen|bambusfaser|bambusfasern|röstmalz|grüner tee|schwarzer tee|pfefferminzblätter|pfefferminze|pfefferminzöl
 niacin|folsäure|pantothensäure|thiamin|eisensulfat|zinkoxid|magnesiumcitrat|sellerieknollen|jalapeños|weinblätter|sonnenblumenöl (holl)|kakaonibs|himbeerpulver
 gefriergetrocknete erdbeeren|gefriergetrocknete himbeeren|sorghum|teff|weinbeeren|weintraubenkernöl|eichblattsalat|bärlauch|löwenzahn|milchdistel|zimtrinde|oligofruktose|oligofructose
 sheafett|shea|branntweinessig|rapskernöl|kidneybohnen|rote kidneybohnen|kurkumapulver|tomatenpaste|paprikaextrakt|mineralwasser|sodawasser|grieß|kichererbsenwasser|melasse|zuckerrübenmelasse""",
"en": """beefsteak tomatoes|beefsteak tomato|butter beans|butterhead lettuce|honeydew melon|honeybush tea|crab apple|crab apples|buttercup squash
 |oil|cooking oil|icing sugar|powdered sugar|confectioners' sugar|caster sugar|golden syrup|molasses|treacle|high fructose corn syrup|date syrup|rice syrup|brown rice syrup
 enriched wheat flour|enriched flour|unbleached enriched flour|unbleached wheat flour|fortified wheat flour|bleached wheat flour|self-raising flour|cornmeal|chickpea flour|arrowroot
 modified maize starch|modified cornflour|modified corn starch|modified food starch|modified potato starch|modified tapioca starch|sourdough|sourdough starter|dried sourdough|carbonated water|sparkling water|filtered water|soda water
 spice extracts|spice extract|herb extract|herb extracts|spice mix|tahini|tahini paste|vegetable oils|cottonseed oil|safflower oil|hydrogenated soybean oil|hydrogenated vegetable oil|brazil nuts|poppy seeds|hemp seeds
 bay leaves|bay leaf|cayenne pepper|cayenne|cauliflower|sweet potato|sweet potatoes|blackcurrant|blackcurrants|blackcurrant juice|elderberry juice concentrate|beet juice|beet juice concentrate|beetroot juice
 spirulina|spirulina extract|spirulina concentrate|citrus fibre|citrus fiber|bamboo fibre|psyllium husk|psyllium|chicory root fibre|chicory root fiber|niacin|thiamin|thiamine|thiamine mononitrate|folic acid|reduced iron|iron|zinc oxide|ferrous sulfate|ferrous sulphate
 monk fruit extract|kelp|olives|black olives|green olives|capers|jalapeno peppers|jalapeño peppers|peppermint oil|peppermint|orange peel|lemon peel|aquafaba|cocoa powder processed with alkali|cocoa processed with alkali
 fat reduced cocoa powder|gooseberries|horseradish|grape leaves|vine leaves|grapefruit|cowpeas|pigeon peas|oyster mushroom|oyster mushrooms|milk thistle|kidney beans|red kidney beans|apple butter|buttermilk squash|butter lettuce
 lamb's lettuce|lambs lettuce|sunflower lecithin powder|kosher salt|pink himalayan salt|himalayan salt|rock salt|zucchini|courgette|courgettes|dried vinegar|anise|aniseed|aniseeds|anise seed|anise seeds|star anise|cream of coconut""",
"fr": """semoule de blé dur|purée d'amandes|purée d'amande|tomates cœur de bœuf|tomate cœur de bœuf
 |huile|sel iodé|fleur de sel|sucre roux|sucre glace|sucre blond|cassonade|mélasse|huile d'olive vierge extra|levure de boulanger|levure de boulangerie|levure de panification|levain|levain de blé|levain de seigle|levain dévitalisé|levain de blé dévitalisé
 double concentré de tomates|double concentré de tomate|concombre|concombres|cornichons|cornichon|extraits d'épices|extrait d'épices|extraits de plantes|herbes aromatiques|plantes aromatiques|herbes de provence|tahini|tahin|purée de sésame
 poivron|poivrons|poivron rouge|poivrons rouges|courgette|courgettes|aubergine|aubergines|abricot|abricots|inuline|thé vert|thé noir|sirop d'agave|zeste de citron|zeste d'orange|huile essentielle de citron|cœur de palmier|cœurs de palmier
 cœur d'artichaut|cœurs d'artichauts|haricots beurre|mâche|roquette|câpres|olives|olives noires|olives vertes|eau gazéifiée|eau gazeuse|laurier|ciboulette|estragon|aneth|chair de tomate|noix de coco râpée|crème de tartre|protéines végétales
 farine de blé tendre|farine de pois chiches|germe de blé|betterave rouge|jus de betterave|spiruline|extrait de spiruline|épaississant naturel de caroube|vinaigre d'alcool coloré|anis vert|graines d'anis|anis étoilé|badiane""",
"es": """tomate corazón de buey|tomates corazón de buey
 |aceite|sal yodada|sal refinada|sal de mesa|azúcar moreno|azúcar glas|azúcar glasé|azúcar blanco|azúcar invertido|melaza|levadura de panadería|levadura de panificación|levadura panadera|masa madre|masa madre de trigo|masa madre de centeno|masa madre natural
 pepino|pepinos|pepinillos|pimiento|pimientos|pimiento rojo|pimiento verde|pimientos rojos|extractos de especias|extracto de especias|hierbas aromáticas|hierbas provenzales|tahini|tahina|tahín|jugo de limón|berenjena|berenjenas|calabacín|calabacines
 alubias|laurel|inulina|té verde|té negro|aceitunas|olivas|alcaparras|cayena|carne de membrillo|corazones de alcachofa|corazón de palmito|palmito|palmitos|setas de ostra|garbanzo|judía verde|judías verdes|harina de garbanzo|miel de caña|cacao desgrasado en polvo
 fibra de avena|fibra vegetal|agua carbonatada|agua con gas|remolacha roja|espirulina|guisante|calabaza|coliflor|alcachofa|alcachofas|sémola de trigo duro|proteína vegetal|anís estrellado""",
"it": """pomodoro cuore di bue|pomodori cuore di bue
 |olio|olio d'oliva|olio di oliva vergine|lievito di birra|lievito di birra secco|lievito di birra fresco|cuori di palma|olio di semi|olio di semi vari|sale fino|sale grosso|sale da cucina|sale da tavola|zucchero a velo|zucchero semolato|melassa|farina di grano tenero tipo 0|farina di grano tenero tipo 00|farina tipo 0|farina tipo 00|farina di frumento tipo 0|farina di frumento tipo 00
 farina di grano tenero tipo 1|farina di grano tenero tipo 2|lievito madre|lievito madre essiccato|lievito naturale|pasta madre|pasta acida|polpa di pomodoro|passata di pomodoro|doppio concentrato di pomodoro|cetriolo|cetrioli|cetriolini|peperoncini|paprica|paprica dolce
 cumino|estratti di spezie|estratto di spezie|erbe aromatiche|piante aromatiche|tahina|tahini|tahin|zucchina|zucchine|melanzana|melanzane|uva passa|uvetta|inulina|tè verde|tè nero|capperi|funghi porcini|scorza di limone|scorza d'arancia|cuori di carciofo|carciofi
 olive|olive verdi|olive nere|alloro|salvia|maltodestrine|fibra di frumento|fibra d'avena|fibre vegetali|acqua gassata|barbabietola rossa|spirulina|lievito secco|farina di soia|anice stellato|semi di anice""",
"pt": """tomate coração de boi|alface manteiga|couve manteiga
 |óleo|polpa de coco|extrato de paprica|sal refinado|sal grosso|sal de mesa|açúcar mascavado|açúcar mascavo|açúcar amarelo|melaço|melaço de cana|mel de cana|xarope de glicose|levedura de padeiro|fermento de padeiro|fermento biológico|massa mãe|massa mãe de trigo|massa azeda|polpa de tomate
 azeite virgem extra|azeite de oliva extra virgem|pepino|pepinos|pimento|pimentos|pimento vermelho|pimentão|pimentão vermelho|pimentão doce|cominho|cominhos|extratos de especiarias|extrato de especiarias|ervas aromáticas|louro|tahini|tahine|suco de limão|sumo de laranja
 beringela|curgete|curgetes|abobrinha|açafrão-da-índia|inulina|chá verde|chá preto|azeitonas|alcaparras|coração de alcachofra|corações de alcachofra|alcachofra|palmito|palmitos|feijão manteiga|feijão-frade|cogumelos ostra|fibra de aveia|fibras vegetais|uvas passas|uva passa
 farinha de semente de alfarroba|água gaseificada|água com gás|abóbora|couve-flor|espirulina|pasta de amendoim|erva-doce|anis estrelado|sementes de anis""",
"nl": """notenpasta|spinazieblaadjes|botersla|boterboon
 |olie|bruine suiker|witte suiker|kristalsuiker|bakkersgist|gedroogde gist|zuurdesem|tarwezuurdesem|roggezuurdesem|zuurdesempoeder|extra vierge olijfolie|extra vergine olijfolie|olijfolie van de eerste persing|kokosvet|komkommer|augurk|augurken|komijn|mosterd|mosterdpoeder
 sesampasta|sesampuree|tahin|tahini|tahinpasta|citroensap uit concentraat|citroensapconcentraat|roggemeel|rijstmeel|volkorentarwemeel|volkoren roggemeel|gemodificeerd maïszetmeel|gemodificeerd aardappelzetmeel|gemodificeerd tapiocazetmeel|plantaardig vet|plantaardige vetten|pindakaas
 courgette|aubergine|sojaeiwit|tijm|peterselie|basilicum|bieslook|rozemarijn|laurier|laurierblad|havervezel|tarwevezel|bamboevezel|citrusvezel|inuline|lijnzaad|koffie|groene thee|zwarte thee|olijven|groene olijven|zwarte olijven|kappertjes|vleestomaat|vleestomaten
 boterbonen|sperziebonen|kikkererwt|oesterzwam|oesterzwammen|mierikswortel|bloemkool|broccoli|pompoen|specerijenextract|specerijenextracten|kruidenextract|kruidenextracten|koolzuurhoudend water|bietensap|spirulina|cayennepeper|witte peper|gemberpoeder|kurkumapoeder|poedersuiker|melasse|anijs|anijszaad|steranijs""",
"pl": """olej|tłuszcz kakaowy|cukier brązowy|cukier biały|cukier wanilinowy|melasa|syrop glukozowo-fruktozowy|syrop fruktozowo-glukozowy|mąka pszenna razowa|mąka razowa|mąka żytnia razowa|mąka żytnia pełnoziarnista|oliwa z oliwek najwyższej jakości z pierwszego tłoczenia|oliwa z oliwek extra virgin|oliwa z oliwek
 kakao o obniżonej zawartości tłuszczu|drożdże piekarskie|drożdże suszone|zakwas|zakwas żytni|zakwas pszenny|zakwas chlebowy|woda gazowana|woda mineralna|ogórek|ogórki|ogórki konserwowe|papryka słodka|papryka ostra|papryka czerwona|kumin|kmin rzymski|ekstrakty przypraw|ekstrakt przypraw
 ekstrakty ziół|natka pietruszki|liść laurowy|liście laurowe|ziele angielskie|gorczyca biała|nasiona gorczycy|musztarda|nasiona sezamu|pasta sezamowa|tahini|orzeszki arachidowe|orzechy arachidowe|sok cytrynowy|sok cytrynowy z zagęszczonego soku|zagęszczony sok cytrynowy|zagęszczony sok z cytryny
 sok z cytryny z zagęszczonego soku|cukinia|bakłażan|dynia|błonnik owsiany|błonnik pszenny|błonnik cytrusowy|błonnik bambusowy|inulina|zielona herbata|czarna herbata|oliwki|oliwki zielone|oliwki czarne|kapary|boczniaki|chrzan|kalafior|brokuły|kozieradka|majeranek|lubczyk
 sok z buraka|sok z buraków|spirulina|ekstrakt ze spiruliny|kasza manna|kasza gryczana|otręby pszenne|pieprz cayenne|pieprz biały|soja|anyż|nasiona anyżu|anyż gwiaździsty""",
}

# Weitere Schreibweisen je Eintrag. Sie gelten als ganze Wörter, außer den deutschen und niederländischen in `COMPOUND`.
KEYS = {
 "winevinegar": """branntweinessig|brandweinessig|sherryessig|champagneressig|proseccoessig|apfelweinessig|white wine vinegar|red wine vinegar|sherry vinegar|champagne vinegar|vinaigre de vin|vinaigre de vin rouge|vinaigre de vin blanc|vinaigre de xérès
  vinagre de vino|vinagre de vino tinto|vinagre de vino blanco|vinagre de jerez|aceto di vino|aceto di vino rosso|aceto di vino bianco|aceto di alcool|aceto d'alcool|aceto da alcool|aceto da alcol|aceto alcolico|vinagre de vinho|vinagre de vinho tinto|vinagre de vinho branco
  wijnazijn|witte wijnazijn|rode wijnazijn|ocet winny|ocet winny z białego wina|ocet winny z czerwonego wina|ocet winny biały|ocet winny czerwony|vinagre balsámico|vinaigre balsamique|balsamicoazijn|ocet balsamiczny|vinaigre d'alcool blanc""",
 "vinegar": """obstessig|tafelessig|kräuteressig|himbeeressig|malzessig|bieressig|reisessig|apfelessig|cider vinegar|apple cider vinegar|distilled vinegar|distilled white vinegar|distilled malt vinegar|white distilled vinegar|white vinegar|rice vinegar|malt vinegar
  vinaigre de cidre|vinaigre de riz|vinaigre de malt|vinaigre blanc|vinagre de sidra|vinagre de manzana|vinagre de arroz|aceto di mele|aceto di riso|aceto di sidro|vinagre de maçã|vinagre de sidra|vinagre de arroz|natuurazijn|appelazijn|ciderazijn|rijstazijn|kruidenazijn|ocet jabłkowy|ocet ryżowy""",
 "e322": """lecitina di soia|lecitina de soja|lécithine de soja|lécithine de tournesol|lecitina de girasol|lecitina di girasole|lecitina de girassol|sojalecithine|zonnebloemlecithine|lecytyna sojowa|lecytyna słonecznikowa|lecytyna|lecytyny|lecitina|lecitine|lecitinas
  soy lecithin|soya lecithin|sunflower lecithin""",
 "e500": """natriumbicarbonat|natriumhydrogencarbonate|sodium bicarbonate|bicarbonate of soda|sodium hydrogen carbonate|sodium carbonate|bicarbonate de sodium|bicarbonate de soude|carbonates de sodium|carbonate acide de sodium|carbonate de sodium
  bicarbonato sódico|bicarbonato de sodio|carbonatos de sodio|carbonato ácido de sodio|bicarbonato di sodio|carbonato acido di sodio|carbonati di sodio|carbonato di sodio|bicarbonato de sódio|carbonatos de sódio|hidrogenocarbonato de sódio
  natriumbicarbonaat|natriumcarbonaat|natriumcarbonaten|natriumwaterstofcarbonaat|zuiveringszout|wodorowęglan sodu|węglany sodu|węglan sodu|soda oczyszczona|carbonatos de sodio y de amonio""",
 "e440": "pektyna|pektyny|pectine|pectines|pectina|pectinas|pektin",
 "e300": "ascorbinezuur|acide ascorbique|ácido ascórbico|acido ascorbico|kwas askorbinowy|l-ascorbinsäure",
 "e331": "natriumcitraat|natriumcitraten|citrato de sodio|citratos de sodio|citrato di sodio|cytryniany sodu|cytrynian sodu|citrate de sodium|citrates de sodium|citrato de sódio",
 "e450": "sodium acid pyrophosphate|disodium pyrophosphate|disodium diphosphate",
 "e341": "calciumphosphate|calcium phosphates|monocalcium phosphate|tricalcium phosphate|dicalcium phosphate",
 "e950": "acesulfame potassium|acesulfam-kalium",
 "e129": "red 40|fd&c red 40|allura red",
 "e102": "yellow 5|fd&c yellow 5",
 "e110": "yellow 6|fd&c yellow 6",
 "e133": "blue 1|fd&c blue 1",
 "e160a": "beta-caroteno|betacaroteno|bêta-carotène|betacarotene|beta-carotene|beta-karoten|caroténoïdes|carotenoidi|carotenoides|caroteen|bètacaroteen|carotenes|carotene",
 "e150a": "caramel color|caramel colour|caramel colouring|caramel coloring|zuckerkulör",
 "e621": "glutaminian sodu|glutaminian monosodowy",
 "aroma": "natural flavor|natural flavors|natural flavours|natural flavorings|natural flavourings|natural and artificial flavors|artificial flavor|artificial flavors|artificial flavour|naturalny aromat|naturalne aromaty|natuurlijke aroma's|aroma's",
 "plantmilk": "cream of coconut|soymilk|masło z orzechów|masło z orzeszków ziemnych|masło arachidowe|masło migdałowe|oatmilk|pindaboter|crema de cacahuete|creme de amendoim|crème de coco|crème de riz",
 "offal": "kidney|kidneys",
 "meat": "gehakt",
 "honey": "honeycomb",
}
# Diese Schlüssel gelten auch in Zusammensetzungen („Sherryessigzubereitung“).
COMPOUND = set("""branntweinessig brandweinessig sherryessig champagneressig proseccoessig apfelweinessig obstessig tafelessig kräuteressig himbeeressig malzessig bieressig reisessig apfelessig
 wijnazijn balsamicoazijn natuurazijn appelazijn ciderazijn rijstazijn kruidenazijn sojalecithine zonnebloemlecithine natriumbicarbonat""".split())
# Mehrdeutig: „kidney“ ist die Niere oder kurz für Bohnen, „gehakt“ Hackfleisch oder „gehackt“, „honeycomb“ Wabe oder Karamell.
OPEN_ALWAYS = ["kidney", "kidneys", "gehakt", "honeycomb"]

# Ganze Wörter, die für sich schlicht sind.
WORDS = """öle soia lecitine rapskern natursauerteig hierbas aromáticas pomodorini sesamo sezamu sezamowa gorczycy przypraw rolled steel-cut""".split()
# Beschreiben nur, beweisen nichts.
LABELS = """mixed désodorisé désodorisée désodorisés coloré colorés dévitalisé dévitalisée desodorizada desodorizado désamidonné deodorised deodorized enriched fortified unbleached bleached
 instant gasificante gasificantes levedantes levedante lievitante getoastet getoastete toasted tostado tostati tostate torréfié torréfiées torréfiés geraffineerd raffiné raffinato refinado
 meelverbeteraar meelverbeteraars mehlbehandlungsmittel corretor acidità schimmelwerend""".split()

# Gleiches Wort, zwei Dinge (Nachprüfung R1, R2). Welche Schreibweise gemeint ist, entscheidet `Sources/Homonyms.swift`.
# id: (Suchwörter, Herkünfte, halal, koscher, vegetarisch, vegan, Namen, Gründe, Fragen); Reihenfolge wie LANGS in zusatzstoffe.py.
HOMONYMS = {
 "peperoni": (["peperoni"], ["plant", "pork", "other_meat"], "unclear", "unclear", "unclear", "unclear",
  ["Peperoni (Gemüse oder Salami)", "Peperoni (vegetable or salami)", "Peperoni (légume ou salami)", "Peperoni (verdura o salami)", "Peperoni (verdura o salame)",
   "Peperoni (legume ou salame)", "Peperoni (groente of salami)", "Peperoni (warzywo lub salami)"],
  ["Peperoni ist auf Deutsch und Italienisch ein Gemüse. Auf manchen Packungen heißt so eine Salami, oft mit Schweinefleisch.",
   "In German and Italian, peperoni is a vegetable. On some packs the word means a salami, often with pork.",
   "En allemand et en italien, peperoni est un légume. Sur certains emballages, le mot désigne un salami, souvent au porc.",
   "En alemán e italiano, peperoni es una verdura. En algunos envases la palabra designa un salami, a menudo con cerdo.",
   "In italiano e in tedesco i peperoni sono una verdura. Su alcune confezioni la parola indica un salame, spesso con carne di maiale.",
   "Em alemão e italiano, peperoni é um legume. Em algumas embalagens a palavra designa um salame, muitas vezes com carne de porco.",
   "In het Duits en Italiaans is peperoni een groente. Op sommige verpakkingen is het een salami, vaak met varkensvlees.",
   "Po niemiecku i włosku peperoni to warzywo. Na niektórych opakowaniach to słowo oznacza salami, często z wieprzowiną."],
  ["Ist mit „Peperoni“ in Ihrem Produkt das Gemüse oder eine Salami gemeint, und wenn Salami, von welchem Tier?",
   "Does “peperoni” in your product mean the vegetable or a salami, and if a salami, from which animal?",
   "Dans votre produit, « peperoni » désigne-t-il le légume ou un salami et, si c'est un salami, de quel animal\u00a0?",
   "¿«Peperoni» en su producto se refiere a la verdura o a un salami y, si es un salami, de qué animal?",
   "Nel vostro prodotto «peperoni» indica la verdura o un salame e, se è un salame, di quale animale?",
   "No vosso produto, «peperoni» refere-se ao legume ou a um salame e, se for um salame, de que animal?",
   "Is ‘peperoni’ in uw product de groente of een salami, en als het salami is, van welk dier?",
   "Czy „peperoni” w Państwa produkcie to warzywo czy salami, a jeśli salami, to z jakiego zwierzęcia?"]),
 "anis": (["anice"], ["plant", "alcohol"], "unclear", "ok_strict_unclear", "ok", "ok",
  ["Gewürz oder Likör (Anís)", "Spice or liqueur (anís)", "Épice ou liqueur (anís)", "Especia o licor (anís)", "Spezia o liquore (anice)",
   "Especiaria ou licor (anis)", "Specerij of likeur (anís)", "Przyprawa lub likier (anís)"],
  ["Das Wort steht auf Spanisch, Portugiesisch und Italienisch für das Gewürz und auch für einen Anisschnaps. Die Packung sagt nicht, was gemeint ist.",
   "In Spanish, Portuguese and Italian the word means the spice and also an aniseed spirit. The pack does not say which.",
   "En espagnol, en portugais et en italien, le mot désigne l'épice mais aussi un alcool à l'anis. L'emballage ne précise pas.",
   "La palabra puede referirse a la especia o al licor de anís. El envase no indica cuál es.",
   "La parola può indicare la spezia o un liquore all'anice. La confezione non lo precisa.",
   "A palavra pode referir-se à especiaria ou a um licor de anis. A embalagem não o indica.",
   "In het Spaans, Portugees en Italiaans is het woord de specerij, maar ook een anijsdrank. De verpakking zegt niet wat bedoeld is.",
   "Po hiszpańsku, portugalsku i włosku to słowo oznacza przyprawę, ale też wódkę anyżową. Opakowanie nie mówi, o co chodzi."],
  ["Ist mit „Anís“ in Ihrem Produkt das Gewürz oder ein Likör gemeint?", "Does “anís” in your product mean the spice or a liqueur?",
   "Dans votre produit, « anís » désigne-t-il l'épice ou une liqueur\u00a0?", "¿«Anís» en su producto se refiere a la especia o al licor?",
   "Nel vostro prodotto «anice» indica la spezia o un liquore?", "No vosso produto, «anis» refere-se à especiaria ou a um licor?",
   "Is ‘anís’ in uw product de specerij of een likeur?", "Czy „anís” w Państwa produkcie to przyprawa czy likier?"]),
}

# Fragen für Einträge, die bisher keine hatten: Bei strenger Einstellung und für koscher ist Essig aus Wein offen.
ASKS = {
 "winevinegar": ["Woraus wird der Essig in Ihrem Produkt gemacht, enthält er noch Alkohol, und steht er unter koscherer Aufsicht?",
  "What is the vinegar in your product made from, does it still contain alcohol, and is it under kosher supervision?",
  "À partir de quoi le vinaigre de votre produit est-il fabriqué, contient-il encore de l'alcool et est-il sous surveillance casher\u00a0?",
  "¿De qué está hecho el vinagre de su producto, contiene todavía alcohol y tiene supervisión kosher?",
  "Da che cosa è ricavato l'aceto del vostro prodotto, contiene ancora alcol ed è sotto controllo kosher?",
  "De que é feito o vinagre do vosso produto, ainda contém álcool e tem supervisão kosher?",
  "Waarvan is de azijn in uw product gemaakt, bevat hij nog alcohol en staat hij onder koosjer toezicht?",
  "Z czego zrobiony jest ocet w Państwa produkcie, czy zawiera jeszcze alkohol i czy podlega nadzorowi koszernemu?"],
}

# Berichtigte Gründe (K3), Reihenfolge wie LANGS in zusatzstoffe.py. `None` = keine Frage.
TEXTS = {
 "e1518": {
  "why": ["Trägerstoff aus Glycerin und Essigsäure. Das Glycerin kann aus Pflanzenöl, aus tierischem Fett oder chemisch hergestellt sein.",
          "Carrier made from glycerol and acetic acid. The glycerol can come from vegetable oil, animal fat or synthesis.",
          "Support à base de glycérol et d'acide acétique. Le glycérol peut provenir d'huile végétale, de graisse animale ou d'une synthèse chimique.",
          "Soporte a base de glicerina y ácido acético. La glicerina puede obtenerse de aceite vegetal, de grasa animal o por síntesis química.",
          "Supporto a base di glicerolo e acido acetico. Il glicerolo può essere ricavato da olio vegetale, da grasso animale o per sintesi chimica.",
          "Suporte feito de glicerol e ácido acético. O glicerol pode vir de óleo vegetal, de gordura animal ou de síntese química.",
          "Drager uit glycerol en azijnzuur. De glycerol kan uit plantaardige olie, uit dierlijk vet of chemisch gemaakt zijn.",
          "Nośnik z glicerolu i kwasu octowego. Glicerol może być wytwarzany z oleju roślinnego, z tłuszczu zwierzęcego lub chemicznie."],
  "ask": ["Woraus wird das Glycerin im Triacetin (E1518) in Ihrem Produkt gewonnen?", "What is the glycerol in the triacetin (E1518) in your product made from?",
          "À partir de quoi le glycérol de la triacétine (E1518) de votre produit est-il obtenu\u00a0?", "¿De qué se obtiene la glicerina de la triacetina (E1518) de su producto?",
          "Da che cosa è ricavato il glicerolo della triacetina (E1518) del Suo prodotto?", "A partir de que matéria-prima é obtido o glicerol da triacetina (E1518) do seu produto?",
          "Waaruit wordt de glycerol in de triacetine (E1518) in uw product gewonnen?", "Z czego pozyskiwany jest glicerol w triacetynie (E1518) w Państwa produkcie?"]},
}


def split(text):
    """Einträge aus einem mehrzeiligen Text mit „|“; jede Zeile endet auch ohne „|“ einen Eintrag."""
    return [cell.strip() for line in text.split("\n") for cell in line.split("|") if cell.strip()]


ALL_NAMES = sorted({name for text in NAMES.values() for name in split(text)})
ALL_KEYS = {id: split(text) for id, text in KEYS.items()}
