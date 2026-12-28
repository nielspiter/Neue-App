import Foundation
@testable import Menuewahl

/// 103 Gerichtsnamen in acht Sprachen, am 28.12.2026 geschrieben, bevor die Regel zu L-2 gebaut wurde.
/// `soll`: was die Karte über das ganze Gericht sagt; `nil` = nichts, dann muss gefragt werden (oder das Gericht fliegt heraus).
enum Ernaehrungsnamen {
    static let alle: [(name: String, soll: Restriction?)] = [
        // Deutsch
        ("Vegane Gemüsebowl", .vegan), ("Veganes Schnitzel mit Pommes", .vegan), ("Linsencurry mit Reis (vegan)", .vegan), ("Vegane Bolognese", .vegan), ("Currywurst vegan", .vegan),
        ("Vegetarische Lasagne", .vegetarian), ("Vegetarisches Omelett mit Pilzen", .vegetarian), ("Rindfleischburger mit veganer Mayo", nil), ("Salat mit Feta und veganem Dressing", nil),
        ("Pommes mit veganer Aioli", nil), ("Steak mit vegetarischer Beilage", nil), ("Bacon Burger mit veganem Käse", nil), ("Bowl (kann vegan)", nil), ("Vegan? Fragen Sie uns", nil),
        ("Vegetarischer Burger mit Speck", nil), ("Lachsfilet, vegane Kräutersoße", nil), ("Vegane Bowl mit Honig-Senf-Dressing", nil),
        // Englisch
        ("Vegan Burger", .vegan), ("Vegan Buddha Bowl", .vegan), ("Chickpea curry (vegan)", .vegan), ("Vegan Sausage Roll", .vegan), ("Vegan Chili with rice", .vegan), ("Veggie Burger with fries", .vegetarian),
        ("Vegetarian Lasagne", .vegetarian), ("Beef burger with vegan mayo", nil), ("Fried chicken and vegan slaw", nil), ("Fish tacos, vegan sour cream", nil), ("Caesar salad with vegetarian croutons", nil),
        ("Pancakes (can be made vegan)", nil), ("Vegan option available", nil), ("Veggie burger with bacon", nil), ("Vegan bowl with feta", nil),
        // Französisch
        ("Burger végan", .vegan), ("Curry de légumes végan", .vegan), ("Bowl végane au tofu", .vegan), ("Lasagnes végétariennes", .vegetarian), ("Couscous végétarien", .vegetarian), ("Pizza végétarienne aux poivrons", .vegetarian),
        ("Burger de bœuf avec mayonnaise végane", nil), ("Salade de chèvre et sauce végane", nil), ("Poulet rôti, sauce végétarienne", nil), ("Tartare de saumon avec crème végane", nil),
        ("Bowl (végan sur demande)", nil), ("Burger non végan", nil), ("Pizza végétarienne au jambon", nil),
        // Spanisch
        ("Hamburguesa vegana", .vegan), ("Bowl vegano con aguacate", .vegan), ("Lentejas estofadas (vegano)", .vegan), ("Chorizo vegano a la plancha", .vegan), ("Lasaña vegetariana", .vegetarian), ("Paella vegetariana", .vegetarian),
        ("Hamburguesa de ternera con mayonesa vegana", nil), ("Ensalada de atún y salsa vegana", nil), ("Pollo asado con guarnición vegetariana", nil), ("Tortilla de patatas con alioli vegano", nil),
        ("Bowl (puede ser vegano)", nil), ("Bocadillo de jamón con queso vegano", nil), ("Ensalada vegetariana con anchoas", nil),
        // Italienisch
        ("Burger vegano", .vegan), ("Zuppa di lenticchie (vegana)", .vegan), ("Polpette vegane al pomodoro", .vegan), ("Pizza vegana", .vegan), ("Lasagne vegetariane", .vegetarian), ("Parmigiana vegetariana", .vegetarian),
        ("Hamburger di manzo con maionese vegana", nil), ("Tagliata con contorno vegetariano", nil), ("Pizza al prosciutto con mozzarella vegana", nil), ("Insalata di pollo e salsa vegana", nil),
        ("Risotto (anche vegano)", nil), ("Pizza vegetariana con tonno", nil),
        // Portugiesisch
        ("Hambúrguer vegano", .vegan), ("Feijoada vegana", .vegan), ("Caril de grão (vegano)", .vegan), ("Lasanha vegetariana", .vegetarian), ("Strogonoff vegetariano de cogumelos", .vegetarian),
        ("Hambúrguer de vaca com maionese vegana", nil), ("Bacalhau com molho vegano", nil), ("Frango grelhado com acompanhamento vegetariano", nil), ("Francesinha com queijo vegano", nil), ("Tosta (pode ser vegana)", nil),
        ("Salada vegetariana com atum", nil),
        // Niederländisch
        ("Vegan burger met friet", .vegan), ("Veganistische bowl", .vegan), ("Linzensoep (vegan)", .vegan), ("Vegan bitterballen", .vegan), ("Vegetarische loempia", .vegetarian), ("Vegetarische lasagne met spinazie", .vegetarian),
        ("Rundvleesburger met vegan mayo", nil), ("Friet met vegan fritessaus", nil), ("Kipsaté met vegetarische kroepoek", nil), ("Broodje zalm en vegan roomkaas", nil), ("Pannenkoek (kan vegan)", nil), ("Vegetarische pizza met ham", nil),
        // Polnisch
        ("Wegański burger", .vegan), ("Wegańskie pierogi z kapustą", .vegan), ("Zupa z soczewicy (wegańska)", .vegan), ("Wegetariańska lasagne", .vegetarian), ("Wegetariańskie gołąbki", .vegetarian),
        ("Burger wołowy z wegańskim majonezem", nil), ("Kurczak z wegańskim sosem", nil), ("Sałatka z fetą i wegańskim dressingiem", nil), ("Naleśniki (można wegańskie)", nil), ("Wegetariańska pizza z szynką", nil)
    ]

    /// Zweite Liste, nach dem ersten Bau geschrieben und erst danach gemessen.
    static let zweite: [(name: String, soll: Restriction?)] = [
        ("Vegan Mac and Cheese", .vegan), ("Veganer Käsekuchen", .vegan), ("Vegan Cheeseburger", .vegan), ("Veganes Rührei", .vegan), ("Vegane Lasagne mit Linsenbolognese", .vegan), ("VEGAN: Kichererbsen-Curry", .vegan),
        ("Kürbissuppe - vegan", .vegan), ("Vegan-Burger", .vegan), ("Spaghetti Bolognese vegan", .vegan), ("Tagliatelle al ragù vegano", .vegan), ("Vegan ramen with tofu", .vegan), ("Sushi végétarien", .vegetarian),
        ("Quiche végétarienne au fromage", .vegetarian), ("Vegetarische Käsespätzle", .vegetarian), ("Veganes Thai-Curry mit Kokosmilch", .vegan), ("Vegan ice cream", .vegan), ("Tofu-Bowl mit Erdnusssoße (vegan)", .vegan), ("Vegetarian English breakfast with eggs", .vegetarian),
        ("Veganer Döner", .vegan), ("Kebab vegetariano", .vegetarian), ("Pommes vegane Mayo", nil), ("Burger, vegan bun", nil), ("Rindersteak vegan paniert", nil), ("Schnitzel vegane Soße", nil),
        ("Hähnchen auf veganem Reis", nil), ("Vegan or chicken curry", nil), ("Rind / Vegan", nil), ("Chicken veggie stir fry", nil), ("Burger mit Mayo (vegan)", nil), ("Vegetarische Bowl mit Thunfisch", nil),
        ("Pasta senza opzione vegana", nil), ("Wrap con salsa vegana", nil), ("Non-vegan brownie", nil), ("Kartoffeln, dazu vegane Creme", nil), ("Pizza (vegan cheese available)", nil), ("Pizza (vegan cheese)", nil),
        ("Burger beef vegan sauce", nil), ("Kaas en vegan broodje", nil), ("Cheese platter, vegan wine", nil), ("Fast vegane Bowl", nil), ("Schnitzel vom Schwein vegetarische Beilage", nil), ("Pulled Pork vegan style", nil),
        ("Croissant vegan butter", nil), ("Vegane Gemüsepfanne mit Hähnchenstreifen", nil), ("Gemüse mit vegetarischem Burger-Patty", nil), ("Waffle vegan syrup", nil), ("Garnelen vegan", nil)
    ]
}
