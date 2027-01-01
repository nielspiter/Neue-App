import Foundation

/// Wortlisten für `QuickFoods.read`, je Sprache. Nur ganze Wörter; ein Stern steht für jede Endung.
enum FoodLexicon {
    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Sprache → Kennung aus `QuickFoods.all` → Wörter.
    static let foods: [String: [String: String]] = [
        "de": [
            "oatb12": "haferdrink mit b12", "almondb12": "mandeldrink mit b12",
            "oatcalcium": "haferdrink mit calcium", "oatfortified": "haferdrink mit calcium und b12",
            "almondcalcium": "mandeldrink mit calcium", "almondfortified": "mandeldrink mit calcium und b12",
            "oats": "hafer, haferflocken, haferbrei, haferporridge, porridge, müsli, muesli, granola, overnight oats",
            "calciumplain": "drink mit calcium, pflanzendrink mit calcium, angereicherter drink, angereicherter pflanzendrink",
            "calciumdrink": "pflanzendrink mit calcium und b12, drink mit calcium und b12",
            "b12plain": "drink mit b12, pflanzendrink mit b12",
            "soydrink": "sojadrink, sojamilch, soja drink, soja milch",
            "oatdrink": "haferdrink, hafermilch, hafer drink, hafer milch",
            "almonddrink": "mandeldrink, mandelmilch, mandel drink, mandel milch",
            "soyyogurt": "sojajoghurt*, sojaghurt*, soja joghurt, joghurt aus soja, sojaskyr",
            "tofu": "tofu*, räuchertofu, seidentofu, naturtofu",
            "tempeh": "tempeh*", "seitan": "seitan*",
            "lentils": "linse, linsen*, dal, dhal, daal, tellerlinsen, belugalinsen, berglinsen",
            "chickpeas": "kichererbse*, falafel*",
            "hummus": "hummus*, humus, hommus",
            "beans": "bohne, bohnen*, kidneybohnen, sojabohnen, chili sin carne, chilli sin carne",
            "rice": "reis, basmatireis, vollkornreis, jasminreis, naturreis, reispfanne, risotto",
            "pasta": "nudel, nudeln, nudelsalat, vollkornnudeln, pasta, spaghetti, penne, fusilli, makkaroni, spirelli, tagliatelle",
            "bread": "brot, brote, brötchen, broetchen, vollkornbrot, vollkornbrötchen, roggenbrot, toast, toastbrot, toasts, semmel, semmeln, knäckebrot, baguette",
            "quinoa": "quinoa*", "millet": "hirse*", "potatoes": "kartoffel*, bratkartoffel*, pellkartoffel*, ofenkartoffel*, erdäpfel",
            "sweetpotato": "süßkartoffel*, suesskartoffel*, batate, bataten",
            "spinach": "spinat*, babyspinat, blattspinat", "kale": "grünkohl*, gruenkohl*",
            "broccoli": "brokkoli*, broccoli*", "carrot": "karotte*, möhre*, moehre*, mohrrübe*",
            "tomato": "tomate, tomaten*, kirschtomaten, cocktailtomaten", "avocado": "avocado*, guacamole",
            "banana": "banane, bananen*", "apple": "apfel, äpfel, aepfel", "orange": "orange, orangen",
            "walnuts": "walnuss, walnüsse*, walnuesse*, walnusskerne", "almonds": "mandel, mandeln, mandelmus, mandelblättchen, mandelsplitter",
            "peanuts": "erdnuss, erdnüsse*, erdnuesse*, erdnussbutter, erdnussmus",
            "pumpkinseeds": "kürbiskern*, kuerbiskern*", "linseeds": "leinsamen, leinsaat",
            "chia": "chia, chiasamen, chiapudding, chia samen", "tahini": "tahin, tahini, sesam, sesammus",
            "linseedoil": "leinöl, leinoel", "yeastplain": "hefeflocken, nährhefe, naehrhefe",
            "yeastflakes": "hefeflocken mit b12, nährhefe mit b12",
            "mineralwater": "mineralwasser, sprudelwasser", "iodsalt": "jodsalz, jodiertes salz, jodiertem salz",
            "seaweed": "nori*, wakame*, kombu*, kelp*, dulse, hijiki, arame, alge, algen, meeresalge, meeresalgen, algensalat, seetang, seegras, sushi*, maki, misosuppe mit algen"
        ],
        "en": [
            "oatb12": "oat drink with b12", "almondb12": "almond drink with b12",
            "oatcalcium": "oat drink with calcium", "oatfortified": "oat drink with calcium and b12",
            "almondcalcium": "almond drink with calcium", "almondfortified": "almond drink with calcium and b12",
            "oats": "oat, oats, oatmeal, porridge, muesli, granola, oatcake, oatcakes",
            "calciumplain": "drink with calcium, plant drink with calcium, plant milk with calcium, fortified plant milk, fortified plant drink, fortified milk",
            "calciumdrink": "plant milk with calcium and b12, plant drink with calcium and b12",
            "b12plain": "drink with b12, plant drink with b12, plant milk with b12",
            "soydrink": "soy milk, soy drink, soya milk, soya drink, soymilk",
            "oatdrink": "oat milk, oat drink, oatmilk", "almonddrink": "almond milk, almond drink",
            "soyyogurt": "soy yogurt, soy yoghurt, soya yogurt, soya yoghurt",
            "tofu": "tofu*", "tempeh": "tempeh*", "seitan": "seitan*",
            "lentils": "lentil*, dal, dhal, daal", "chickpeas": "chickpea*, chick pea*, garbanzo*, falafel*",
            "hummus": "hummus, houmous, humus", "beans": "bean, beans, kidney beans, black beans, butter beans, baked beans, edamame, bean chili, bean chilli",
            "rice": "rice, risotto", "pasta": "pasta, spaghetti, penne, noodle, noodles, macaroni, fusilli",
            "bread": "bread, toast, bagel, flatbread, sourdough", "quinoa": "quinoa", "millet": "millet",
            "potatoes": "potato, potatoes", "sweetpotato": "sweet potato, sweet potatoes, yam, yams",
            "spinach": "spinach", "kale": "kale", "broccoli": "broccoli", "carrot": "carrot, carrots",
            "tomato": "tomato, tomatoes, cherry tomatoes", "avocado": "avocado, avocados, guacamole", "banana": "banana, bananas",
            "apple": "apple, apples", "orange": "orange, oranges", "walnuts": "walnut, walnuts",
            "almonds": "almond, almonds, almond butter", "peanuts": "peanut, peanuts, peanut butter",
            "pumpkinseeds": "pumpkin seed, pumpkin seeds, pepita, pepitas",
            "linseeds": "linseed, linseeds, flax, flaxseed, flaxseeds, flax seeds", "chia": "chia, chia seeds, chia pudding",
            "tahini": "tahini, sesame, sesame seeds", "linseedoil": "linseed oil, flaxseed oil, flax oil",
            "yeastplain": "nutritional yeast, yeast flakes, nooch",
            "yeastflakes": "nutritional yeast with b12, yeast flakes with b12, fortified nutritional yeast, fortified yeast flakes",
            "mineralwater": "mineral water, sparkling water", "iodsalt": "iodised salt, iodized salt",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, arame, seaweed, seaweeds, algae, laver, sushi, maki"
        ],
        "fr": [
            "oatb12": "boisson à l'avoine à la b12", "almondb12": "boisson aux amandes à la b12",
            "oatcalcium": "boisson à l'avoine au calcium", "oatfortified": "boisson à l'avoine au calcium et à la b12",
            "almondcalcium": "boisson aux amandes au calcium", "almondfortified": "boisson aux amandes au calcium et à la b12",
            "oats": "avoine, flocons d'avoine, porridge, muesli, granola, gruau",
            "calciumplain": "boisson végétale au calcium, boisson végétale enrichie, boisson végétale enrichie en calcium, lait végétal enrichi, lait végétal au calcium, boisson enrichie en calcium",
            "calciumdrink": "boisson végétale enrichie en calcium et b12",
            "b12plain": "boisson végétale enrichie en b12, boisson végétale avec b12, lait végétal avec b12",
            "soydrink": "lait de soja, boisson au soja, boisson de soja, boisson soja, lait soja",
            "oatdrink": "lait d'avoine, boisson à l'avoine, boisson d'avoine, boisson avoine",
            "almonddrink": "lait d'amande, lait d'amandes, boisson aux amandes, boisson à l'amande, boisson d'amande, boisson amande",
            "soyyogurt": "yaourt au soja, yaourt de soja, yaourt soja, yogourt au soja, yaourts au soja",
            "tofu": "tofu", "tempeh": "tempeh", "seitan": "seitan", "lentils": "lentille*, dal, dahl, dhal",
            "chickpeas": "pois chiche, pois chiches, falafel, falafels", "hummus": "houmous, hummus, houmos",
            "beans": "haricot, haricots, haricots rouges, haricots blancs, haricots noirs, flageolets",
            "rice": "riz, risotto", "pasta": "pâtes, pasta, spaghetti, spaghettis, penne, nouille, nouilles, macaroni, macaronis",
            "bread": "pain, pains, baguette, tartine, tartines, toast, toasts, pain complet", "quinoa": "quinoa", "millet": "millet",
            "potatoes": "pomme de terre, pommes de terre, patate, patates", "sweetpotato": "patate douce, patates douces",
            "spinach": "épinard, épinards", "kale": "kale, chou kale, chou frisé", "broccoli": "brocoli, brocolis",
            "carrot": "carotte, carottes", "tomato": "tomate, tomates, tomates cerises", "avocado": "avocat, avocats, guacamole",
            "banana": "banane, bananes", "apple": "pomme, pommes", "orange": "orange, oranges",
            "walnuts": "noix, noix de grenoble, cerneaux de noix", "almonds": "amande, amandes, purée d'amande, purée d'amandes",
            "peanuts": "cacahuète, cacahuètes, cacahouète, cacahouètes, arachide, arachides, beurre de cacahuète, beurre de cacahuètes, beurre d'arachide",
            "pumpkinseeds": "graines de courge, graines de citrouille", "linseeds": "graines de lin, lin",
            "chia": "chia, graines de chia", "tahini": "tahini, tahin, sésame, purée de sésame, graines de sésame",
            "linseedoil": "huile de lin", "yeastplain": "levure maltée, levure nutritionnelle, levure alimentaire",
            "yeastflakes": "levure maltée avec b12, levure nutritionnelle avec b12, levure nutritionnelle enrichie en b12",
            "mineralwater": "eau minérale, eau gazeuse", "iodsalt": "sel iodé",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, algue, algues, varech, sushi, sushis, maki, makis"
        ],
        "es": [
            "oatb12": "bebida de avena con b12", "almondb12": "bebida de almendra con b12",
            "oatcalcium": "bebida de avena con calcio", "oatfortified": "bebida de avena con calcio y b12",
            "almondcalcium": "bebida de almendra con calcio", "almondfortified": "bebida de almendra con calcio y b12",
            "oats": "avena, copos de avena, porridge, gachas, muesli, granola",
            "calciumplain": "bebida vegetal con calcio, bebida vegetal enriquecida, leche vegetal con calcio, leche vegetal enriquecida, bebida con calcio",
            "calciumdrink": "bebida vegetal con calcio y b12",
            "b12plain": "bebida vegetal con b12, leche vegetal con b12",
            "soydrink": "leche de soja, bebida de soja, leche de soya, bebida de soya",
            "oatdrink": "leche de avena, bebida de avena", "almonddrink": "leche de almendra, leche de almendras, bebida de almendra, bebida de almendras",
            "soyyogurt": "yogur de soja, yogures de soja, yogurt de soja, yogur de soya",
            "tofu": "tofu", "tempeh": "tempeh, tempe", "seitan": "seitán", "lentils": "lenteja, lentejas, dal, dhal",
            "chickpeas": "garbanzo, garbanzos, falafel, falafels", "hummus": "hummus, humus",
            "beans": "alubia, alubias, judías, judías blancas, judías pintas, frijol, frijoles, habichuelas, porotos",
            "rice": "arroz, risotto, paella vegana", "pasta": "pasta, espagueti, espaguetis, macarrón, macarrones, fideos, tallarines",
            "bread": "pan, panes, tostada, tostadas, bocadillo, panecillo, pan integral", "quinoa": "quinoa, quinua", "millet": "mijo",
            "potatoes": "patata, patatas, papa, papas", "sweetpotato": "boniato, boniatos, batata, batatas, camote",
            "spinach": "espinaca, espinacas", "kale": "kale, col rizada", "broccoli": "brócoli, brécol",
            "carrot": "zanahoria, zanahorias", "tomato": "tomate, tomates, tomates cherry", "avocado": "aguacate, aguacates, palta, guacamole",
            "banana": "plátano, plátanos, banana, bananas", "apple": "manzana, manzanas", "orange": "naranja, naranjas",
            "walnuts": "nuez, nueces", "almonds": "almendra, almendras, crema de almendras",
            "peanuts": "cacahuete, cacahuetes, maní, crema de cacahuete, mantequilla de cacahuete, mantequilla de maní",
            "pumpkinseeds": "semillas de calabaza, pipas de calabaza", "linseeds": "lino, semillas de lino, linaza",
            "chia": "chía, semillas de chía", "tahini": "tahini, tahín, sésamo, semillas de sésamo, ajonjolí",
            "linseedoil": "aceite de lino, aceite de linaza", "yeastplain": "levadura nutricional, copos de levadura",
            "yeastflakes": "levadura nutricional con b12, copos de levadura con b12",
            "mineralwater": "agua mineral, agua con gas", "iodsalt": "sal yodada, sal iodada",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, alga, algas, sushi, maki, makis"
        ],
        "it": [
            "oatb12": "bevanda d'avena con b12", "almondb12": "bevanda di mandorla con b12",
            "oatcalcium": "bevanda d'avena con calcio", "oatfortified": "bevanda d'avena con calcio e b12",
            "almondcalcium": "bevanda di mandorla con calcio", "almondfortified": "bevanda di mandorla con calcio e b12",
            "oats": "avena, fiocchi d'avena, fiocchi di avena, porridge, muesli, granola",
            "calciumplain": "bevanda vegetale con calcio, bevanda vegetale arricchita, latte vegetale con calcio, latte vegetale arricchito",
            "calciumdrink": "bevanda vegetale con calcio e b12",
            "b12plain": "bevanda vegetale con b12, latte vegetale con b12",
            "soydrink": "latte di soia, bevanda di soia, bevanda alla soia",
            "oatdrink": "latte d'avena, latte di avena, bevanda d'avena, bevanda di avena, bevanda all'avena",
            "almonddrink": "latte di mandorla, latte di mandorle, bevanda di mandorle, bevanda alla mandorla, bevanda alle mandorle",
            "soyyogurt": "yogurt di soia, yogurt alla soia, yogurt soia", "tofu": "tofu", "tempeh": "tempeh", "seitan": "seitan",
            "lentils": "lenticchia, lenticchie, dal, dhal", "chickpeas": "cece, ceci, falafel, farinata", "hummus": "hummus, humus",
            "beans": "fagiolo, fagioli, borlotti, cannellini", "rice": "riso, risotto",
            "pasta": "pasta, spaghetti, penne, fusilli, maccheroni, rigatoni, tagliatelle, orecchiette",
            "bread": "pane, panino, panini, bruschetta, bruschette, toast, pane integrale, focaccia", "quinoa": "quinoa", "millet": "miglio",
            "potatoes": "patata, patate", "sweetpotato": "patata dolce, patate dolci, batata, batate",
            "spinach": "spinaci, spinacio, spinacino", "kale": "cavolo riccio, cavolo nero, kale", "broccoli": "broccolo, broccoli",
            "carrot": "carota, carote", "tomato": "pomodoro, pomodori, pomodorini, passata di pomodoro",
            "avocado": "avocado, guacamole", "banana": "banana, banane", "apple": "mela, mele", "orange": "arancia, arance",
            "walnuts": "noce, noci", "almonds": "mandorla, mandorle, crema di mandorle",
            "peanuts": "arachide, arachidi, burro di arachidi, burro d'arachidi, noccioline",
            "pumpkinseeds": "semi di zucca", "linseeds": "semi di lino, lino", "chia": "chia, semi di chia",
            "tahini": "tahina, tahini, tahin, sesamo, semi di sesamo", "linseedoil": "olio di lino, olio di semi di lino",
            "yeastplain": "lievito alimentare, lievito alimentare in scaglie, lievito nutrizionale",
            "yeastflakes": "lievito alimentare con b12, lievito alimentare in scaglie con b12",
            "mineralwater": "acqua minerale, acqua frizzante", "iodsalt": "sale iodato",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, alga, alghe, sushi, maki"
        ],
        "pt": [
            "oatb12": "bebida de aveia com b12", "almondb12": "bebida de amêndoa com b12",
            "oatcalcium": "bebida de aveia com cálcio", "oatfortified": "bebida de aveia com cálcio e b12",
            "almondcalcium": "bebida de amêndoa com cálcio", "almondfortified": "bebida de amêndoa com cálcio e b12",
            "oats": "aveia, flocos de aveia, papas de aveia, porridge, muesli, granola",
            "calciumplain": "bebida vegetal com cálcio, bebida vegetal enriquecida, leite vegetal com cálcio, leite vegetal enriquecido",
            "calciumdrink": "bebida vegetal com cálcio e b12",
            "b12plain": "bebida vegetal com b12, leite vegetal com b12",
            "soydrink": "leite de soja, bebida de soja", "oatdrink": "leite de aveia, bebida de aveia",
            "almonddrink": "leite de amêndoa, leite de amêndoas, bebida de amêndoa, bebida de amêndoas",
            "soyyogurt": "iogurte de soja, iogurtes de soja", "tofu": "tofu", "tempeh": "tempeh, tempê", "seitan": "seitan, seitã",
            "lentils": "lentilha, lentilhas, dal, dhal", "chickpeas": "grão de bico, grão, falafel, falafels", "hummus": "húmus, hummus, homus",
            "beans": "feijão, feijões, feijão preto, feijão vermelho, feijoada vegana", "rice": "arroz, risoto, risotto",
            "pasta": "massa, massas, esparguete, espaguete, macarrão, penne, fusilli",
            "bread": "pão, pães, torrada, torradas, pão integral, sandes, sanduíche", "quinoa": "quinoa, quinua", "millet": "milhete, painço, milho painço",
            "potatoes": "batata, batatas", "sweetpotato": "batata doce, batatas doces", "spinach": "espinafre, espinafres",
            "kale": "couve kale, couve frisada, kale, couve galega, couve", "broccoli": "brócolos, brócolis", "carrot": "cenoura, cenouras",
            "tomato": "tomate, tomates, tomate cereja", "avocado": "abacate, abacates, guacamole", "banana": "banana, bananas",
            "apple": "maçã, maçãs", "orange": "laranja, laranjas", "walnuts": "noz, nozes",
            "almonds": "amêndoa, amêndoas, manteiga de amêndoa", "peanuts": "amendoim, amendoins, manteiga de amendoim, pasta de amendoim",
            "pumpkinseeds": "sementes de abóbora, pevides de abóbora, pevides", "linseeds": "linhaça, sementes de linhaça",
            "chia": "chia, sementes de chia", "tahini": "tahini, tahine, sésamo, sementes de sésamo, gergelim",
            "linseedoil": "óleo de linhaça", "yeastplain": "levedura nutricional, flocos de levedura",
            "yeastflakes": "levedura nutricional com b12, flocos de levedura com b12",
            "mineralwater": "água mineral, água com gás", "iodsalt": "sal iodado",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, alga, algas, sushi, maki"
        ],
        "nl": [
            "oatb12": "haverdrink met b12", "almondb12": "amandeldrink met b12",
            "oatcalcium": "haverdrink met calcium", "oatfortified": "haverdrink met calcium en b12",
            "almondcalcium": "amandeldrink met calcium", "almondfortified": "amandeldrink met calcium en b12",
            "oats": "haver, havermout, havermoutpap, havervlokken, porridge, muesli, granola",
            "calciumplain": "plantaardige drink met calcium, verrijkte plantaardige drink, plantaardige melk met calcium, verrijkte plantaardige melk, drink met calcium",
            "calciumdrink": "plantaardige drink met calcium en b12",
            "b12plain": "plantaardige drink met b12, plantaardige melk met b12",
            "soydrink": "sojadrink, sojamelk, soja drink, soja melk", "oatdrink": "haverdrink, havermelk, haver drink, haver melk",
            "almonddrink": "amandeldrink, amandelmelk, amandel drink, amandel melk", "soyyogurt": "sojayoghurt, sojayogurt, soja yoghurt, sojakwark",
            "tofu": "tofu*", "tempeh": "tempeh, tempé", "seitan": "seitan", "lentils": "linze, linzen*, dal, dhal, dahl",
            "chickpeas": "kikkererwt*, falafel*", "hummus": "hummus, hoemoes, humus",
            "beans": "boon, bonen, bonenschotel, kidneybonen, witte bonen, zwarte bonen, bruine bonen, chili sin carne",
            "rice": "rijst, zilvervliesrijst, basmatirijst, risotto", "pasta": "pasta, spaghetti, penne, macaroni, noedels, fusilli, volkorenpasta",
            "bread": "brood, broodje, broodjes, boterham, boterhammen, toast, volkorenbrood, roggebrood", "quinoa": "quinoa", "millet": "gierst",
            "potatoes": "aardappel, aardappelen, aardappels, aardappelpuree", "sweetpotato": "zoete aardappel, zoete aardappelen, zoete aardappels, bataat",
            "spinach": "spinazie", "kale": "boerenkool*", "broccoli": "broccoli", "carrot": "wortel, wortels, worteltjes, wortelen",
            "tomato": "tomaat, tomaten, tomatensaus, cherrytomaten, tomaatjes", "avocado": "avocado, avocado's, guacamole", "banana": "banaan, bananen",
            "apple": "appel, appels", "orange": "sinaasappel, sinaasappels, sinaasappelen", "walnuts": "walnoot, walnoten",
            "almonds": "amandel, amandelen, amandelpasta", "peanuts": "pinda, pinda's, pindakaas",
            "pumpkinseeds": "pompoenpit, pompoenpitten", "linseeds": "lijnzaad", "chia": "chia, chiazaad, chiapudding",
            "tahini": "tahin, tahini, tahine, sesam, sesamzaad, sesampasta", "linseedoil": "lijnzaadolie, lijnolie",
            "yeastplain": "edelgistvlokken, gistvlokken, voedingsgist", "yeastflakes": "edelgistvlokken met b12, gistvlokken met b12",
            "mineralwater": "mineraalwater, spa rood, bruiswater", "iodsalt": "gejodeerd zout, jodiumzout, jozo zout",
            "seaweed": "nori*, wakame*, kombu, kelp, dulse, hijiki, zeewier*, alg, algen, sushi, maki"
        ],
        "pl": [
            "oatb12": "napój owsiany z b12", "almondb12": "napój migdałowy z b12",
            "oatcalcium": "napój owsiany z wapniem", "oatfortified": "napój owsiany z wapniem i b12",
            "almondcalcium": "napój migdałowy z wapniem", "almondfortified": "napój migdałowy z wapniem i b12",
            "oats": "owies, owsiank*, płatki owsiane, płatkami owsianymi, płatków owsianych, porridge, musli, granol*",
            "calciumplain": "napój roślinny z wapniem, napojem roślinnym z wapniem, wzbogacany napój roślinny, mleko roślinne z wapniem, mlekiem roślinnym z wapniem",
            "calciumdrink": "napój roślinny z wapniem i b12",
            "b12plain": "napój roślinny z b12, napojem roślinnym z b12, mleko roślinne z b12, mlekiem roślinnym z b12",
            "soydrink": "napój sojowy, napojem sojowym, napoju sojowego, mleko sojowe, mlekiem sojowym, mleka sojowego",
            "oatdrink": "napój owsiany, napojem owsianym, napoju owsianego, mleko owsiane, mlekiem owsianym, mleka owsianego",
            "almonddrink": "napój migdałowy, napojem migdałowym, napoju migdałowego, mleko migdałowe, mlekiem migdałowym, mleka migdałowego",
            "soyyogurt": "jogurt sojowy, jogurtem sojowym, jogurtu sojowego", "tofu": "tofu", "tempeh": "tempeh, tempehem", "seitan": "seitan*",
            "lentils": "soczewic*, dal, dhal, dahl", "chickpeas": "ciecierzyc*, cieciork*, falafel*", "hummus": "hummus*, humus*",
            "beans": "fasola, fasolą, fasolę, fasoli, czerwona fasola, czarna fasola, biała fasola", "rice": "ryż, ryżem, ryżu, risotto",
            "pasta": "makaron*, spaghetti, penne, kluski", "bread": "chleb*, bułk*, tost, tosty, tostem, kanapk*, pieczyw*, bagietk*",
            "quinoa": "quinoa, quinoą, komosa ryżowa, komosą ryżową, komosy ryżowej", "millet": "kasza jaglana, kaszą jaglaną, kaszy jaglanej, kaszę jaglaną, jaglank*, proso",
            "potatoes": "ziemniak*", "sweetpotato": "batat, bataty, batatem, batatami, batatów, słodki ziemniak, słodkie ziemniaki",
            "spinach": "szpinak*", "kale": "jarmuż*", "broccoli": "brokuł*", "carrot": "marchew*, marchewk*", "tomato": "pomidor*",
            "avocado": "awokado, avocado, guacamole", "banana": "banan, banany, bananem, bananami, banana", "apple": "jabłko, jabłka, jabłkiem, jabłkami",
            "orange": "pomarańcz*", "walnuts": "orzech włoski, orzechy włoskie, orzechami włoskimi, orzechów włoskich",
            "almonds": "migdał, migdały, migdałami, migdałów, masło migdałowe, masłem migdałowym",
            "peanuts": "orzeszki ziemne, orzeszkami ziemnymi, orzechy ziemne, masło orzechowe, masłem orzechowym, masła orzechowego, fistaszk*",
            "pumpkinseeds": "pestki dyni, pestkami dyni, pestek dyni", "linseeds": "siemię lniane, siemieniem lnianym, siemienia lnianego, len",
            "chia": "chia, nasiona chia, nasionami chia", "tahini": "tahini, tahina, sezam, sezamem, pasta sezamowa, pastą sezamową",
            "linseedoil": "olej lniany, olejem lnianym, oleju lnianego", "yeastplain": "płatki drożdżowe, płatkami drożdżowymi, płatków drożdżowych",
            "yeastflakes": "płatki drożdżowe z b12, płatkami drożdżowymi z b12",
            "mineralwater": "woda mineralna, wodą mineralną, wody mineralnej, woda gazowana", "iodsalt": "sól jodowana, solą jodowaną, soli jodowanej",
            "seaweed": "nori, wakame, kombu, kelp, dulse, hijiki, algi, alga, algami, algą, alg, glony, glonami, glonów, wodorost*, sushi, maki"
        ]
    ]

    /// Klingt wie ein Lebensmittel der Tabelle, ist aber keines: wird genannt, nicht gerechnet.
    static let lookalikes: [String: String] = [
        "de": "kaffeebohne*, kakaobohne*, grüne* bohne*, gruene* bohne*, stangenbohne*, buschbohne*, prinzessbohne*, brechbohne*, bohnenkaffee, apfelessig, orangensaft, hafer joghurt, hafer sahne, mandel joghurt, kokos joghurt",
        "en": "coffee bean, coffee beans, cocoa beans, vanilla bean, green bean, green beans, string beans, runner beans, jelly beans, orange juice, apple juice, apple cider vinegar",
        "fr": "haricots verts, haricot vert, noix de coco, noix de cajou, noix de muscade, noix de pécan, jus d'orange, jus de pomme, vinaigre de cidre",
        "es": "judías verdes, judía verde, alubias verdes, habichuelas verdes, porotos verdes, nuez moscada, zumo de naranja, zumo de manzana, nueces de brasil",
        "it": "fagiolini, fagiolino, noce moscata, noce di cocco, noci di cocco, succo d'arancia, succo di mela",
        "pt": "feijão verde, feijões verdes, noz moscada, sumo de laranja, sumo de maçã, suco de laranja, noz de coco",
        "nl": "sperziebonen, sperzieboon, snijbonen, groene bonen, groene boon, koffiebonen, cacaobonen, sinaasappelsap, appelsap",
        "pl": "fasolka szparagowa, fasolką szparagową, fasolki szparagowej, fasolkę szparagową, zielona fasolka, zielonej fasolki, zieloną fasolką, zieloną fasolkę, sok pomarańczowy, sok jabłkowy"
    ]

    /// Tierisches, bei dem die App nachfragt.
    static let animals: [String: String] = [
        "de": "butter, butterbrot, käse*, kaese*, frischkäse, schafskäse, ziegenkäse, hüttenkäse, parmesan, mozzarella, feta, gouda, ricotta, quark, magerquark, skyr, joghurt*, jogurt*, naturjoghurt, milch, kuhmilch, vollmilch, buttermilch, milchreis, milchkaffee, sahne*, schlagsahne, schmand, creme fraiche, molke*, honig*, ei, eier*, rührei*, spiegelei*, omelett*, mayonnaise, mayo, fleisch*, hackfleisch, rind*, schwein*, huhn, hühner*, hähnchen*, pute*, schinken*, speck*, salami, wurst*, würstchen, bratwurst, schnitzel, steak, burger mit fleisch, fisch*, lachs*, thunfisch*, garnele*, shrimps, sardelle*, gelatine, gulasch, döner, knochenbrühe, *käse, *kaese, *wurst, *würste, *würstchen, *milch, *fleisch, *schinken, *speck, *joghurt, *jogurt, *quark, *sahne, *butter, *lachs, *huhn, *hähnchen",
        "en": "butter, cheese, cheeses, cheddar, parmesan, mozzarella, feta, ricotta, cottage cheese, cream cheese, cream, yogurt, yoghurt, milk, whey, honey, egg, eggs, omelette, omelet, mayonnaise, mayo, meat, beef, pork, chicken, turkey, ham, bacon, sausage, sausages, salami, steak, lamb, fish, salmon, tuna, shrimp, prawns, anchovies, gelatine, gelatin, custard, latte",
        "fr": "beurre, fromage, fromages, parmesan, mozzarella, feta, gruyère, emmental, camembert, chèvre, ricotta, fromage blanc, crème, crème fraîche, yaourt, yaourts, yogourt, lait, lactosérum, miel, oeuf, œuf, œufs, omelette, mayonnaise, viande, boeuf, bœuf, porc, poulet, dinde, jambon, lardon, lardons, bacon, saucisse, saucisses, saucisson, steak, agneau, poisson, saumon, thon, crevette, crevettes, anchois, gélatine",
        "es": "mantequilla, queso, quesos, parmesano, mozzarella, feta, requesón, nata, yogur, yogures, yogurt, leche, suero de leche, miel, huevo, huevos, tortilla, mayonesa, carne, ternera, cerdo, pollo, pavo, jamón, beicon, bacon, salchicha, salchichas, chorizo, filete, cordero, pescado, salmón, atún, gambas, anchoas, gelatina",
        "it": "burro, formaggio, formaggi, parmigiano, grana, mozzarella, feta, ricotta, pecorino, gorgonzola, panna, yogurt, latte, siero di latte, miele, uovo, uova, frittata, maionese, carne, manzo, maiale, pollo, tacchino, prosciutto, pancetta, salsiccia, salsicce, salame, bistecca, agnello, pesce, salmone, tonno, gamberi, gamberetti, acciughe, gelatina, cappuccino",
        "pt": "manteiga, queijo, queijos, parmesão, mozarela, mozzarella, feta, requeijão, natas, creme de leite, iogurte, iogurtes, leite, soro de leite, mel, ovo, ovos, omelete, maionese, carne, vaca, porco, frango, peru, presunto, fiambre, bacon, salsicha, salsichas, chouriço, bife, borrego, peixe, salmão, atum, bacalhau, camarão, camarões, anchovas, gelatina",
        "nl": "boter, kaas*, geitenkaas, roomkaas, parmezaan, mozzarella, feta, ricotta, kwark, skyr, yoghurt, yogurt, melk, karnemelk, room, slagroom, wei, honing, ei, eieren, roerei, omelet, mayonaise, mayo, vlees, rundvlees, gehakt, varkensvlees, kip*, kalkoen, ham, spek, worst, worstjes, salami, biefstuk, lam, vis, zalm, tonijn, garnalen, ansjovis, gelatine, *kaas, *worst, *melk, *vlees, *yoghurt, *boter, *zalm",
        "pl": "masło, masłem, masła, ser, serem, sera, sery, serek, serkiem, parmezan*, mozzarell*, feta, fetą, twaróg, twarogiem, śmietan*, jogurt*, kefir*, mleko, mlekiem, mleka, serwatk*, miód, miodem, miodu, jajko, jajka, jajkiem, jajkami, jajecznic*, omlet*, majonez*, mięso, mięsem, wołowin*, wieprzowin*, kurczak*, indyk*, szynk*, boczek, boczkiem, kiełbas*, salami, stek, jagnięcin*, ryba, rybą, ryby, łosoś, łososiem, tuńczyk*, krewetk*, żelatyn*"
    ]

    /// Zusammensetzungen, die nur so enden wie etwas Tierisches („*milch“, „*käse“). Geprüft wird der Wortanfang.
    static let plantStems: [String: String] = [
        "de": "vegan vegi vegg pflanz soja hafer mandel kokos cashew reismilch reisdrink erbsenmilch lupinen süßlupinen erdnuss haselnuss nussmilch walnussmilch macadamia pistazienmilch tofu räuchertofu seitan tempeh jackfruit hanf dinkelmilch getreidemilch hirsemilch sesammilch mohnmilch quinoamilch kakaobutter sheabutter apfelbutter fruchtfleisch karottenlachs möhrenlachs sonnenmilch",
        "en": "peanut almond cashew hazelnut nutbutter cocoa shea applebutter",
        "nl": "vega plant soja haver amandel kokos cashew rijstmelk erwtenmelk lupine pinda hazelnoot noten tofu seitan tempeh jackfruit hennep speltmelk gerstemelk cacaoboter sheaboter vruchtvlees wortelzalm"
    ]

    /// Direkt neben einem tierischen Wort machen sie daraus die pflanzliche Sorte, auch bei Fleisch, Fisch und Ei.
    static let plantWords: [String: String] = [
        "de": "vegan* pflanzlich* falscher", "en": "vegan plant nondairy", "fr": "vegan* végan* végétal végétale végétaux végétales végétalien*",
        "es": "vegan* vegetal", "it": "vegan* vegetale", "pt": "vegan* vegetal", "nl": "vegan* plantaardig*", "pl": "wegańsk* roślinn*"
    ]
    /// Gilt neben Milchigem und neben Ersatz wie Wurst; „Lachs Soja“ ist dagegen Lachs mit Sojasoße.
    static let soyWords: [String: String] = [
        "de": "soja", "en": "soy soya", "fr": "soja", "es": "soja soya", "it": "soia", "pt": "soja", "nl": "soja", "pl": "sojow*"
    ]
    /// Gilt nur neben Ersatz wie Wurst und Schnitzel („Tofu Wurst“, „saucisse de tofu“).
    static let mockWords: [String: String] = [
        "de": "tofu seitan tempeh lupinen", "en": "tofu seitan tempeh", "fr": "tofu seitan tempeh lupin", "es": "tofu seitán tempeh",
        "it": "tofu seitan tempeh lupini", "pt": "tofu seitan tempeh", "nl": "tofu seitan tempeh lupine", "pl": "tofu seitan* tempeh"
    ]

    /// Tierische Wörter, zu denen es einen Pflanzenersatz gibt. Was hier fehlt (Hähnchen, Lachs, Ei, Honig), braucht ein Wort wie „vegan“.
    static let animalKinds: [String: String] = [
        "milk": "milch milk lait leche latte leite melk mleko mlekiem mleka cappuccino",
        "yogurt": "joghurt jogurt yogurt yoghurt yaourt yaourts yogourt yogur yogures yogurt iogurte iogurtes jogurtu jogurtem jogurty",
        "cream": "sahne schlagsahne cream crème nata natas panna room slagroom śmietan*",
        "cheese": "käse kaese frischkäse cheese cheeses cheddar parmesan mozzarella feta ricotta gouda camembert fromage fromages gruyère emmental queso quesos parmesano formaggio formaggi parmigiano queijo queijos parmesão mozarela kaas roomkaas parmezaan ser serem sera sery serek serkiem parmezan* mozzarell*",
        "butter": "butter beurre mantequilla burro manteiga boter masło masłem masła",
        "dairy": "quark magerquark skyr schmand kwark requesón requeijão twaróg twarogiem kefir* cottage",
        "mock": "wurst würstchen bratwurst schnitzel steak fleisch hackfleisch gulasch döner salami mayonnaise mayo sausage sausages meat saucisse saucisses saucisson viande salchicha salchichas carne filete mayonesa salsiccia salsicce bistecca maionese salsicha salsichas bife worst worstjes vlees gehakt biefstuk mayonaise kiełbas* mięso mięsem stek majonez*"
    ]

    /// Ganze Wörter direkt daneben, aus denen dieser Ersatz gemacht wird: „Hafer Milch“, „cashew cheese“, „mleko kokosowe“. „Haferflocken Milch“ nicht.
    static let plantBases: [String: [String: String]] = [
        "de": ["milk": "hafer mandel kokos cashew reis erbsen lupinen nuss erdnuss haselnuss hanf dinkel", "yogurt": "hafer mandel kokos cashew lupinen",
               "cream": "hafer mandel kokos cashew", "cheese": "mandel cashew nuss", "butter": "mandel cashew nuss erdnuss kokos kakao"],
        "en": ["milk": "oat almond coconut cashew rice pea peanut nut hazelnut hemp", "yogurt": "oat almond coconut cashew",
               "cream": "oat almond coconut cashew", "cheese": "almond coconut cashew nut", "butter": "almond coconut cashew peanut nut hazelnut cocoa shea apple"],
        "nl": ["milk": "haver amandel kokos cashew rijst erwten pinda noten hazelnoot hennep", "yogurt": "haver amandel kokos cashew",
               "cream": "haver amandel kokos cashew", "cheese": "amandel cashew noten pinda", "butter": "amandel cashew noten pinda kokos cacao"],
        "pl": ["milk": "owsiane owsianego owsianym migdałow* kokosow* ryżow* grochowe grochowego grochowym orzechow*",
               "yogurt": "owsiany owsianego owsianym migdałow* kokosow*", "cream": "owsiana owsianej owsianą migdałow* kokosow*",
               "cheese": "migdałow* orzechow*", "butter": "migdałow* orzechow* kokosow* kakaow*"]
    ]

    /// Dasselbe mit „von“ dazwischen: „lait d'avoine“, „mleko z nerkowców“.
    static let plantSources: [String: String] = [
        "fr": "avoine amande amandes coco cajou riz pois cacahuète cacahuètes cacao noisette noisettes noix karité chanvre épeautre",
        "es": "avena almendra almendras coco anacardo anacardos arroz guisante guisantes cacahuete cacahuetes cacao avellana avellanas nuez nueces",
        "it": "avena mandorla mandorle cocco anacardi riso piselli arachidi cacao nocciola nocciole noci",
        "pt": "aveia amêndoa amêndoas coco caju arroz ervilha ervilhas amendoim cacau avelã avelãs nozes",
        "pl": "nerkowców migdałów orzechów kokosa owsa ryżu"
    ]
    static let ofWords: [String: String] = [
        "en": "of", "fr": "de du des d", "es": "de del", "it": "di del della d", "pt": "de do da dos das", "nl": "van", "pl": "z ze"
    ]

    /// Algenöl ist keine Jodquelle und löst keinen Algen-Hinweis aus.
    static let algaeOil: [String: String] = [
        "de": "algenöl*, algenoel*, algen öl", "en": "algae oil, algal oil", "fr": "huile d'algue, huile d'algues",
        "es": "aceite de alga, aceite de algas", "it": "olio di alga, olio di alghe", "pt": "óleo de alga, óleo de algas",
        "nl": "algenolie, algen olie", "pl": "olej z alg, olejem z alg, oleju z alg"
    ]

    /// Zusätze neben einem Drink („Hafermilch mit Calcium und B12“), siehe `DrinkExtras`.
    static let calcium = "calcium kalzium calcio cálcio wapń wapniem wapnia wapniu wapno"
    static let enriched: [String: String] = [
        "de": "angereichert*", "en": "fortified enriched", "fr": "enrichi*", "es": "enriquecid* fortificad*", "it": "arricchit* fortificat*",
        "pt": "enriquecid* fortificad*", "nl": "verrijkt*", "pl": "wzbogacan* wzbogacon*"
    ]
    /// Womit ein Zusatz angehängt wird; danach darf ein „und“ zum nächsten Zusatz führen.
    static let joins: [String: String] = [
        "de": "mit plus inkl inklusive", "en": "with plus added", "fr": "avec au en à", "es": "con en", "it": "con al di",
        "pt": "com em", "nl": "met", "pl": "z ze w o"
    ]
    static let ands: [String: String] = [
        "de": "und sowie", "en": "and", "fr": "et", "es": "y e", "it": "e ed", "pt": "e", "nl": "en", "pl": "i oraz"
    ]
    static let vitamins = "vitamin* witamin* d d2 d3 b2 extra zugesetztem viel added"
    /// Folgt eines davon, ist die Tablette gemeint und nicht der Drink.
    static let pills = "tablet* pille* pill pills kapsel* capsul* kapsul* cápsula* comprim* compress* tropfen drops gouttes gotas gocce druppels krople supplement* suplement* präparat* preparat* integrator* pastill* pastylk* lutsch* kautablette* zuigtablet* lozenge* gummi* spray* sprays aerozol* " +
        "pulver* powder* poudre polvo polvere pó poeder* prosz* ampull* ampuł* ampolla* spritze* injektion* injection* inyecci* iniezion* injeç* injectie* zastrzyk*"

    static let negations: [String: String] = [
        "de": "ohne kein keine keinen keinem statt", "en": "without not instead", "fr": "sans pas", "es": "sin", "it": "senza",
        "pt": "sem", "nl": "zonder geen", "pl": "bez zamiast"
    ]

    /// Kleine Wörter zwischen zwei anderen.
    static let links: [String: String] = [
        "de": "der die das den dem ein eine einen einem", "en": "a an the of any", "fr": "de du des d la le les l au aux à un une",
        "es": "de del la el los las un una al", "it": "di del della d il la lo i gli le al alla all un una",
        "pt": "de do da dos das o a os as um uma", "nl": "de het een van", "pl": "z ze"
    ]

    /// Häufige Wörter, die nichts Vergessenes sind.
    static let ordinary: [String: String] = [
        "de": "mit und oder auf dazu etwas viel wenig glas tasse teller schüssel portion scheibe scheiben stück esslöffel teelöffel gramm heute morgen mittag abend abends morgens mittags frühstück mittagessen abendessen snack frisch frische gebraten gekocht nur noch dann wasser tee kaffee salz pfeffer öl gewürze suppe salat pfanne curry bowl brei eintopf auflauf selbst gemacht calcium vitamin",
        "en": "with and some cup glass bowl plate slice slices piece pieces handful tablespoon teaspoon grams today morning evening breakfast lunch dinner snack fresh fried cooked grilled baked roasted steamed only plus little lot water tea coffee salt pepper oil spices soup salad stew curry homemade calcium vitamin for from then",
        "fr": "avec et ou sur dans un une tasse verre bol assiette tranche tranches morceau poignée cuillère soupe café gramme grammes matin midi soir petit déjeuner dîner goûter frais fraîche cuit cuite grillé poêlé peu beaucoup eau thé sel poivre huile épices salade curry maison calcium vitamine quelques",
        "es": "con y o en taza vaso bol plato rebanada rebanadas trozo puñado cucharada cucharadita gramos hoy mañana tarde noche desayuno comida cena merienda fresco fresca cocido cocida asado frito poco mucho agua té café sal pimienta aceite especias sopa ensalada curry casero calcio vitamina algo unos unas",
        "it": "con e o su tazza bicchiere ciotola piatto fetta fette pezzo manciata cucchiaio cucchiaino grammi oggi mattina sera colazione pranzo cena spuntino fresco fresca freschi cotto cotta fritto poco molto acqua tè caffè sale pepe olio spezie zuppa insalata curry casa calcio vitamina qualche",
        "pt": "com e ou em no na chávena xícara copo tigela prato fatia fatias pedaço punhado colher sopa chá gramas hoje manhã tarde noite almoço jantar lanche pequeno fresco fresca cozido cozida grelhado frito pouco muito água café sal pimenta azeite óleo especiarias salada caril caseiro cálcio vitamina alguns algumas",
        "nl": "met en of op kop kopje glas kom bord snee sneetje plak stuk handje eetlepel theelepel gram vandaag ochtend middag avond ontbijt lunch avondeten snack vers verse gebakken gekookt gegrild beetje veel water thee koffie zout peper olie kruiden soep salade curry zelfgemaakt calcium vitamine wat",
        "pl": "z ze i oraz lub na do w filiżanka szklanka miska talerz kromka kromki kawałek garść łyżka łyżeczka gram gramów dzisiaj rano wieczorem śniadanie obiad kolacja przekąska świeży świeże gotowany gotowane smażone pieczone trochę dużo woda herbata kawa sól pieprz olej przyprawy zupa sałatka curry domowe wapń witamina"
    ]

    /// Muster aller Lebensmittel, längste zuerst. Einmal je Sprachpaar gebaut.
    static func sorted(_ codes: [String]) -> [(food: QuickFood, pattern: FoodWords.Pattern)] {
        let key = codes.joined(separator: "+")
        lock.lock()
        defer { lock.unlock() }
        if let known = cache[key] { return known }
        var out: [(food: QuickFood, pattern: FoodWords.Pattern)] = []
        for code in codes {
            for food in QuickFoods.all {
                for pattern in FoodWords.patterns(foods[code]?[food.id] ?? "") { out.append((food, pattern)) }
            }
        }
        func length(_ pattern: FoodWords.Pattern) -> Int { pattern.reduce(0) { $0 + $1.count } }
        out.sort { a, b in a.pattern.count == b.pattern.count ? length(a.pattern) > length(b.pattern) : a.pattern.count > b.pattern.count }
        cache[key] = out
        return out
    }

    private static let lock = NSLock()
    private static var cache: [String: [(food: QuickFood, pattern: FoodWords.Pattern)]] = [:]
}
