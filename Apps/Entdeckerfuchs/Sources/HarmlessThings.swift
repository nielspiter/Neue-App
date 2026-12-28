import Foundation

/// Die einzige Liste, die einen Fund von „Erst einen Erwachsenen fragen“ befreit. Bewusst kurz: weiche oder große, glatte Dinge aus
/// Zimmer und Straße, die nichts Spitzes, Heißes, Elektrisches, Zerbrechliches oder Verschluckbares haben und deren Wort in der
/// jeweiligen Sprache nichts Gefährliches bedeuten kann („balle“ ist auf Französisch auch eine Kugel, darum fehlt es).
/// Nicht aufnehmen: Essen, Lebendiges, Glas, Fahrzeuge, Kleinteile, Schnüre, Spielzeug, das etwas Gefährliches nachahmt, und Möbel, die beim
/// Klettern umkippen (Schrank, Regal, Kommode).
/// Ein fehlendes Wort kostet nur einen freundlichen Hinweis. Ein falsches Wort nimmt einem Kind den Schutz.
enum HarmlessThings {
    struct Rule: Equatable {
        /// Inhalt unbekannt (Rucksack, Koffer, Karton): Draußen Gefundenes ist nie sicher harmlos.
        var indoorsOnly = false
        /// Nur der Löffel darf aus Metall sein. Ein Ball aus Metall kann etwas ganz anderes sein.
        var allowsMetal = false
    }

    /// Steht der ganze Name auf der Liste? Verglichen werden ganze Wörter; davor oder danach darf nur eine Farbe oder „groß“ stehen.
    static func contains(_ name: String, language: String) -> Bool { rule(for: name, language: language) != nil }

    static func rule(for name: String, language: String) -> Rule? {
        guard let names = names[language] else { return nil }
        let plain = WordPattern.plain(name)
        return names[plain] ?? names[withoutColor(plain, language: language)]
    }

    /// „roter ball“ → „ball“, schon in `WordPattern.plain`.
    static func withoutColor(_ plain: String, language: String) -> String {
        guard let extras = extras[language] else { return plain }
        return plain.split(separator: " ").filter { !extras.contains(String($0)) }.joined(separator: " ")
    }

    private static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private static let names: [String: [String: Rule]] = {
        var out: [String: [String: Rule]] = [:]
        for (list, rule) in [(source, Rule()), (indoors, Rule(indoorsOnly: true)), (spoons, Rule(allowsMetal: true))] {
            for line in list.split(separator: "\n") {
                for (code, cell) in zip(languages, line.split(separator: "|")) {
                    for name in cell.split(separator: "/") { out[code, default: [:]][WordPattern.plain(String(name))] = rule }
                }
            }
        }
        return out
    }()

    private static let extras: [String: Set<String>] = extraWords.mapValues { Set($0.split(separator: " ").map(String.init)) }

    /// Farben und „groß“, klein geschrieben und ohne Akzente. „Klein“ fehlt mit Absicht: Kleines kann man verschlucken.
    private static let extraWords: [String: String] = [
        "de": "roter rote rotes blauer blaue blaues gruner grune grunes gelber gelbe gelbes weisser weisse weisses schwarzer schwarze schwarzes brauner braune braunes grauer graue graues bunter bunte buntes rosa lila grosser grosse grosses",
        "en": "red blue green yellow white black brown grey gray pink purple orange colourful colorful big large",
        "fr": "rouge bleu bleue vert verte jaune blanc blanche noir noire marron gris grise rose violet violette colore coloree grand grande",
        "es": "rojo roja azul verde amarillo amarilla blanco blanca negro negra marron gris rosa morado morada grande",
        "it": "rosso rossa blu verde giallo gialla bianco bianca nero nera marrone grigio grigia rosa viola grande",
        "pt": "vermelho vermelha azul verde amarelo amarela branco branca preto preta castanho castanha cinzento cinzenta rosa roxo roxa grande",
        "nl": "rode rood blauwe blauw groene groen gele geel witte wit zwarte zwart bruine bruin grijze grijs roze paarse paars grote groot",
        "pl": "czerwony czerwona czerwone niebieski niebieska niebieskie zielony zielona zielone zolty zolta zolte bialy biala biale czarny czarna czarne brazowy brazowa brazowe szary szara szare rozowy rozowa rozowe duzy duza duze"
    ]

    /// Je Zeile ein Ding: Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch, `/` trennt gleichwertige Namen.
    private static let source = """
    Stuhl/Holzstuhl|Chair/Wooden chair|Chaise/Chaise en bois|Silla/Silla de madera|Sedia/Sedia di legno|Cadeira/Cadeira de madeira|Stoel/Houten stoel|Krzesło/Drewniane krzesło
    Tisch/Holztisch/Esstisch|Table/Dining table|Table|Mesa|Tavolo|Mesa|Tafel|Stół/Stolik
    Schreibtisch|Desk|Bureau|Escritorio|Scrivania|Secretária|Bureau|Biurko
    Sofa/Couch|Sofa/Couch|Canapé|Sofá|Divano|Sofá|Sofa|Sofa/Kanapa
    Sessel|Armchair|Fauteuil|Sillón|Poltrona|Poltrona|Fauteuil/Leunstoel|Fotel
    Bett/Kinderbett|Bed|Lit|Cama|Letto|Cama|Bed|Łóżko
    Matratze|Mattress|Matelas|Colchón|Materasso|Colchão|Matras|Materac
    Kissen/Kopfkissen/Sofakissen|Pillow/Cushion|Oreiller/Coussin|Almohada/Cojín|Cuscino|Almofada|Kussen|Poduszka
    Decke/Bettdecke/Wolldecke/Kuscheldecke|Blanket/Duvet|Couverture/Couette|Manta/Edredón|Coperta/Piumone|Cobertor/Manta|Deken/Dekbed|Koc/Kołdra
    Teppich|Carpet/Rug|Tapis|Alfombra|Tappeto|Tapete|Tapijt/Vloerkleed|Dywan
    Tür|Door|Porte|Puerta|Porta|Porta|Deur|Drzwi
    Buch/Bilderbuch/Kinderbuch|Book/Picture book/Children's book|Livre|Libro|Libro|Livro|Boek/Prentenboek/Kinderboek|Książka
    Heft/Schulheft|Notebook/Exercise book|Cahier|Cuaderno|Quaderno|Caderno|Schrift|Zeszyt
    Malbuch|Colouring book/Coloring book|Cahier de coloriage|Libro para colorear|Libro da colorare/Album da colorare|Livro de colorir|Kleurboek|Kolorowanka
    Zeitung|Newspaper|Journal|Periódico|Giornale|Jornal|Krant|Gazeta
    Postkarte|Postcard|Carte postale|Tarjeta postal|Cartolina|Postal|Ansichtkaart|Pocztówka
    Kalender|Calendar|Calendrier|Calendario|Calendario|Calendário|Kalender|Kalendarz
    Papier|Paper|Papier|Papel|Foglio di carta|Papel|Papier|Papier
    Zeichnung/Bild|Drawing/Picture|Dessin|Dibujo|Disegno|Desenho|Tekening|Rysunek/Obrazek
    Korb/Wäschekorb|Basket/Laundry basket|Panier|Cesta|Cesto/Cestino|Cesto|Mand/Wasmand|Koszyk/Kosz na pranie
    Ball/Fußball/Wasserball|Ball/Football/Beach ball|Ballon de football/Ballon de foot/Ballon de plage|Pelota/Balón/Balón de fútbol|Palla/Pallone/Pallone da calcio|Bola/Bola de futebol|Bal/Voetbal/Strandbal|Piłka/Piłka nożna/Piłka plażowa
    Teddybär/Teddy|Teddy bear/Teddy|Ours en peluche/Nounours|Osito de peluche/Oso de peluche|Orsacchiotto|Urso de peluche/Ursinho de peluche|Teddybeer|Miś pluszowy/Pluszowy miś
    Kuscheltier/Plüschtier/Stofftier|Cuddly toy/Soft toy/Stuffed animal|Peluche/Doudou|Peluche|Peluche|Peluche|Knuffel/Knuffeldier|Pluszak/Maskotka/Przytulanka
    Puppe/Stoffpuppe|Doll/Rag doll|Poupée|Muñeca|Bambola|Boneca|Pop/Lappenpop|Lalka
    Schaukelpferd|Rocking horse|Cheval à bascule|Caballito balancín|Cavallo a dondolo|Cavalo de baloiço|Hobbelpaard|Koń na biegunach
    Bauklötze/Holzklötze|Wooden blocks/Building blocks|Cubes en bois|Bloques de madera|Cubi di legno|Cubos de madeira|Houten blokken|Drewniane klocki
    Schuh/Schuhe/Turnschuh|Shoe/Shoes/Trainer/Sneaker|Chaussure/Chaussures/Basket|Zapato/Zapatos/Zapatilla|Scarpa/Scarpe|Sapato/Sapatos/Sapatilha|Schoen/Schoenen|But/Buty
    Hausschuh/Hausschuhe|Slipper/Slippers|Chausson/Chaussons|Zapatilla de casa|Pantofola/Pantofole|Pantufa/Pantufas|Pantoffel/Pantoffels|Kapeć/Kapcie
    Gummistiefel|Wellington boots/Rubber boots/Wellies|Bottes en caoutchouc/Bottes de pluie|Botas de agua|Stivali di gomma|Galochas|Regenlaarzen|Kalosze
    Socke/Socken|Sock/Socks|Chaussette/Chaussettes|Calcetín/Calcetines|Calzino/Calzini|Meia/Meias|Sok/Sokken|Skarpetka/Skarpetki
    Mütze/Wollmütze|Woolly hat/Beanie|Bonnet|Gorro|Berretto|Gorro|Muts|Czapka
    Jacke/Mantel|Jacket/Coat|Veste/Manteau|Chaqueta/Abrigo|Giacca/Cappotto|Casaco|Jas|Kurtka/Płaszcz
    Pullover/Pulli|Jumper/Sweater|Pull|Jersey|Maglione|Camisola|Trui|Sweter
    Hose/Kleid/Rock|Trousers/Dress/Skirt|Pantalon/Robe/Jupe|Pantalón/Vestido/Falda|Pantaloni/Vestito/Gonna|Calças/Vestido/Saia|Broek/Jurk/Rok|Spodnie/Sukienka/Spódnica
    T-Shirt/Hemd|T-shirt/Shirt|T-shirt/Chemise|Camiseta/Camisa|Maglietta/Camicia|T-shirt/Camisa|T-shirt/Overhemd|Koszulka/Koszula
    Schlafanzug|Pyjamas/Pajamas|Pyjama|Pijama|Pigiama|Pijama|Pyjama|Piżama
    Handtuch|Towel|Serviette de bain/Serviette de toilette|Toalla|Asciugamano|Toalha|Handdoek|Ręcznik
    Waschlappen|Washcloth/Flannel|Gant de toilette|Manopla de baño|Guanto da bagno|Luva de banho|Washandje|Myjka
    Brotdose|Lunch box|Boîte à goûter|Fiambrera|Portamerenda|Lancheira|Broodtrommel|Śniadaniówka
    Haus|House|Maison|Casa|Casa|Casa|Huis|Dom
    Kirche|Church|Église|Iglesia|Chiesa|Igreja|Kerk|Kościół
    Schule|School|École|Escuela|Scuola|Escola|School|Szkoła
    Museum|Museum|Musée|Museo|Museo|Museu|Museum|Muzeum
    Rathaus|Town hall|Mairie|Ayuntamiento|Municipio|Câmara municipal|Stadhuis|Ratusz
    Parkbank|Park bench/Bench|Banc|Banco del parque|Panchina|Banco de jardim|Bankje|Ławka
    Wolke/Wolken|Cloud/Clouds|Nuage/Nuages|Nube/Nubes|Nuvola/Nuvole|Nuvem/Nuvens|Wolk/Wolken|Chmura/Chmury
    Regenbogen|Rainbow|Arc-en-ciel|Arcoíris|Arcobaleno|Arco-íris|Regenboog|Tęcza
    Mond|Moon|Lune|Luna|Luna|Lua|Maan|Księżyc
    """

    private static let indoors = """
    Karton/Pappkarton|Cardboard box|Carton/Boîte en carton|Caja de cartón|Scatola di cartone|Caixa de cartão|Kartonnen doos|Pudełko kartonowe
    Rucksack/Schulranzen|Backpack/School bag|Sac à dos/Cartable|Mochila|Zaino|Mochila|Rugzak/Schooltas|Plecak/Tornister
    Koffer|Suitcase|Valise|Maleta|Valigia|Mala de viagem|Reiskoffer|Walizka
    """

    private static let spoons = """
    Löffel/Holzlöffel/Kochlöffel|Spoon/Wooden spoon|Cuillère/Cuillère en bois|Cuchara/Cuchara de madera|Cucchiaio/Cucchiaio di legno|Colher/Colher de pau|Lepel/Houten lepel|Łyżka/Drewniana łyżka
    """
}
