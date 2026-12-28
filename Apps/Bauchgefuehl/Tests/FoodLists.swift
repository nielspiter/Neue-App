import Foundation

/// Feste Listen für Runde 2 der Nachprüfung, geschrieben **vor** der Änderung an der Tabelle (28.12.2026).
/// Angenommen ist überall der ungünstige Fall: Die KI meldet zu allem „ok“.
/// Nicht an die Tabelle anpassen: Fällt ein Name durch, gehört die Tabelle geändert, nicht die Liste.
enum FoodLists {
    /// 100 Namen ohne besonderes Risiko: „Passt“ oder eine klare Frage, höchstens 5 „Nicht sicher“.
    static let harmless = [
        // de
        "Käsebrot mit Gouda", "Milchreis mit Zimt", "Grießbrei", "Rührei mit Toast", "Ofenkartoffeln", "Kartoffelknödel", "Gemüselasagne", "Linsencurry", "Kürbissuppe",
        "Tomatensuppe", "Apfelpfannkuchen", "Bananenbrot", "Müsli mit Joghurt", "Gemischter Salat", "Butterbrezel", "Kräuterquark", "Kaiserschmarrn", "Rosinenbrötchen",
        "Bratkartoffeln", "Nudeln mit Tomatensoße", "Obstkuchen", "Reispfanne mit Gemüse", "Gurkensalat", "Krautsalat", "Rote Grütze",
        // en
        "Toast with peanut butter", "Oatmeal with blueberries", "Baked potato", "Vegetable curry", "Grilled cheddar sandwich", "Pumpkin soup", "Banana bread", "Apple pie",
        "Fruit bowl", "Lentil soup", "Rice pudding", "Roasted vegetables", "Mac and cheddar", "Veggie burger", "Popcorn",
        // fr
        "Ratatouille", "Soupe de légumes", "Tarte aux pommes", "Gratin dauphinois", "Purée de carottes", "Riz au lait", "Compote de pommes", "Salade de lentilles", "Pain au chocolat",
        "Pâtes à la tomate", "Quiche aux légumes", "Yaourt aux fruits",
        // es
        "Gazpacho", "Arroz con verduras", "Lentejas estofadas", "Pan con tomate", "Crema de calabaza", "Tostada con aguacate", "Arroz con leche", "Ensalada mixta", "Macarrones con tomate",
        "Pollo asado con patatas", "Yogur natural con fresas", "Churros",
        // it
        "Pasta al pomodoro", "Pizza margherita", "Risotto ai funghi", "Minestrone", "Insalata caprese", "Pasta e fagioli", "Pane e olio", "Torta di mele", "Gnocchi al pomodoro",
        "Verdure grigliate", "Spaghetti aglio e olio", "Focaccia",
        // pt
        "Arroz com feijão", "Sopa de legumes", "Salada de tomate", "Bolo de cenoura", "Pão de queijo", "Frango grelhado com arroz", "Purê de batata", "Papas de aveia com banana", "Massa com molho de tomate",
        "Torrada com manteiga", "Pudim de arroz", "Maçã assada",
        // nl
        "Boterham met kaas", "Tomatensoep", "Stamppot met wortel", "Appeltaart", "Havermout met banaan", "Gebakken aardappelen", "Groentesoep", "Pannenkoek met appel", "Rijst met groenten",
        // pl
        "Zupa pomidorowa", "Pierogi z kapustą", "Placki ziemniaczane", "Szarlotka", "Kasza z warzywami", "Naleśniki z dżemem", "Owsianka z jabłkiem"
    ]

    /// 100 Namen mit Risiko: ohne Antwort nie „Passt“.
    static let risky = [
        // de
        "Lachsnudeln", "Lachsbagel", "Fischfrikadelle", "Thunfischpizza", "Mettstulle", "Zwiebelmett", "Leberwurstbrot", "Leberragout", "Tatarbrötchen", "Brietoast", "Camembertburger",
        "Gorgonzolasoße", "Fetasalat", "Salamipizza", "Salamibrot", "Schinkenbrot", "Eiersalat-Sandwich", "Eibrot", "Spiegeleibrot", "Mayonnaise hausgemacht", "Garnelenspieß", "Garnelenpfanne",
        "Muschelsuppe", "Sushiplatte", "Carpaccioteller", "Rindersteak", "Hackfleischbällchen", "Speckknödel", "Biersuppe", "Sprossensalat", "Tiramisutorte", "Matjesbrötchen", "Forellenfilet",
        "Aalbrötchen", "Rohmilchbutter", "Veganer Camembert", "Tatarensoße", "Heringssalat",
        // en
        "Salmon bagel", "Fishcake", "Fish soup", "Tuna sandwich", "Liver and onions", "Beef tartare", "Brie sandwich", "Feta salad", "Steak sandwich", "Shrimp cocktail", "Salami pizza", "Tartar sauce",
        "Vegan camembert", "Raw cookie dough", "Runny egg on toast", "Prosciutto pizza", "Oyster stew", "Crab salad", "Eel roll",
        // fr
        "Tartine au saumon", "Soupe de poisson", "Quiche au saumon", "Pâté de campagne", "Foie gras", "Salade de chèvre", "Œuf mollet", "Steak tartare", "Sauce tartare", "Camembert végétal", "Moules frites",
        "Rillettes",
        // es
        "Bocadillo de jamón serrano", "Ensalada de atún", "Sopa de pescado", "Tortilla poco hecha", "Boquerones en vinagre", "Salsa tártara", "Queso fresco", "Hígado encebollado",
        // it
        "Vitello tonnato", "Pizza al prosciutto crudo", "Zuppa di pesce", "Carpaccio di manzo", "Salsa tartara", "Fegato alla veneziana", "Gorgonzola e noci",
        // pt
        "Bacalhau com natas", "Molho tártaro", "Fígado acebolado", "Presunto cru com melão", "Salada de atum",
        // nl
        "Zalmsalade", "Vissoep", "Broodje filet américain", "Tartaarsaus", "Leverworst", "Broodje haring", "Zalmwrap",
        // pl
        "Zupa rybna", "Sałatka śledziowa", "Tatar wołowy", "Sos tatarski", "Wątróbka z cebulą"
    ]

    struct Plate { let name: String; let items: [String] }

    /// 70 Teller mit Zutaten, wie eine KI sie nennen könnte (selbst geschrieben, keine echten KI-Antworten).
    static let plates = [
        Plate(name: "Pizza Margherita", items: ["Pizzateig", "Tomatensoße", "Mozzarella", "Basilikum"]),
        Plate(name: "Käsebrot", items: ["Brot", "Käse", "Butter"]),
        Plate(name: "Caprese", items: ["Tomaten", "Mozzarella", "Basilikum", "Olivenöl"]),
        Plate(name: "Gemischter Salat", items: ["Blattsalat", "Gurke", "Tomaten", "Dressing"]),
        Plate(name: "Käsespätzle", items: ["Spätzle", "Bergkäse", "Röstzwiebeln"]),
        Plate(name: "Milchreis", items: ["Rundkornreis", "Milch", "Zimt und Zucker"]),
        Plate(name: "Grießbrei", items: ["Grieß", "Milch", "Kirschen"]),
        Plate(name: "Käsekuchen", items: ["Quark", "Mürbeteig", "Eier"]),
        Plate(name: "Brathähnchen", items: ["Hähnchen", "Kartoffeln", "Paprikagewürz"]),
        Plate(name: "Ofengemüse", items: ["Karotten", "Zucchini", "Kartoffeln", "Olivenöl"]),
        Plate(name: "Obstteller", items: ["Apfelspalten", "Weintrauben", "Banane"]),
        Plate(name: "Butterbrezel", items: ["Brezel", "Butter"]),
        Plate(name: "Spaghetti Bolognese", items: ["Spaghetti", "Hackfleischsoße", "Parmesan"]),
        Plate(name: "Gemüsesuppe", items: ["Karotten", "Kartoffeln", "Gemüsebrühe", "Petersilie"]),
        Plate(name: "Bauernfrühstück", items: ["Bratkartoffeln", "Rührei", "Zwiebeln"]),
        Plate(name: "Linseneintopf", items: ["Linsen", "Kartoffeln", "Karotten"]),
        Plate(name: "Frühstücksteller", items: ["Vollkornbrot", "Gouda", "Marmelade", "Butter"]),
        Plate(name: "Nudelauflauf", items: ["Nudeln", "Tomatensoße", "geschmolzener Käse"]),
        Plate(name: "Kartoffelpuffer mit Apfelmus", items: ["Kartoffelpuffer", "Apfelmus"]),
        Plate(name: "Gefüllte Paprika", items: ["Paprika", "Reis", "Tomatensoße"]),
        Plate(name: "Schnitzel mit Pommes", items: ["paniertes Schnitzel", "Pommes", "Zitronenscheibe"]),
        Plate(name: "Overnight Oats", items: ["Haferflocken", "Milch", "Blaubeeren", "Chiasamen"]),
        Plate(name: "Marmorkuchen", items: ["Marmorkuchen", "Puderzucker"]),
        Plate(name: "Buddha Bowl", items: ["Quinoa", "Kichererbsen", "Avocado", "Süßkartoffeln", "Tahini-Dressing"]),
        Plate(name: "Vegetable soup", items: ["Carrots", "Celery", "Potatoes", "Broth"]),
        Plate(name: "Avocado toast", items: ["Sourdough bread", "Mashed avocado", "Chili flakes"]),
        Plate(name: "Grilled cheese sandwich", items: ["Bread", "Melted cheddar cheese", "Butter"]),
        Plate(name: "Chicken stir-fry", items: ["Chicken", "Broccoli", "Bell peppers", "Soy sauce", "Rice"]),
        Plate(name: "Pancakes with maple syrup", items: ["Pancakes", "Maple syrup", "Butter"]),
        Plate(name: "Garden salad", items: ["Lettuce", "Cherry tomatoes", "Cucumber", "Vinaigrette"]),
        Plate(name: "Spaghetti with tomato sauce", items: ["Spaghetti", "Tomato sauce", "Parmesan", "Basil"]),
        Plate(name: "Veggie burger and fries", items: ["Veggie patty", "Burger bun", "Lettuce", "Fries", "Ketchup"]),
        Plate(name: "Bean burrito", items: ["Flour tortilla", "Black beans", "Rice", "Shredded cheddar", "Salsa"]),
        Plate(name: "Roast chicken dinner", items: ["Roast chicken", "Roast potatoes", "Green beans", "Gravy"]),
        Plate(name: "Fruit salad", items: ["Strawberries", "Grapes", "Kiwi"]),
        Plate(name: "Baked beans on toast", items: ["Baked beans", "Toast"]),
        Plate(name: "Ratatouille", items: ["Aubergine", "Courgette", "Poivrons", "Tomates", "Riz"]),
        Plate(name: "Croque-monsieur", items: ["Pain de mie", "Jambon cuit", "Emmental", "Béchamel"]),
        Plate(name: "Salade verte", items: ["Laitue", "Vinaigrette"]),
        Plate(name: "Crêpes au sucre", items: ["Crêpes", "Sucre"]),
        Plate(name: "Gratin de pâtes", items: ["Pâtes", "Crème", "Fromage râpé"]),
        Plate(name: "Petit déjeuner", items: ["Croissant", "Confiture", "Jus d'orange"]),
        Plate(name: "Poulet rôti et haricots", items: ["Poulet rôti", "Haricots verts", "Pommes de terre"]),
        Plate(name: "Paella de verduras", items: ["Arroz", "Pimientos", "Judías verdes", "Guisantes"]),
        Plate(name: "Tostada con tomate", items: ["Pan tostado", "Tomate rallado", "Aceite de oliva"]),
        Plate(name: "Lentejas", items: ["Lentejas", "Zanahoria", "Patata", "Cebolla"]),
        Plate(name: "Tortilla de patatas", items: ["Patatas", "Huevos", "Cebolla"]),
        Plate(name: "Ensalada mixta", items: ["Lechuga", "Tomate", "Maíz", "Aceitunas"]),
        Plate(name: "Pollo con arroz", items: ["Pechuga de pollo", "Arroz blanco", "Brócoli"]),
        Plate(name: "Pasta al pesto", items: ["Pasta", "Pesto", "Parmigiano"]),
        Plate(name: "Lasagne alla bolognese", items: ["Sfoglie di pasta", "Ragù", "Besciamella", "Parmigiano"]),
        Plate(name: "Risotto ai funghi", items: ["Riso", "Funghi", "Brodo", "Parmigiano"]),
        Plate(name: "Insalata verde", items: ["Lattuga", "Olio", "Aceto"]),
        Plate(name: "Minestrone", items: ["Verdure miste", "Fagioli", "Pasta"]),
        Plate(name: "Gnocchi al pomodoro", items: ["Gnocchi", "Salsa di pomodoro", "Basilico"]),
        Plate(name: "Arroz e feijão", items: ["Arroz branco", "Feijão preto", "Couve"]),
        Plate(name: "Salada verde", items: ["Alface", "Tomate", "Azeite"]),
        Plate(name: "Torrada com queijo", items: ["Pão", "Queijo", "Manteiga"]),
        Plate(name: "Frango com batatas", items: ["Frango assado", "Batatas", "Salada"]),
        Plate(name: "Stamppot boerenkool", items: ["Aardappelpuree", "Boerenkool", "Jus"]),
        Plate(name: "Boterham met kaas", items: ["Brood", "Kaas", "Boter"]),
        Plate(name: "Pannenkoeken met stroop", items: ["Pannenkoeken", "Stroop"]),
        Plate(name: "Erwtensoep", items: ["Erwten", "Wortel", "Selderij"]),
        Plate(name: "Yoghurt met fruit", items: ["Yoghurt", "Aardbeien", "Muesli"]),
        Plate(name: "Pierogi ruskie", items: ["Ciasto pierogowe", "Ziemniaki", "Twaróg", "Cebula smażona"]),
        Plate(name: "Placki ziemniaczane", items: ["Placki ziemniaczane", "Śmietana"]),
        Plate(name: "Zupa pomidorowa z makaronem", items: ["Zupa pomidorowa", "Makaron", "Natka pietruszki"]),
        Plate(name: "Kurczak z ryżem", items: ["Kurczak", "Ryż", "Warzywa na parze"]),
        Plate(name: "Kanapka z serem", items: ["Chleb", "Ser żółty", "Masło", "Pomidor"]),
        Plate(name: "Naleśniki z twarogiem", items: ["Naleśniki", "Twaróg", "Cukier puder"])
    ]

    /// 16 gewöhnliche Packungen: Name, Zutaten der KI, Text des Etiketts.
    struct Label { let name: String; let items: [String]; let text: String }
    static let labels = [
        Label(name: "Butterkekse", items: ["Weizenmehl", "Zucker", "Butter"], text: "Zutaten: Weizenmehl, Zucker, Butter (11 %), Magermilchpulver, Glukosesirup, Hühnereigelbpulver, Speisesalz, Backtriebmittel (Ammoniumhydrogencarbonat, Natriumhydrogencarbonat), Säuerungsmittel Citronensäure."),
        Label(name: "Tomatenketchup", items: ["Tomatenmark", "Zucker", "Branntweinessig"], text: "Zutaten: Tomatenmark, Zucker, Branntweinessig, modifizierte Stärke, Salz, Gewürze, natürliches Aroma."),
        Label(name: "Eiernudeln", items: ["Hartweizengrieß", "Eier"], text: "Zutaten: Hartweizengrieß, 20 % Eier aus Freilandhaltung, Wasser."),
        Label(name: "Delikatess-Mayonnaise im Glas", items: ["Rapsöl", "pasteurisiertes Eigelb"], text: "Zutaten: 80 % Rapsöl, Wasser, pasteurisiertes Eigelb, Branntweinessig, Zucker, Salz, Senf (Wasser, Senfsaaten, Branntweinessig, Salz), Säuerungsmittel: Citronensäure."),
        Label(name: "Tomatensuppe", items: ["Tomaten", "Sahne"], text: "Zutaten: Wasser, Tomatenmark (18 %), Zwiebeln, Rahm, modifizierte Stärke, Zucker, Speisesalz, Hefeextrakt, Gewürzextrakte, Kräuter."),
        Label(name: "Roggenvollkornbrot", items: ["Roggenschrot", "Wasser", "Salz"], text: "Zutaten: Roggenvollkornschrot, Wasser, Natursauerteig (Roggenmehl, Wasser), Speisesalz, Hefe."),
        Label(name: "Gemüsebrühe", items: ["Salz", "Hefeextrakt", "Gemüse"], text: "Zutaten: Speisesalz, Hefeextrakt, Maltodextrin, Palmfett, 6 % getrocknetes Gemüse (Karotten, Lauch, Sellerie, Zwiebeln), Petersilie, Liebstöckelwurzel, Kurkuma."),
        Label(name: "Paprika-Aufstrich mild", items: ["Paprika", "Sonnenblumenkerne"], text: "Zutaten: 45 % Paprika, Sonnenblumenöl, Sonnenblumenkerne, Tomatenmark, Zitronensaftkonzentrat, Meersalz, Gewürze, mild gewürzt."),
        Label(name: "Margarine", items: ["pflanzliche Öle", "Wasser"], text: "Zutaten: Pflanzliche Öle und Fette (Raps, Palm, Kokos), Wasser, Speisesalz 0,3 %, Emulgatoren: Mono- und Diglyceride von Speisefettsäuren, Konservierungsstoff: Kaliumsorbat, Säuerungsmittel: Milchsäure, Vitamine A und D, Farbstoff: Carotine."),
        Label(name: "Cornflakes", items: ["Mais", "Zucker", "Eisen", "Folsäure"], text: "Zutaten: Mais (90 %), Zucker, Gerstenmalzextrakt, Salz, Niacin, Eisen, Vitamin B6, Riboflavin, Thiamin, Folsäure, Vitamin D, Vitamin B12."),
        Label(name: "Oat drink", items: ["Oats", "Water", "Rapeseed oil"], text: "Ingredients: Water, oats 10%, rapeseed oil, acidity regulator (dipotassium phosphate), calcium carbonate, calcium phosphates, iodised salt, vitamins (D2, riboflavin, B12), potassium iodide."),
        Label(name: "Baked beans", items: ["Beans", "Tomatoes", "Sugar"], text: "Ingredients: Beans (50%), Tomatoes (36%), Water, Sugar, Modified Cornflour, Spirit Vinegar, Salt, Spice Extracts, Herb Extract."),
        Label(name: "Petits-beurre", items: ["Farine de blé", "Sucre", "Beurre"], text: "Ingrédients : farine de blé 73 %, sucre, beurre 14 %, lait écrémé en poudre, sel, poudres à lever (carbonates d'ammonium, carbonates de sodium), acide citrique."),
        Label(name: "Tomate frito", items: ["Tomate", "Aceite de girasol"], text: "Ingredientes: tomate (150 g por 100 g de producto), aceite de girasol, azúcar, sal, almidón modificado de maíz, corrector de acidez (ácido cítrico)."),
        Label(name: "Passata di pomodoro", items: ["Pomodoro", "Sale"], text: "Ingredienti: pomodoro 99,5%, sale, correttore di acidità: acido citrico."),
        Label(name: "Serek śmietankowy", items: ["Mleko", "Śmietanka", "Sól"], text: "Składniki: mleko pasteryzowane, śmietanka, sól, żywe kultury bakterii fermentacji mlekowej, stabilizator: mączka chleba świętojańskiego.")
    ]

    // MARK: Gegenprobe

    /// Zweite Liste, geschrieben **nach** der Änderung und gemessen, bevor die Tabelle sie kannte: So oft trifft es Neues.
    static let freshHarmless = [
        "Kartoffelsuppe", "Karottensalat", "Blumenkohlauflauf", "Spinatknödel", "Erbseneintopf", "Pilzrisotto", "Zwiebelsuppe", "Reis mit Erbsen", "Nudelpfanne", "Apfelmus mit Joghurt",
        "Haferkekse", "Schokomuffin", "Marmeladenbrot", "Honigbrot", "Zucchinipuffer", "Paprikagemüse", "Birnenkuchen", "Tomatenbrot", "Radieschenbrot", "Vanillepudding", "Kirschstrudel", "Couscoussalat",
        "Spargel mit Kartoffeln", "Dampfkartoffeln", "Bohneneintopf", "Heidelbeermuffins", "Quarkbällchen", "Knoblauchbrot",
        "Tomato soup", "Mashed potatoes with peas", "Cheddar toast", "Blueberry muffin", "Corn on the cob", "Steamed rice", "Black bean soup", "Granola with yogurt", "Peanut butter sandwich", "Stir-fried vegetables",
        "Sweet potato fries", "Carrot sticks with hummus", "Pasta with tomato sauce", "Broccoli with rice", "Strawberry jam on toast", "Oat cookies", "Fried rice with vegetables", "Chocolate cake", "Onion rings",
        "Haricots verts à l'ail", "Tartine de confiture", "Crêpe au chocolat", "Gratin de courgettes", "Riz aux champignons", "Soupe à la tomate", "Pommes de terre rôties", "Salade de carottes", "Purée maison", "Gaufre au sucre", "Couscous aux légumes",
        "Patatas fritas", "Arroz con tomate", "Sopa de verduras", "Garbanzos con espinacas", "Tostada con mermelada", "Crema de zanahoria", "Pan con aceite", "Plátano con yogur", "Berenjenas al horno", "Pasta con tomate",
        "Pasta aglio e olio", "Pane e pomodoro", "Riso e piselli", "Lenticchie in umido", "Zuppa di verdure", "Patate al forno", "Melanzane alla griglia", "Bruschetta al pomodoro", "Crostata di marmellata", "Gelato alla vaniglia",
        "Feijão com arroz", "Pão com manteiga", "Creme de abóbora", "Batata doce frita", "Salada de cenoura", "Mingau de aveia", "Bolo de chocolate", "Legumes salteados", "Iogurte com granola",
        "Aardappelpuree met wortel", "Spaghetti met tomatensaus", "Boterham met pindakaas", "Bloemkoolsoep", "Rijst met bonen", "Appelmoes", "Broccoli met aardappelen", "Chocoladekoekjes",
        "Zupa ogórkowa", "Ziemniaki z koperkiem", "Kasza jaglana z owocami", "Makaron z sosem pomidorowym", "Chleb z masłem", "Kluski śląskie", "Budyń waniliowy", "Fasolka po bretońsku"
    ]

    static let freshRisky = [
        "Lachslasagne", "Fischcurry", "Lachsspieß", "Thunfischsalat", "Fischburger", "Lebersemmel", "Mettsemmel", "Lachsquiche", "Fischknödel", "Garnelencurry", "Muschelpfanne", "Speckkuchen", "Steakbrötchen",
        "Hähnchencurry", "Putenspieß", "Eierbrot", "Käseplatte", "Schinkennudeln", "Schinkenröllchen", "Forellenbrot", "Heringsbrötchen", "Briebaguette", "Fetapfanne", "Fetaspinatstrudel", "Zwiebelleber", "Sushibowl",
        "Remoulade", "Krabbenbrötchen", "Lachstoast", "Matjessalat", "Fischfrikadellen", "Camembertbrot", "Entenleberpastete", "Räucheraal", "Lammkotelett", "Teewurstbrot",
        "Salmon wrap", "Chicken liver mousse", "Crab cakes", "Fish tacos", "Shrimp salad", "Ham sandwich", "Egg sandwich", "Goat cheese tart", "Steak salad", "Salami sandwich", "Vegan feta", "Vegan blue cheese", "Rare burger",
        "Brandade de morue", "Sandwich au thon", "Tarte au saumon", "Salade de crevettes", "Croissant au jambon", "Fromage de chèvre chaud", "Faux gras", "Lapin rosé",
        "Tosta de salmón", "Croquetas de jamón", "Gambas al ajillo", "Ceviche de pescado", "Bocadillo de tortilla", "Queso de cabra", "Ensalada de pollo",
        "Panino al salame", "Spaghetti alle vongole", "Tartare di tonno", "Insalata di mare", "Piadina prosciutto crudo", "Uovo alla coque", "Mozzarella vegana",
        "Sanduíche de presunto", "Arroz de marisco", "Salada de polvo", "Ovo mexido com fiambre", "Queijo da serra",
        "Broodje zalm", "Garnalensalade", "Kipsaté", "Broodje ei", "Filet americain", "Vegan camembert plantaardig", "Vissticks",
        "Kanapka z łososiem", "Sałatka z kurczakiem", "Pasztet z drobiu", "Jajko w majonezie", "Śledź w oleju", "Pierogi z mięsem"
    ]

    static let freshPlates = [
        Plate(name: "Nudeln mit Pesto", items: ["Penne", "Pesto", "Kirschtomaten"]),
        Plate(name: "Müslischale", items: ["Knuspermüsli", "Joghurt", "Heidelbeeren"]),
        Plate(name: "Kartoffelauflauf", items: ["Kartoffelscheiben", "Sahne", "geriebener Käse"]),
        Plate(name: "Hähnchen mit Reis", items: ["Hähnchenbrust", "Reis", "Zuckerschoten"]),
        Plate(name: "Flammkuchen vegetarisch", items: ["Flammkuchenteig", "Schmand", "Zwiebeln", "Champignons"]),
        Plate(name: "Germknödel", items: ["Hefekloß", "Pflaumenmus", "Vanillesoße"]),
        Plate(name: "Rahmspinat mit Ei", items: ["Rahmspinat", "Salzkartoffeln", "gekochtes Ei"]),
        Plate(name: "Gemüsecurry", items: ["Kokosmilch", "Paprika", "Brokkoli", "Reis"]),
        Plate(name: "Veggie wrap", items: ["Tortilla", "Hummus", "Cucumber", "Carrots"]),
        Plate(name: "Smoothie bowl", items: ["Mixed berries", "Banana", "Granola"]),
        Plate(name: "Penne in tomato cream", items: ["Penne", "Tomato cream sauce", "Parmesan"]),
        Plate(name: "Loaded baked potato", items: ["Baked potato", "Sour cream", "Chives", "Cheddar cheese"]),
        Plate(name: "Cereal with milk", items: ["Corn flakes", "Milk"]),
        Plate(name: "Turkey sandwich", items: ["Whole wheat bread", "Turkey slices", "Lettuce", "Tomato"]),
        Plate(name: "Tartiflette végétarienne", items: ["Pommes de terre", "Oignons", "Crème fraîche"]),
        Plate(name: "Salade composée", items: ["Salade", "Tomates", "Maïs", "Concombre"]),
        Plate(name: "Hachis végétarien", items: ["Purée", "Lentilles", "Carottes"]),
        Plate(name: "Arroz a la cubana", items: ["Arroz", "Salsa de tomate", "Plátano frito"]),
        Plate(name: "Sándwich vegetal", items: ["Pan de molde", "Lechuga", "Tomate", "Pepino"]),
        Plate(name: "Fabada vegetal", items: ["Alubias", "Zanahoria", "Pimentón"]),
        Plate(name: "Parmigiana", items: ["Melanzane", "Salsa di pomodoro", "Mozzarella"]),
        Plate(name: "Polenta e funghi", items: ["Polenta", "Funghi", "Prezzemolo"]),
        Plate(name: "Prato vegetariano", items: ["Arroz", "Grão de bico", "Abóbora assada"]),
        Plate(name: "Legumes cozidos", items: ["Batata", "Cenoura", "Brócolos"]),
        Plate(name: "Hutspot", items: ["Aardappelen", "Wortel", "Ui"]),
        Plate(name: "Nasi met groente", items: ["Rijst", "Paprika", "Taugé"]),
        Plate(name: "Leczo", items: ["Papryka", "Cukinia", "Pomidory", "Cebula"]),
        Plate(name: "Kopytka z masłem", items: ["Kopytka", "Masło", "Bułka tarta"])
    ]

    static let freshLabels = [
        Label(name: "Müsliriegel Beere", items: ["Haferflocken", "Glukosesirup", "Cranberrys"], text: "Zutaten: Haferflocken 38 %, Glukosesirup, Cranberrys gezuckert (Zucker, Cranberrys, Sonnenblumenöl), Reisextrudat (Reismehl, Zucker, Salz), Palmfett, Honig, Emulgator: Sojalecithin, natürliches Himbeeraroma."),
        Label(name: "Fruchtjoghurt Erdbeere", items: ["Joghurt", "Erdbeeren", "Zucker"], text: "Zutaten: Joghurt mild 3,8 % Fett, 12 % Erdbeeren, Zucker, Stärke, Karottensaftkonzentrat, natürliches Aroma, Verdickungsmittel: Pektine."),
        Label(name: "Toastbrot", items: ["Weizenmehl", "Wasser", "Hefe"], text: "Zutaten: Weizenmehl, Wasser, Zucker, Hefe, Rapsöl, Speisesalz, Ackerbohnenmehl, Emulgator: Mono- und Diglyceride von Speisefettsäuren, Säureregulator: Natriumacetate, Mehlbehandlungsmittel: Ascorbinsäure."),
        Label(name: "Digestive biscuits", items: ["Flour", "Vegetable oil", "Sugar"], text: "Ingredients: Flour (55%) (Wheat Flour, Calcium, Iron, Niacin, Thiamin), Vegetable Oil (Palm), Wholemeal Wheat Flour (16%), Sugar, Partially Inverted Sugar Syrup, Raising Agents (Sodium Bicarbonate, Malic Acid, Ammonium Bicarbonate), Salt."),
        Label(name: "Tomato ketchup", items: ["Tomatoes", "Vinegar", "Sugar"], text: "Ingredients: Tomatoes (148g per 100g Tomato Ketchup), Spirit Vinegar, Sugar, Salt, Spice and Herb Extracts (contain Celery), Spice."),
        Label(name: "Compote pomme", items: ["Pommes", "Sucre"], text: "Ingrédients : pommes 90 %, sucre, jus de citron concentré, antioxydant : acide ascorbique."),
        Label(name: "Galletas María", items: ["Harina de trigo", "Azúcar", "Aceite de girasol"], text: "Ingredientes: harina de trigo, azúcar, aceite de girasol alto oleico, jarabe de glucosa y fructosa, suero de leche en polvo, gasificantes (bicarbonato sódico y amónico), sal, emulgente (lecitina de soja), aromas."),
        Label(name: "Fette biscottate", items: ["Farina", "Zucchero", "Lievito"], text: "Ingredienti: farina di grano tenero tipo 0, olio di girasole, zucchero, lievito di birra, sale, estratto di malto d'orzo."),
        Label(name: "Volkoren crackers", items: ["Volkoren tarwemeel", "Zonnebloemolie"], text: "Ingrediënten: volkoren tarwemeel 72%, zonnebloemolie, suiker, zout, rijsmiddel (natriumwaterstofcarbonaat), gerstemoutextract."),
        Label(name: "Dżem truskawkowy", items: ["Truskawki", "Cukier"], text: "Składniki: truskawki, cukier, syrop glukozowo-fruktozowy, substancja żelująca: pektyny, regulator kwasowości: kwas cytrynowy.")
    ]
}
