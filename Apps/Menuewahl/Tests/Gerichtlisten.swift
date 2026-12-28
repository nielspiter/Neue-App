import Foundation

/// Gerichtlisten für die eigene Prüfung am Gerät. Aufbau je Zeile: Gericht | Sprache | Kennung | Zutat im Namen sichtbar (j/n).
/// Die eigene Liste und die harmlosen Gerichte wurden geschrieben, bevor es die Wortlisten gab.
enum Gerichtlisten {
    struct Eintrag { let gericht, kennung: String }

    static func lies(_ text: String) -> [Eintrag] {
        text.split(separator: "\n").map { zeile in
            let teile = zeile.split(separator: "|").map(String.init)
            return Eintrag(gericht: teile[0], kennung: teile.count > 2 ? teile[2] : teile[1])
        }
    }

    /// 105 Gerichte aus der Nachprüfung.
    static let pruefer = """
Trofie al pesto genovese|it|tree_nuts|n
Pesto alla trapanese|it|tree_nuts|n
Vitello alle mandorle|it|tree_nuts|j
Cantuccini con vin santo|it|tree_nuts|n
Tiramisù all'amaretto|it|tree_nuts|n
Mortadella Bologna|it|tree_nuts|n
Semifreddo alla nocciola|it|tree_nuts|j
Gelato al pistacchio|it|tree_nuts|j
Torta caprese|it|tree_nuts|n
Romesco con calçots|es|tree_nuts|n
Ajo blanco|es|tree_nuts|n
Tarta de Santiago|es|tree_nuts|n
Pollo en pepitoria|es|tree_nuts|n
Crema catalana con turrón|es|tree_nuts|n
Salade de chèvre chaud aux noix|fr|tree_nuts|j
Truite aux amandes|fr|tree_nuts|j
Dacquoise|fr|tree_nuts|n
Macarons assortis|fr|tree_nuts|n
Tarte Bourdaloue|fr|tree_nuts|n
Marzipantorte|de|tree_nuts|n
Nussecken|de|tree_nuts|j
Linzer Torte|de|tree_nuts|n
Waldorfsalat|de|tree_nuts|n
Bienenstich|de|tree_nuts|n
Spätzle mit Walnusssoße|de|tree_nuts|j
Baklava|tr|tree_nuts|n
Muhammara|ar|tree_nuts|n
Chicken Korma|en|tree_nuts|n
Pecan Pie|en|tree_nuts|j
Waldorf salad|en|tree_nuts|n
Chicken satay|en|peanuts|n
Saté-Spieße|de|peanuts|n
Gado-Gado|id|peanuts|n
Pad Thai|th|peanuts|n
Massaman Curry|th|peanuts|n
Kung Pao Chicken|en|peanuts|n
Maafé de boeuf|fr|peanuts|n
Reese's cheesecake|en|peanuts|n
Rindfleisch mit Erdnusssoße|de|peanuts|j
Dan Dan Nudeln|de|peanuts|n
Gemüse-Tempura|de|gluten|n
Schweinebraten in Dunkelbiersoße|de|gluten|n
Seitan-Gulasch|de|gluten|n
Couscous-Salat|de|gluten|n
Taboulé|fr|gluten|n
Blanquette de veau|fr|gluten|n
Pollo alla milanese|it|gluten|n
Gnocchi alla romana|it|gluten|n
Croquetas de jamón|es|gluten|n
Fish and Chips|en|gluten|n
Beef Teriyaki|en|gluten|n
Misosuppe|de|soy|n
Edamame|ja|soy|n
Tofu-Curry|de|soy|j
Teriyaki-Lachs|de|soy|n
Caesar Salad|en|fish|n
Vitello tonnato|it|fish|n
Spaghetti alla puttanesca|it|fish|n
Steak mit Worcestersauce|de|fish|n
Bloody Mary|en|fish|n
Tom Kha Gai|th|fish|n
Paella valenciana|es|seafood|n
Bouillabaisse|fr|seafood|n
Tom Yum Goong|th|seafood|n
Nasi Goreng|id|seafood|n
Pulpo a la gallega|es|seafood|j
Moules frites|fr|seafood|j
Austernsoße-Rind|de|seafood|n
Tagliatelle al ragù|it|egg|n
Carbonara|it|egg|n
Sauce béarnaise auf Rinderfilet|de|egg|n
Vitello mit Mayonnaise|de|egg|n
Sauce hollandaise mit Spargel|de|egg|n
Tortilla española|es|egg|n
Crème brûlée|fr|egg|n
Hummus|ar|sesame|n
Baba Ghanoush|ar|sesame|n
Falafel mit Tahini|de|sesame|n
Halva|tr|sesame|n
Goma-Wakame|ja|sesame|n
Minestrone|it|celery|n
Ossobuco|it|celery|n
Remoulade céleri|fr|celery|j
Rinderbrühe mit Frittaten|de|celery|n
Lapin à la moutarde|fr|mustard|j
Vinaigrette Hausart|de|mustard|n
Rouladen nach Hausfrauenart|de|mustard|n
Lupinen-Schnitzel|de|lupin|j
Boeuf bourguignon|fr|sulphites|n
Aprikosen-Chutney|de|sulphites|n
Risotto alla milanese|it|dairy|n
Kartoffelpüree|de|dairy|n
Naan mit Ghee|en|dairy|n
Panna cotta|it|gelatine|n
Rote Grütze mit Götterspeise|de|gelatine|n
Bayerische Creme|de|gelatine|n
Mousse mit Marshmallow|de|gelatine|n
Som Tam|th|fishsauce|n
Pad Thai mit Tofu|th|fishsauce|n
Kimchi|ko|fishsauce|n
Frijoles refritos|es|lard|n
Rotkohl mit Schmalz|de|lard|j
Bratkartoffeln Hausart|de|lard|n
Zwiebelsuppe mit Rinderbrühe|de|broth|j
Soupe à l'oignon gratinée|fr|broth|n
"""

    /// 80 eigene Gerichte, zehn je Sprache.
    static let eigene = """
Nusskuchen mit Schlag|de|tree_nuts|j
Mozartkugel-Parfait|de|tree_nuts|n
Vanillekipferl mit Eis|de|tree_nuts|n
Kaiserschmarrn mit Zwetschkenröster|de|egg|n
Wiener Schnitzel vom Kalb|de|gluten|n
Palatschinken mit Marillenmarmelade|de|egg|n
Käsespätzle mit Röstzwiebeln|de|dairy|j
Leberknödelsuppe|de|gluten|n
Tafelspitz mit Wurzelgemüse|de|celery|n
Kartoffelsalat mit Senfdressing|de|mustard|j
Frangipane tart|en|tree_nuts|n
Chicken wings with ranch dip|en|dairy|n
Eggs Benedict|en|egg|j
Kedgeree|en|fish|n
New England clam chowder|en|seafood|j
Beef Stroganoff|en|dairy|n
Yorkshire pudding with gravy|en|gluten|n
Miso glazed aubergine|en|soy|n
Prawn crackers|en|seafood|j
Deviled eggs|en|mustard|n
Financier à la framboise|fr|tree_nuts|n
Paris-Brest|fr|tree_nuts|n
Croque-monsieur|fr|gluten|n
Quiche lorraine|fr|egg|n
Salade niçoise|fr|fish|n
Gratin dauphinois|fr|dairy|n
Pissaladière|fr|fish|n
Steak tartare|fr|mustard|n
Coquilles Saint-Jacques|fr|seafood|j
Crêpes Suzette|fr|gluten|n
Mazapán de Toledo|es|tree_nuts|n
Salmorejo cordobés|es|gluten|n
Boquerones en vinagre|es|fish|j
Flan casero|es|egg|n
Churros con chocolate|es|gluten|n
Gambas al ajillo|es|seafood|j
Mole poblano con pollo|es|peanuts|n
Ensaladilla rusa|es|egg|n
Natillas caseras|es|dairy|n
Migas extremeñas|es|gluten|n
Cannoli siciliani|it|dairy|n
Bagna cauda|it|fish|n
Baci di dama|it|tree_nuts|n
Coppa al gianduia|it|tree_nuts|n
Cacio e pepe|it|dairy|n
Fritto misto di mare|it|seafood|n
Arancini al ragù|it|gluten|n
Cassata siciliana|it|tree_nuts|n
Zabaione al Marsala|it|egg|n
Caponata|it|celery|n
Bacalhau à Brás|pt|fish|j
Pastéis de nata|pt|egg|n
Francesinha|pt|gluten|n
Amêijoas à Bulhão Pato|pt|seafood|j
Toucinho do céu|pt|tree_nuts|n
Açorda alentejana|pt|gluten|n
Vatapá com arroz|pt|peanuts|n
Pão de queijo|pt|dairy|j
Salada de polvo|pt|seafood|j
Arroz doce|pt|dairy|n
Kipsaté met friet|nl|peanuts|n
Bitterballen met mosterd|nl|mustard|j
Kibbeling met ravigotesaus|nl|fish|n
Speculaascheesecake|nl|gluten|n
Pannenkoek met stroop|nl|gluten|n
Garnalenkroket|nl|seafood|j
Boterkoek|nl|dairy|j
Amandelstaaf|nl|tree_nuts|j
Huzarensalade|nl|egg|n
Erwtensoep met rookworst|nl|celery|n
Pierogi ruskie|pl|gluten|n
Śledź w śmietanie|pl|fish|j
Żurek z białą kiełbasą|pl|gluten|n
Sernik krakowski|pl|dairy|n
Makowiec z bakaliami|pl|tree_nuts|n
Karp w galarecie|pl|gelatine|j
Chleb ze smalcem|pl|lard|j
Rosół z makaronem|pl|broth|n
Placki ziemniaczane|pl|egg|n
Tort orzechowy|pl|tree_nuts|j
"""

    /// Gegenprobe: 80 weitere Gerichte, erst nach den Wortlisten geschrieben. Beim ersten Lauf fand die Prüfung 61 von 80; die Lücken sind seitdem
    /// ergänzt. So viel fehlt also ungefähr bei Gerichten, die niemand vorher ausprobiert hat.
    static let gegenprobe = """
Gebackener Camembert mit Preiselbeeren|dairy
Backfisch im Brötchen|fish
Schweinelendchen in Pilzrahm|dairy
Germknödel mit Mohn|gluten
Topfenstrudel|gluten
Zanderfilet auf Blattspinat|fish
Nussstrudel|tree_nuts
Eiernockerl mit Salat|egg
Leberkässemmel|gluten
Szegediner Gulasch|dairy
Tiroler Gröstl mit Spiegelei|egg
Rinderfilet mit Pfefferrahmsauce|dairy
Semmelknödel mit Schwammerlsoße|egg
Lobster roll|seafood
Fish tacos|fish
Mac and cheese|dairy
Sticky toffee pudding|gluten
Chicken pot pie|gluten
Beef and ale pie|gluten
Cobb salad|egg
Key lime pie|dairy
Peanut butter cookies|peanuts
Honey mustard chicken|mustard
Crab cakes|egg
Sesame chicken|sesame
Smoked salmon blinis|gluten
Blanquette de veau à l'ancienne|dairy
Tarte au citron meringuée|egg
Filet de bar au beurre blanc|dairy
Magret de canard, sauce aux noisettes|tree_nuts
Œufs mayonnaise|egg
Rillettes de saumon|fish
Moules marinières|sulphites
Brandade de morue|fish
Salade de poulpe|seafood
Merluza a la romana|egg
Bacalao al pil pil|fish
Calamares a la romana|gluten
Tortilla de patatas|egg
Arroz con bogavante|seafood
Helado de turrón|tree_nuts
Chipirones en su tinta|seafood
Leche frita|gluten
Pulpo a feira|seafood
Vitello tonnato con capperi|egg
Linguine alle vongole|seafood
Parmigiana di melanzane|dairy
Strozzapreti al pesto di noci|tree_nuts
Tortelli di zucca|gluten
Sarde in saor|fish
Baccalà mantecato|fish
Supplì al telefono|gluten
Affogato al caffè|dairy
Bolinhos de bacalhau|egg
Polvo à lagareiro|seafood
Bife com ovo a cavalo|egg
Rissóis de camarão|gluten
Caldeirada de peixe|fish
Gambas à guilho|seafood
Stamppot boerenkool met worst|pork
Broodje haring|gluten
Kaassoufflé|dairy
Appeltaart met slagroom|dairy
Gevulde speculaas|tree_nuts
Mosselen met friet|seafood
Tosti ham kaas|gluten
Barszcz z uszkami|gluten
Naleśniki z serem|dairy
Kopytka z sosem grzybowym|gluten
Łosoś z grilla|fish
Zupa ogórkowa ze śmietaną|dairy
Sałatka jarzynowa|egg
Kaczka z jabłkami|poultry
Flaki wołowe|meat
Kremówka papieska|egg
Laksa mit Garnelen|seafood
Chicken Tikka Masala|dairy
Summer rolls with peanut dip|peanuts
Okonomiyaki|egg
Tom Ka mit Huhn|fishsauce
"""

    /// Gerichte, die für die genannte Kennung nichts auslösen dürfen.
    static let harmlos = """
Kartoffelpüree mit Muskatnuss|de|tree_nuts
Fisch in Kokosnussmilch|de|tree_nuts
Butternut-Kürbissuppe|de|tree_nuts
Butternut squash soup|en|dairy
Genussteller vom Grill|de|tree_nuts
Doughnut with sugar|en|tree_nuts
Spinach with nutmeg|en|tree_nuts
Rindfleisch mit Erdnusssoße|de|tree_nuts
Hähnchen mit Walnüssen|de|peanuts
Geröstete Maroni|de|tree_nuts
Curry au lait de noix de coco|fr|tree_nuts
Noix de Saint-Jacques snackées|fr|tree_nuts
Noix de veau rôtie|fr|tree_nuts
Purée à la noix de muscade|fr|tree_nuts
Espinacas con nuez moscada|es|tree_nuts
Noce di vitello al forno|it|tree_nuts
Purè con noce moscata|it|tree_nuts
Puré com noz-moscada|pt|tree_nuts
Kip in kokosnootmelk|nl|tree_nuts
Spinazie met nootmuskaat|nl|tree_nuts
Szpinak z gałką muszkatołową|pl|tree_nuts
Boeuf bourguignon|fr|egg
Zweierlei vom Kalb|de|egg
Reis mit Gemüse|de|egg
Preiselbeerkompott|de|egg
Schweinebraten|de|egg
Eisbergsalat mit Tomaten|de|egg
Grilled eggplant|en|egg
Macedonia di uva e melone|it|egg
Buchweizen mit Pilzen|de|gluten
Polenta con funghi|it|gluten
Risotto alla milanese|it|gluten
Tortillas de maíz con frijoles|es|gluten
Reisnudeln mit Gemüse|de|gluten
Austernpilze vom Grill|de|seafood
Oyster mushrooms with garlic|en|seafood
Champignons vom Grill|de|pork
Hamburger vom Rind|de|pork
Risotto ai porcini|it|pork
Curry mit Kokosmilch|de|dairy
Toast mit Erdnussbutter|de|dairy
Butterfly prawns|en|dairy
Salat ohne Nüsse|de|tree_nuts
Salade sans noix|fr|tree_nuts
Glutenfreie Pasta mit Tomaten|de|gluten
Gluten-free pizza base|en|gluten
Laktosefreier Joghurt|de|dairy
Erdbeeren mit Minze|de|peanuts
Weintrauben und Melone|de|sulphites
Gegrilltes Gemüse|de|soy
Ofenkartoffel mit Kräutern|de|sesame
Lammkeule mit Bohnen|de|mustard
Pieczone ziemniaki z koperkiem|pl|dairy
Gebakken aardappelen met peterselie|nl|egg
Batatas assadas com alecrim|pt|celery
Patatas asadas con romero|es|fish
Tomatensuppe mit Basilikum|tree_nuts
Gegrillte Dorade mit Zitrone|gluten
Rindersteak mit Pfeffer|dairy
Hähnchenbrust vom Grill|egg
Ofengemüse mit Olivenöl|gluten
Obstsalat|egg
Grüner Spargel vom Grill|egg
Pommes frites|dairy
Chili sin Carne|dairy
Reisbowl mit Avocado|gluten
Salade verte|gluten
Poulet rôti aux herbes|gluten
Steak frites|gluten
Sorbet au citron|dairy
Ratatouille|gluten
Haricots verts|egg
Grilled salmon with lemon|dairy
Roast chicken with potatoes|egg
Baked sweet potato|peanuts
Pan-fried trout with rice|gluten
Green salad with olive oil|mustard
Lentil dal|gluten
Pollo asado con patatas|egg
Pimientos de Padrón|gluten
Ensalada de tomate|fish
Filete de ternera|dairy
Arroz blanco|egg
Insalata di pomodori|fish
Melanzane grigliate|dairy
Bistecca alla fiorentina|gluten
Verdure al forno|gluten
Sorbetto al limone|dairy
Frango grelhado|gluten
Salada de frutas|dairy
Legumes salteados|soy
Gegrilde zalm|dairy
Fruitsalade|egg
Kip van de grill|gluten
Pieczony kurczak|gluten
Surówka z marchewki|dairy
Ziemniaki z wody|egg
Ryż z warzywami|gluten
Couscous mit Gemüse|egg
Guacamole mit Gemüsesticks|peanuts
Penne all'arrabbiata|dairy
Pizza Margherita|egg
Pizza Margherita|tree_nuts
Linsensuppe|tree_nuts
Spaghetti aglio e olio|seafood
Bruschetta al pomodoro|dairy
Gemüsecurry mit Reis|gluten
Gemüsecurry mit Reis|egg
Kürbissuppe|egg
Minestrone di verdure|animal_derived
Falafel mit Salat|pork
Margherita|animal_derived
Käsespätzle|meat
Gemüsesuppe|meat
Spinatknödel|pork
Pasta al pomodoro|animal_derived
"""
}
