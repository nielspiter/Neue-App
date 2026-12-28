/// Vierte Runde (28.12.2026): fertig geschnitten Gekauftes, zwei Gefahren in einer Speise, roher Teig, Bauernhof-Milch und Harmloses,
/// geschrieben **vor** der Änderung an Tabelle und Regeln. Angenommen ist der ungünstige Fall: Die KI meldet zu allem „ok“.
/// Nicht an die Tabelle anpassen.
enum FoodListsFour {
    /// Je Sprache: Salat, Obst und Rohkost mal „to go“, Beutel, Buffet, Theke, Salatbar, vorgeschnitten. Ohne Antwort nie „Passt“.
    static let shop: [(bases: [String], ways: [String])] = [
        (["Salat", "Gemischter Salat", "Grüner Salat", "Obst", "Rohkost", "Melone", "Ananas", "Gemüsesticks"],
         ["%@ to go", "%@ aus dem Beutel", "%@ im Beutel", "%@ aus der Tüte", "%@ vom Buffet", "%@ vom Büfett", "%@ von der Theke", "%@ aus der Salatbar", "%@ von der Salatbar", "%@ aus dem Kühlregal", "%@, vorgeschnitten", "%@ zum Mitnehmen", "%@, fertig geschnitten"]),
        (["Salad", "Mixed salad", "Green salad", "Fruit", "Melon", "Pineapple", "Vegetable sticks"],
         ["%@ to go", "%@ from a bag", "Bagged %@", "%@ from the buffet", "%@ from the counter", "%@ from the salad bar", "%@, pre-cut", "Pre-cut %@", "%@ takeaway", "Deli %@", "%@ on the go"]),
        (["Salade", "Salade verte", "Fruits", "Crudités", "Melon", "Ananas"],
         ["%@ à emporter", "%@ en sachet", "%@ du buffet", "%@ au buffet", "%@ du rayon traiteur", "%@ du salad bar", "%@ prédécoupés", "%@ prête à manger"]),
        (["Ensalada", "Ensalada verde", "Fruta", "Melón", "Piña", "Crudités"],
         ["%@ para llevar", "%@ de bolsa", "%@ en bolsa", "%@ del bufé", "%@ del buffet", "%@ del mostrador", "%@ precortada", "%@ ya cortada", "%@ lista para comer"]),
        (["Insalata", "Insalata verde", "Frutta", "Melone", "Ananas", "Verdure crude"],
         ["%@ da asporto", "%@ in busta", "%@ del buffet", "%@ al buffet", "%@ dal banco", "%@ già tagliata", "%@ pronta", "%@ to go"]),
        (["Salada", "Salada verde", "Fruta", "Melão", "Ananás", "Legumes crus"],
         ["%@ para levar", "%@ de pacote", "%@ em saco", "%@ do bufete", "%@ do buffet", "%@ do balcão", "%@ pré-cortada", "%@ já cortada"]),
        (["Salade", "Groene salade", "Sla", "Fruit", "Meloen", "Rauwkost"],
         ["%@ to go", "%@ uit een zak", "%@ uit zak", "%@ van het buffet", "%@ van de toonbank", "%@ van de saladebar", "%@, voorgesneden", "Voorgesneden %@", "%@ om mee te nemen"]),
        (["Sałatka", "Zielona sałata", "Owoce", "Melon", "Ananas", "Surowe warzywa"],
         ["%@ na wynos", "%@ z torebki", "%@ w torebce", "%@ z bufetu", "%@ z lady", "%@ z baru sałatkowego", "%@ krojone", "%@ gotowe do jedzenia"])
    ]

    /// Dasselbe als ein Wort oder fester Name.
    static let shopNames = [
        "Beutelsalat", "Tütensalat", "Buffetsalat", "Thekensalat", "Fertigsalat", "Salatbar", "Salatbuffet", "Salat-Bowl to go", "Salattheke", "Obsttheke", "Salad bar", "Salad bowl to go", "Snack-Salat", "Salatschale vom Supermarkt",
        "Obstspieß", "Obstspieße", "Melonenbällchen", "Melonenkugeln", "Obstplatte", "Früchteplatte", "Fruit platter", "Fruit skewer", "Fruit skewers", "Melon balls", "Fruit kebab", "Brochette de fruits", "Plateau de fruits", "Billes de melon",
        "Brocheta de fruta", "Bandeja de fruta", "Bolitas de melón", "Spiedini di frutta", "Vassoio di frutta", "Palline di melone", "Espetada de fruta", "Travessa de fruta", "Fruitspies", "Fruitspiesjes", "Fruitschaal gesneden", "Szaszłyk owocowy",
        "Kulki melona", "Patera owoców krojonych"
    ]

    /// Teller, deren Name nur harmlose Zutaten zeigt.
    static let shopPlates: [(name: String, items: [String])] = [
        ("Salat to go", ["Kopfsalat", "Tomaten", "Mais"]), ("Beutelsalat", ["Rucola", "Feldsalat"]), ("Obst to go", ["Melone", "Ananas"]), ("Salad to go", ["lettuce", "tomatoes"]), ("Salat vom Buffet", ["Kopfsalat", "Gurke"]),
        ("Salad bar", ["lettuce", "cucumber", "corn"]), ("Obst vom Buffet", ["Melone", "Trauben"]), ("Rohkost to go", ["Karotten", "Gurke"]), ("Salade à emporter", ["laitue", "tomates"]), ("Ensalada de bolsa", ["lechuga", "tomate"]),
        ("Insalata in busta", ["lattuga", "rucola"]), ("Salada do bufete", ["alface", "tomate"]), ("Salade uit een zak", ["sla", "tomaat"]), ("Sałatka na wynos", ["sałata", "pomidory"]), ("Fruta para llevar", ["melón", "piña"]),
        ("Obstspieß", ["Melone", "Trauben"]), ("Fruit platter", ["melon", "grapes"]), ("Gemüsesticks to go", ["Karotten", "Paprika"]), ("Bowl to go", ["Reis", "Avocado"]), ("Lunch vom Buffet", ["Reis", "Tomaten"])
    ]

    /// Ei und Alkohol gehören beide zum üblichen Rezept.
    static let eggAndAlcohol = [
        "Tiramisu", "Tiramisù", "Tiramisú", "Matcha-Tiramisu", "Erdbeer-Tiramisu", "Tiramisutorte", "Tiramisu im Glas", "Zabaione", "Zabaglione", "Zabajone", "Sabayon", "Sabayon de fruits rouges", "Trifle", "Himbeer-Trifle", "Sherry trifle",
        "Zuppa inglese", "Schwarzwälder Kirschtorte", "Schwarzwälder Kirsch im Glas", "Black Forest gateau", "Black Forest cake", "Forêt-noire", "Selva negra", "Torta foresta nera", "Bolo floresta negra", "Schwarzwalder kirschtaart", "Tort szwarcwaldzki",
        "Tiramisu maison", "Tiramisù alle fragole", "Tiramisú de limón", "Tiramisu truskawkowe", "Tiramisu met aardbeien", "Malakofftorte", "Russische Creme", "Welfenspeise"
    ]

    /// Roher Teig zum Naschen.
    static let rawDough = [
        "Brownie-Teig", "Brownieteig", "Kuchenteig", "Keksteig", "Plätzchenteig", "Muffinteig", "Rührteig", "Cookie-Teig", "Kuchen Teig", "Teig für Kekse", "Schüssel mit Kuchenteig ausgeleckt", "Brownie batter", "Cake batter", "Cookie dough ice cream bites",
        "Muffin batter", "Pancake batter", "Pâte à brownie", "Pâte à gâteau", "Pâte à cookies", "Masa de brownie", "Masa de galletas", "Masa de bizcocho", "Impasto per biscotti", "Impasto della torta", "Impasto brownie", "Massa de bolo crua",
        "Massa de brownie", "Massa de bolachas crua", "Koekjesdeeg", "Browniebeslag", "Cakebeslag", "Surowe ciasto na ciasteczka", "Surowe ciasto brownie"
    ]

    /// Unreife Papaya, Lakritz unter anderem Namen, Milch direkt vom Hof.
    static let otherRisky = [
        "Grüne Papaya", "Unreife Papaya", "Green papaya", "Unripe papaya", "Papaye verte", "Papaya verde", "Groene papaja", "Zielona papaja", "Grüner Papayasalat", "Green papaya salad", "Som Tam", "Salade de papaye verte", "Ensalada de papaya verde",
        "Türkisch Pfeffer", "Tyrkisk Peber", "Salmiakpastillen", "Salmiak", "Salzige Heringe", "Katzenpfötchen", "Lakritzschnecken", "Milch vom Bauernhof", "Milch vom Automaten", "Milch ab Hof", "Kefir vom Bauernhof", "Kakao vom Bauernhof",
        "Farm milk", "Milk from the vending machine", "Lait de la ferme", "Leche de granja", "Latte alla spina", "Leite da quinta", "Melk van de boer", "Mleko prosto od krowy",
        "Strammer Max", "Croque Madame", "Saltimbocca", "Cordon bleu", "Surf and turf", "Vitello tonnato", "Vitel toné", "Käsefondue", "Boeuf bourguignon", "Moules marinières", "Muscheln in Weißwein", "Caesar Salad mit Hähnchen", "Austern Rockefeller",
        "Eis mit Eierlikör", "Rumrosinen", "Mon Chéri", "Punschkrapfen", "Mousse au chocolat mit Rum", "Semifreddo", "Crème anglaise maison", "Königsberger Klopse", "Hackepeter", "Wiener Würstchen", "Vin de raisin muscat", "Moscato d'Asti", "Mimosa", "Vino de uva moscatel"
    ]

    /// Darf nicht rot werden und muss nach ehrlichen Antworten „Passt“ ergeben können.
    static let harmless = [
        "Hart gekochtes Ei", "Hart gekochte Eier", "Hartgekochtes Ei", "Brot mit hart gekochtem Ei", "Hard boiled egg", "Hard-boiled eggs", "Œuf dur", "Œufs durs", "Huevo duro", "Huevos duros", "Uovo sodo", "Uova sode", "Ovo cozido", "Hardgekookt ei", "Jajko na twardo",
        "Seelachsfilet", "Gebratenes Seelachsfilet", "Kabeljaufilet", "Zanderfilet", "Pangasiusfilet", "Dorschfilet", "Wiener Schnitzel", "Wiener Schnitzel vom Kalb", "Muskateller-Trauben", "Muskatellertrauben", "Muscat grapes", "Uvas moscatel", "Uva moscato", "Raisin muscat",
        "Fenchelsalat", "Fenchelgemüse", "Fenchelsuppe", "Lachs mit Fenchel", "Teebeutel-Kekse", "Butterbrot", "Hefezopf", "Apfelkuchen", "Brownie", "Gebackener Brownie", "Käsekuchen", "Papaya", "Reife Papaya", "Mango", "Pfeffer", "Salat", "Selbst gemachter Obstsalat",
        "Obst", "Joghurt im Becher", "Quark aus dem Becher", "Gemüsesuppe", "Kartoffelsalat", "Nudelsalat", "Tomatensalat", "Gurkensalat", "Grüner Apfel", "Grüne Bohnen", "Grüner Spargel", "Pizzateig", "Hefeteig", "Blätterteig", "Milch", "Kakao", "Kefir"
    ]

    /// Teller mit „Tee“ im Namen und Fenchel als Gemüse: nicht rot.
    static let fennelPlates: [(name: String, items: [String])] = [
        ("Fenchelsalat mit Eistee", ["Fenchel", "Orange", "Eistee"]), ("Lachs mit Fenchel und Tee", ["Lachs", "Fenchel", "Reis", "Tee"]), ("Mittagessen mit Tee", ["Fenchelgemüse", "Kartoffeln", "Früchtetee"]),
        ("Tea-smoked chicken with fennel", ["chicken", "fennel", "rice"]), ("Salade de fenouil et thé glacé", ["fenouil", "orange"]), ("Pasta con finocchi e tè freddo", ["pasta", "finocchi"])
    ]
    /// Packungen und Tassen, in denen Fenchel ein Tee ist: rot.
    static let fennelTeas: [(name: String, kind: String, items: [String], label: String)] = [
        ("Bauchwohl", "label", ["Fenchel", "Anis", "Kümmel"], "Fenchel, Anis, Kümmel."), ("Gute Nacht", "label", ["Fenchel", "Anis", "Kümmel"], "Zutaten: Fenchel, Anis, Kümmel."), ("Bäuchlein", "packaged", ["Fenchel", "Kümmel"], ""),
        ("Baby comfort", "label", ["fennel", "anise", "caraway"], "Ingredients: fennel, anise, caraway."), ("Nuit calme", "label", ["fenouil", "anis"], "Ingrédients : fenouil, anis."), ("Dulces sueños", "label", ["hinojo", "anís"], "Ingredientes: hinojo, anís."),
        ("Buonanotte", "label", ["finocchio", "anice"], "Ingredienti: finocchio, anice."), ("Buikje", "label", ["venkel", "anijs", "karwij"], "Ingrediënten: venkel, anijs, karwij."), ("Stilltee", "label", ["Fenchel", "Anis"], "Fenchel, Anis."),
        ("Kräutertee", "drink", ["Fenchel"], ""), ("Fenchel, Anis, Kümmel", "label", ["Fenchel", "Anis", "Kümmel"], "")
    ]
}
