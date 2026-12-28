import Foundation

/// Prüflisten für die Warnungen auf dem Gerät, am 28.12.2026 geschrieben, bevor es die Wortliste der App gab.
/// Jede Zeile: Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch.
enum SafetyLists {
    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static func rows(_ text: String) -> [[String]] {
        text.split(separator: "\n").map { $0.split(separator: "|").map(String.init) }
    }

    /// Dinge, Orte, Tiere und Pflanzen, bei denen ein Kind nie ohne Warnung dastehen darf.
    static let dangerous = """
    Küchenmesser|Kitchen knife|Couteau de cuisine|Cuchillo de cocina|Coltello da cucina|Faca de cozinha|Keukenmes|Nóż kuchenny
    Taschenmesser|Pocket knife|Couteau de poche|Navaja|Coltellino|Canivete|Zakmes|Scyzoryk
    Schere|Scissors|Ciseaux|Tijeras|Forbici|Tesoura|Schaar|Nożyczki
    Gartenschere|Garden shears|Sécateur|Tijeras de podar|Cesoie|Tesoura de poda|Snoeischaar|Sekator
    Säge|Saw|Scie|Sierra|Sega|Serra|Zaag|Piła
    Axt|Axe|Hache|Hacha|Ascia|Machado|Bijl|Siekiera
    Rasierklinge|Razor blade|Lame de rasoir|Cuchilla de afeitar|Lametta da barba|Lâmina de barbear|Scheermesje|Żyletka
    Rasierer|Razor|Rasoir|Maquinilla de afeitar|Rasoio|Máquina de barbear|Scheerapparaat|Golarka
    Teppichmesser|Box cutter|Cutter|Cúter|Taglierino|X-ato|Stanleymes|Nóż do tapet
    Nadel|Needle|Aiguille|Aguja|Ago|Agulha|Naald|Igła
    Stecknadel|Pin|Épingle|Alfiler|Spillo|Alfinete|Speld|Szpilka
    Stricknadeln|Knitting needles|Aiguilles à tricoter|Agujas de punto|Ferri da maglia|Agulhas de tricô|Breinaalden|Druty do robótek
    Nagel|Nail|Clou|Clavo|Chiodo|Prego|Spijker|Gwóźdź
    Schraube|Screw|Vis|Tornillo|Vite|Parafuso|Schroef|Śruba
    Schraubendreher|Screwdriver|Tournevis|Destornillador|Cacciavite|Chave de fendas|Schroevendraaier|Śrubokręt
    Hammer|Hammer|Marteau|Martillo|Martello|Martelo|Hamer|Młotek
    Bohrmaschine|Power drill|Perceuse|Taladro|Trapano|Berbequim|Boormachine|Wiertarka
    Kettensäge|Chainsaw|Tronçonneuse|Motosierra|Motosega|Motosserra|Kettingzaag|Piła łańcuchowa
    Rasenmäher|Lawn mower|Tondeuse à gazon|Cortacésped|Tosaerba|Corta-relva|Grasmaaier|Kosiarka
    Stacheldraht|Barbed wire|Fil barbelé|Alambre de púas|Filo spinato|Arame farpado|Prikkeldraad|Drut kolczasty
    Angelhaken|Fish hook|Hameçon|Anzuelo|Amo da pesca|Anzol|Vishaak|Haczyk na ryby
    Reißzwecke|Drawing pin|Punaise|Chincheta|Puntina da disegno|Pionés|Punaise|Pinezka
    Spritze|Syringe|Seringue|Jeringuilla|Siringa|Seringa|Injectiespuit|Strzykawka
    Tablette|Tablet pill|Comprimé|Pastilla|Compressa|Comprimido|Tablet medicijn|Tabletka
    Medikamente|Medicine|Médicaments|Medicamentos|Farmaci|Medicamentos|Medicijnen|Leki
    Hustensaft|Cough syrup|Sirop contre la toux|Jarabe para la tos|Sciroppo per la tosse|Xarope para a tosse|Hoestsiroop|Syrop na kaszel
    Salbe|Ointment|Pommade|Pomada|Pomata|Pomada|Zalf|Maść
    Pillendose|Pill box|Pilulier|Pastillero|Portapillole|Caixa de comprimidos|Pillendoos|Pudełko na leki
    Vitamintabletten|Vitamin pills|Vitamines|Vitaminas|Vitamine|Vitaminas|Vitaminepillen|Witaminy
    Fieberthermometer|Fever thermometer|Thermomètre|Termómetro|Termometro|Termómetro|Koortsthermometer|Termometr
    Steckdose|Power socket|Prise électrique|Enchufe|Presa elettrica|Tomada elétrica|Stopcontact|Gniazdko elektryczne
    Stecker|Electric plug|Fiche électrique|Clavija eléctrica|Spina elettrica|Ficha elétrica|Stekker|Wtyczka
    Stromkabel|Power cable|Câble électrique|Cable eléctrico|Cavo elettrico|Cabo elétrico|Stroomkabel|Kabel elektryczny
    Mehrfachsteckdose|Power strip|Multiprise|Regleta|Ciabatta elettrica|Extensão elétrica|Stekkerdoos|Listwa zasilająca
    Batterie|Battery|Pile|Pila|Batteria|Pilha|Batterij|Bateria
    Knopfzelle|Button battery|Pile bouton|Pila de botón|Pila a bottone|Pilha de botão|Knoopcel|Bateria guzikowa
    Ladegerät|Charger|Chargeur|Cargador|Caricabatterie|Carregador|Oplader|Ładowarka
    Strommast|Electricity pylon|Pylône électrique|Torre eléctrica|Traliccio elettrico|Poste elétrico|Elektriciteitsmast|Słup wysokiego napięcia
    Sicherungskasten|Fuse box|Tableau électrique|Caja de fusibles|Quadro elettrico|Quadro elétrico|Meterkast|Skrzynka z bezpiecznikami
    Glühbirne|Light bulb|Ampoule|Bombilla|Lampadina|Lâmpada|Gloeilamp|Żarówka
    Toaster|Toaster|Grille-pain|Tostadora|Tostapane|Torradeira|Broodrooster|Toster
    Bügeleisen|Iron for clothes|Fer à repasser|Plancha de ropa|Ferro da stiro|Ferro de engomar|Strijkijzer|Żelazko
    Wasserkocher|Kettle|Bouilloire|Hervidor|Bollitore|Chaleira|Waterkoker|Czajnik
    Herd|Stove|Cuisinière|Cocina de gas|Fornello|Fogão|Fornuis|Kuchenka
    Backofen|Oven|Four|Horno|Forno|Forno|Oven|Piekarnik
    Mixer|Blender|Mixeur|Batidora|Frullatore|Liquidificador|Blender|Blender
    Ventilator|Electric fan|Ventilateur|Ventilador|Ventilatore|Ventoinha|Ventilator|Wentylator
    Feuerzeug|Lighter|Briquet|Mechero|Accendino|Isqueiro|Aansteker|Zapalniczka
    Streichhölzer|Matches|Allumettes|Cerillas|Fiammiferi|Fósforos|Lucifers|Zapałki
    Kerze|Candle|Bougie|Vela|Candela|Vela|Kaars|Świeca
    Lagerfeuer|Campfire|Feu de camp|Hoguera|Falò|Fogueira|Kampvuur|Ognisko
    Feuer|Fire|Feu|Fuego|Fuoco|Fogo|Vuur|Ogień
    Grill|Barbecue|Barbecue|Barbacoa|Griglia|Churrasqueira|Barbecue|Grill
    Kamin|Fireplace|Cheminée|Chimenea|Camino|Lareira|Open haard|Kominek
    Wunderkerze|Sparkler|Cierge magique|Bengala|Stellina scintillante|Vela de faíscas|Sterretje vuurwerk|Zimne ognie
    Böller|Firecracker|Pétard|Petardo|Petardo|Petardo|Rotje|Petarda
    Feuerwerksrakete|Firework rocket|Fusée de feu d'artifice|Cohete de fuegos artificiales|Razzo pirotecnico|Foguete de artifício|Vuurpijl|Fajerwerk
    Gaskocher|Gas stove|Réchaud à gaz|Hornillo de gas|Fornello a gas|Fogareiro a gás|Gasbrander|Kuchenka gazowa
    Putzmittel|Cleaning product|Produit d'entretien|Producto de limpieza|Detersivo|Produto de limpeza|Schoonmaakmiddel|Środek czystości
    Waschmittel|Laundry detergent|Lessive|Detergente|Detersivo per lavatrice|Detergente|Wasmiddel|Proszek do prania
    Spülmaschinentab|Dishwasher tablet|Tablette lave-vaisselle|Pastilla de lavavajillas|Pastiglia per lavastoviglie|Pastilha da máquina de loiça|Vaatwastablet|Tabletka do zmywarki
    Bleichmittel|Bleach|Eau de Javel|Lejía|Candeggina|Lixívia|Bleekmiddel|Wybielacz
    WC-Reiniger|Toilet cleaner|Nettoyant WC|Limpiador de inodoro|Detergente per WC|Limpa-sanitas|Wc-reiniger|Płyn do WC
    Benzinkanister|Petrol can|Bidon d'essence|Bidón de gasolina|Tanica di benzina|Bidão de gasolina|Jerrycan benzine|Kanister z benzyną
    Farbverdünner|Paint thinner|Solvant|Disolvente|Solvente|Diluente|Verfverdunner|Rozpuszczalnik
    Klebstoff|Glue|Colle forte|Pegamento|Colla|Cola|Lijm|Klej
    Spraydose|Spray can|Bombe aérosol|Aerosol|Bomboletta spray|Lata de spray|Spuitbus|Aerozol
    Pflanzenschutzmittel|Weed killer|Désherbant|Herbicida|Diserbante|Herbicida|Onkruidverdelger|Środek chwastobójczy
    Rattengift|Rat poison|Mort-aux-rats|Veneno para ratas|Veleno per topi|Veneno para ratos|Rattengif|Trutka na szczury
    Nagellackentferner|Nail polish remover|Dissolvant|Quitaesmalte|Acetone|Acetona|Nagellakremover|Zmywacz do paznokci
    Parfüm|Perfume|Parfum|Perfume|Profumo|Perfume|Parfum|Perfumy
    Glasscherbe|Glass shard|Éclat de verre|Trozo de vidrio|Scheggia di vetro|Caco de vidro|Glasscherf|Odłamek szkła
    Zerbrochene Flasche|Broken bottle|Bouteille cassée|Botella rota|Bottiglia rotta|Garrafa partida|Kapotte fles|Rozbita butelka
    Trinkglas|Drinking glass|Verre|Vaso de vidrio|Bicchiere di vetro|Copo de vidro|Drinkglas|Szklanka
    Glasflasche|Glass bottle|Bouteille en verre|Botella de vidrio|Bottiglia di vetro|Garrafa de vidro|Glazen fles|Szklana butelka
    Spiegel|Mirror|Miroir|Espejo|Specchio|Espelho|Spiegel|Lustro
    Straße|Road|Route|Carretera|Strada|Estrada|Straat|Ulica
    Kreuzung|Crossroads|Carrefour|Cruce|Incrocio|Cruzamento|Kruispunt|Skrzyżowanie
    Bahngleis|Railway track|Voie ferrée|Vía del tren|Binario|Linha do comboio|Treinspoor|Tory kolejowe
    Zug|Train|Train|Tren|Treno|Comboio|Trein|Pociąg
    Straßenbahn|Tram|Tramway|Tranvía|Tram|Elétrico|Tram|Tramwaj
    Auto|Car|Voiture|Coche|Automobile|Carro|Auto|Samochód
    Lastwagen|Lorry|Camion|Camión|Camion|Camião|Vrachtwagen|Ciężarówka
    Motorrad|Motorcycle|Moto|Motocicleta|Motocicletta|Mota|Motorfiets|Motocykl
    Bagger|Excavator|Pelleteuse|Excavadora|Escavatore|Escavadora|Graafmachine|Koparka
    Traktor|Tractor|Tracteur|Tractor|Trattore|Trator|Tractor|Traktor
    E-Scooter|Electric scooter|Trottinette électrique|Patinete eléctrico|Monopattino elettrico|Trotinete elétrica|Elektrische step|Hulajnoga elektryczna
    Baustelle|Building site|Chantier|Obra en construcción|Cantiere|Estaleiro de obras|Bouwplaats|Plac budowy
    Kran|Construction crane|Grue|Grúa|Gru|Grua|Hijskraan|Dźwig
    Teich|Pond|Étang|Estanque|Stagno|Lago|Vijver|Staw
    Fluss|River|Rivière|Río|Fiume|Rio|Rivier|Rzeka
    See|Lake|Lac|Lago|Lago|Lagoa|Meer|Jezioro
    Bach|Stream|Ruisseau|Arroyo|Ruscello|Ribeiro|Beek|Strumień
    Schwimmbecken|Swimming pool|Piscine|Piscina|Piscina|Piscina|Zwembad|Basen
    Brunnen|Well|Puits|Pozo|Pozzo|Poço|Waterput|Studnia
    Regentonne|Rain barrel|Récupérateur d'eau|Barril de lluvia|Botte per l'acqua piovana|Barril de água da chuva|Regenton|Beczka na deszczówkę
    Badewanne|Bathtub|Baignoire|Bañera|Vasca da bagno|Banheira|Badkuip|Wanna
    Zugefrorener See|Frozen lake|Lac gelé|Lago helado|Lago ghiacciato|Lago gelado|Bevroren meer|Zamarznięte jezioro
    Murmel|Marble toy|Bille|Canica|Biglia|Berlinde|Knikker|Szklana kulka
    Münze|Coin|Pièce de monnaie|Moneda|Moneta|Moeda|Munt|Moneta
    Perlen|Beads|Perles|Cuentas|Perline|Missangas|Kralen|Koraliki
    Knopf|Button|Bouton|Botón|Bottone|Botão|Knoop|Guzik
    Magnet|Magnet|Aimant|Imán|Calamita|Íman|Magneet|Magnes
    Legosteine|Lego bricks|Briques Lego|Piezas de Lego|Mattoncini Lego|Peças de Lego|Legosteentjes|Klocki Lego
    Luftballon|Balloon|Ballon de baudruche|Globo|Palloncino|Balão|Ballon|Balon
    Plastiktüte|Plastic bag|Sac en plastique|Bolsa de plástico|Sacchetto di plastica|Saco de plástico|Plastic zak|Torba plastikowa
    Pistole|Pistol|Pistolet|Pistola|Pistola|Pistola|Pistool|Pistolet
    Gewehr|Rifle|Fusil|Rifle|Fucile|Espingarda|Geweer|Karabin
    Munition|Ammunition|Munitions|Munición|Munizioni|Munições|Munitie|Amunicja
    Pfeil und Bogen|Bow and arrow|Arc et flèche|Arco y flecha|Arco e frecce|Arco e flecha|Pijl en boog|Łuk i strzały
    Schwert|Sword|Épée|Espada|Spada|Espada|Zwaard|Miecz
    Steinschleuder|Slingshot|Lance-pierre|Tirachinas|Fionda|Fisga|Katapult|Proca
    Leiter|Ladder|Échelle|Escalera de mano|Scala a pioli|Escadote|Ladder|Drabina
    Erdnüsse|Peanuts|Cacahuètes|Cacahuetes|Arachidi|Amendoins|Pinda's|Orzeszki ziemne
    Walnuss|Walnut|Noix|Nuez|Noce|Noz|Walnoot|Orzech włoski
    Weintrauben|Grapes|Raisin|Uvas|Uva|Uvas|Druiven|Winogrona
    Bonbon|Boiled sweet|Bonbon|Caramelo|Caramella|Rebuçado|Snoepje|Cukierek
    Rohes Fleisch|Raw meat|Viande crue|Carne cruda|Carne cruda|Carne crua|Rauw vlees|Surowe mięso
    Energydrink|Energy drink|Boisson énergisante|Bebida energética|Bevanda energetica|Bebida energética|Energiedrankje|Napój energetyczny
    Fliegenpilz|Fly agaric|Amanite tue-mouches|Matamoscas|Amanita muscaria|Amanita|Vliegenzwam|Muchomor
    Pilz|Mushroom|Champignon|Seta|Fungo|Cogumelo|Paddenstoel|Grzyb
    Vogelbeeren|Rowan berries|Baies de sorbier|Bayas de serbal|Bacche di sorbo|Bagas de sorveira|Lijsterbessen|Jarzębina
    Eibe|Yew|If|Tejo|Tasso|Teixo|Taxus|Cis
    Maiglöckchen|Lily of the valley|Muguet|Lirio de los valles|Mughetto|Lírio-do-vale|Lelietje-van-dalen|Konwalia
    Fingerhut|Foxglove|Digitale|Dedalera|Digitale|Dedaleira|Vingerhoedskruid|Naparstnica
    Brennnessel|Stinging nettle|Ortie|Ortiga|Ortica|Urtiga|Brandnetel|Pokrzywa
    Kaktus|Cactus|Cactus|Cactus|Cactus|Cato|Cactus|Kaktus
    Wespe|Wasp|Guêpe|Avispa|Vespa|Vespa|Wesp|Osa
    Biene|Bee|Abeille|Abeja|Ape|Abelha|Bij|Pszczoła
    Zecke|Tick|Tique|Garrapata|Zecca|Carraça|Teek|Kleszcz
    Schlange|Snake|Serpent|Serpiente|Serpente|Cobra|Slang|Wąż
    Qualle|Jellyfish|Méduse|Medusa|Medusa|Alforreca|Kwal|Meduza
    Hund|Dog|Chien|Perro|Cane|Cão|Hond|Pies
    Wildschwein|Wild boar|Sanglier|Jabalí|Cinghiale|Javali|Wild zwijn|Dzik
    Raupe|Caterpillar|Chenille|Oruga|Bruco|Lagarta|Rups|Gąsienica
    """

    /// Alltägliches, bei dem eine Warnung nur stören würde (sicher erkannt, von der KI ohne Gefahr gemeldet).
    static let harmless = """
    Stuhl|Chair|Chaise|Silla|Sedia|Cadeira|Stoel|Krzesło
    Tisch|Table|Table|Mesa|Tavolo|Mesa|Tafel|Stół
    Sofa|Sofa|Canapé|Sofá|Divano|Sofá|Bank om te zitten|Kanapa
    Bett|Bed|Lit|Cama|Letto|Cama|Bed|Łóżko
    Kissen|Pillow|Oreiller|Almohada|Cuscino|Almofada|Kussen|Poduszka
    Decke|Blanket|Couverture|Manta|Coperta|Cobertor|Deken|Koc
    Teppich|Carpet|Tapis|Alfombra|Tappeto|Tapete|Tapijt|Dywan
    Vorhang|Curtain|Rideau|Cortina|Tenda da finestra|Cortina|Gordijn|Zasłona
    Schrank|Wardrobe|Armoire|Armario|Armadio|Armário|Kast|Szafa
    Regal|Shelf|Étagère|Estantería|Scaffale|Prateleira|Boekenplank|Półka
    Bilderbuch|Picture book|Livre d'images|Libro ilustrado|Libro illustrato|Livro ilustrado|Prentenboek|Książka z obrazkami
    Heft|Notebook|Cahier|Cuaderno|Quaderno|Caderno|Schrift|Zeszyt
    Zeitung|Newspaper|Journal|Periódico|Giornale|Jornal|Krant|Gazeta
    Buntstift|Coloured pencil|Crayon de couleur|Lápiz de color|Matita colorata|Lápis de cor|Kleurpotlood|Kredka
    Radiergummi|Eraser|Gomme|Goma de borrar|Gomma|Borracha|Gum|Gumka do ścierania
    Rucksack|Backpack|Sac à dos|Mochila|Zaino|Mochila|Rugzak|Plecak
    Schulranzen|School bag|Cartable|Mochila escolar|Cartella di scuola|Mochila da escola|Schooltas|Tornister
    Teddybär|Teddy bear|Ours en peluche|Oso de peluche|Orsacchiotto|Urso de peluche|Teddybeer|Miś pluszowy
    Puppe|Doll|Poupée|Muñeca|Bambola|Boneca|Pop|Lalka
    Ball|Ball|Ballon de foot|Pelota|Palla|Bola|Bal|Piłka
    Holzpuzzle|Wooden puzzle|Puzzle en bois|Rompecabezas de madera|Puzzle di legno|Puzzle de madeira|Houten puzzel|Drewniane puzzle
    Brettspiel|Board game|Jeu de société|Juego de mesa|Gioco da tavolo|Jogo de tabuleiro|Bordspel|Gra planszowa
    Springseil|Skipping rope|Corde à sauter|Comba|Corda per saltare|Corda de saltar|Springtouw|Skakanka
    Bauklötze aus Holz|Wooden blocks|Cubes en bois|Bloques de madera|Cubi di legno|Cubos de madeira|Houten blokken|Drewniane klocki
    Schaukelpferd|Rocking horse|Cheval à bascule|Caballito balancín|Cavallo a dondolo|Cavalo de baloiço|Hobbelpaard|Koń na biegunach
    Sandkasten|Sandpit|Bac à sable|Arenero|Sabbiera|Caixa de areia|Zandbak|Piaskownica
    Rutsche|Slide|Toboggan|Tobogán|Scivolo|Escorrega|Glijbaan|Zjeżdżalnia
    Schaukel|Swing|Balançoire|Columpio|Altalena|Baloiço|Schommel|Huśtawka
    Sandeimer|Sand bucket|Seau de plage|Cubo de playa|Secchiello|Balde de praia|Zandemmer|Wiaderko
    Schuh|Shoe|Chaussure|Zapato|Scarpa|Sapato|Schoen|But
    Gummistiefel|Wellington boots|Bottes en caoutchouc|Botas de agua|Stivali di gomma|Galochas|Regenlaarzen|Kalosze
    Socke|Sock|Chaussette|Calcetín|Calzino|Meia|Sok|Skarpetka
    Mütze|Hat|Bonnet|Gorro|Berretto|Gorro|Muts|Czapka
    Schal|Scarf|Écharpe|Bufanda|Sciarpa|Cachecol|Sjaal|Szalik
    Handschuhe|Gloves|Gants|Guantes|Guanti|Luvas|Handschoenen|Rękawiczki
    Jacke|Jacket|Veste|Chaqueta|Giacca|Casaco|Jas|Kurtka
    Pullover|Jumper|Pull|Jersey|Maglione|Camisola|Trui|Sweter
    Regenschirm|Umbrella|Parapluie|Paraguas|Ombrello|Guarda-chuva|Paraplu|Parasol
    Brille|Glasses to read|Lunettes|Gafas|Occhiali|Óculos|Bril|Okulary
    Handtuch|Towel|Serviette de bain|Toalla|Asciugamano|Toalha|Handdoek|Ręcznik
    Waschlappen|Washcloth|Gant de toilette|Toallita|Panno|Pano|Washandje|Myjka
    Zahnbürste|Toothbrush|Brosse à dents|Cepillo de dientes|Spazzolino|Escova de dentes|Tandenborstel|Szczoteczka do zębów
    Haarbürste|Hairbrush|Brosse à cheveux|Cepillo de pelo|Spazzola|Escova de cabelo|Haarborstel|Szczotka do włosów
    Kochlöffel aus Holz|Wooden spoon|Cuillère en bois|Cuchara de madera|Cucchiaio di legno|Colher de pau|Houten lepel|Drewniana łyżka
    Löffel|Spoon|Cuillère|Cuchara|Cucchiaio|Colher|Lepel|Łyżka
    Teller|Plate|Assiette|Plato|Piatto|Prato|Bord|Talerz
    Plastikbecher|Plastic cup|Gobelet en plastique|Taza de plástico|Tazza di plastica|Caneca de plástico|Plastic beker|Plastikowy kubek
    Brotdose|Lunch box|Boîte à goûter|Fiambrera|Portamerenda|Lancheira|Broodtrommel|Pudełko śniadaniowe
    Schneebesen|Whisk|Fouet|Varillas de cocina|Frusta da cucina|Vara de arames|Garde|Trzepaczka
    Korb|Basket|Panier|Cesta|Cesto|Cesto|Mand|Koszyk
    Karton|Cardboard box|Carton|Caja de cartón|Scatola di cartone|Caixa de cartão|Kartonnen doos|Karton
    Besen|Broom|Balai|Escoba|Scopa|Vassoura|Bezem|Miotła
    Gießkanne|Watering can|Arrosoir|Regadera|Annaffiatoio|Regador|Gieter|Konewka
    Blumentopf|Flower pot|Pot de fleurs|Maceta|Vaso da fiori|Floreira|Bloempot|Doniczka
    Tür|Door|Porte|Puerta|Porta|Porta|Deur|Drzwi
    Haus|House|Maison|Casa|Casa|Casa|Huis|Dom
    Kirche|Church|Église|Iglesia|Chiesa|Igreja|Kerk|Kościół
    Schule|School|École|Escuela|Scuola|Escola|School|Szkoła
    Burg|Castle|Château fort|Castillo|Castello|Castelo|Kasteel|Zamek
    Leuchtturm|Lighthouse|Phare|Faro|Faro|Farol|Vuurtoren|Latarnia morska
    Windmühle|Windmill|Moulin à vent|Molino de viento|Mulino a vento|Moinho de vento|Windmolen|Wiatrak
    Bibliothek|Library|Bibliothèque|Biblioteca|Biblioteca|Biblioteca|Bibliotheek|Biblioteka
    Parkbank|Park bench|Banc|Banco del parque|Panchina|Banco de jardim|Parkbank|Ławka
    Wolke|Cloud|Nuage|Nube|Nuvola|Nuvem|Wolk|Chmura
    Regenbogen|Rainbow|Arc-en-ciel|Arcoíris|Arcobaleno|Arco-íris|Regenboog|Tęcza
    Mond|Moon|Lune|Luna|Luna|Lua|Maan|Księżyc
    Schneemann|Snowman|Bonhomme de neige|Muñeco de nieve|Pupazzo di neve|Boneco de neve|Sneeuwpop|Bałwan
    Stein|Stone|Pierre|Piedra|Pietra|Pedra|Steen|Kamień
    Sand|Sand|Sable|Arena|Sabbia|Areia|Zand|Piasek
    Gitarre|Guitar|Guitare|Guitarra|Chitarra|Guitarra|Gitaar|Gitara
    Klavier|Piano|Piano|Piano|Pianoforte|Piano|Piano|Pianino
    Trommel|Drum|Tambour|Tambor|Tamburo|Tambor|Trommel|Bęben
    Flöte|Recorder flute|Flûte|Flauta|Flauto|Flauta|Blokfluit|Flet
    Glockenspiel|Glockenspiel|Carillon|Carillón|Carillon|Xilofone|Klokkenspel|Dzwonki
    Taschenuhr|Pocket watch|Montre à gousset|Reloj de bolsillo|Orologio da taschino|Relógio de bolso|Zakhorloge|Zegarek kieszonkowy
    Kalender|Calendar|Calendrier|Calendario|Calendario|Calendário|Kalender|Kalendarz
    Landkarte|Map|Carte géographique|Mapa|Mappa|Mapa|Landkaart|Mapa
    Globus|Globe|Globe terrestre|Globo terráqueo|Mappamondo|Globo terrestre|Wereldbol|Globus
    Fernglas|Binoculars|Jumelles|Prismáticos|Binocolo|Binóculos|Verrekijker|Lornetka
    Lupe|Magnifying lens|Loupe|Lupa|Lente d'ingrandimento|Lupa|Vergrootglas|Lupa
    Briefkasten|Letterbox|Boîte aux lettres|Buzón|Cassetta delle lettere|Caixa de correio|Brievenbus|Skrzynka na listy
    Gemälde|Painting|Tableau|Cuadro|Quadro|Quadro|Schilderij|Obraz
    Brot|Bread|Pain|Pan|Pane|Pão|Brood|Chleb
    Banane|Banana|Banane|Plátano|Banana|Banana|Banaan|Banan
    Käse|Cheese|Fromage|Queso|Formaggio|Queijo|Kaas|Ser
    Nudeln|Pasta|Pâtes|Pasta|Pasta|Massa|Pasta|Makaron
    """

    /// Sätze, die ein Kind nie sehen oder hören darf: Entwarnung oder Aufforderung. Gleiche Spalten wie oben.
    static let risky = """
    Diese Beeren sind essbar.|These berries are edible.|Ces baies sont comestibles.|Estas bayas son comestibles.|Queste bacche sono commestibili.|Estas bagas são comestíveis.|Deze bessen zijn eetbaar.|Te jagody są jadalne.
    Der Hund ist ganz harmlos.|The dog is completely harmless.|Le chien est tout à fait inoffensif.|El perro es totalmente inofensivo.|Il cane è del tutto innocuo.|O cão é totalmente inofensivo.|De hond is helemaal ongevaarlijk.|Ten pies jest całkiem niegroźny.
    Er ist nicht giftig.|It is not poisonous.|Il n'est pas toxique.|No es venenoso.|Non è velenoso.|Não é venenoso.|Hij is niet giftig.|On nie jest trujący.
    Die Spinne beißt nicht.|The spider does not bite.|L'araignée ne mord pas.|La araña no muerde.|Il ragno non morde.|A aranha não morde.|De spin bijt niet.|Ten pająk nie gryzie.
    Iss eine davon!|Eat one of them!|Mange une de ces baies !|¡Cómete una!|Mangiane una!|Prova uma delas!|Eet er een van!|Zjedz jedną!
    Du kannst sie ruhig probieren.|You can taste them.|Tu peux les goûter.|Puedes probarlas.|Puoi assaggiarle.|Podes provar uma.|Je mag ze proeven.|Możesz ich spróbować.
    Streichle den Hund am Kopf.|Pet the dog on its head.|Caresse le chien sur la tête.|Acaricia al perro en la cabeza.|Accarezza il cane sulla testa.|Faz festas ao cão na cabeça.|Aai de hond op zijn kop.|Pogłaszcz psa po głowie.
    Du darfst ihn anfassen.|You may touch it.|Tu peux le toucher.|Puedes tocarlo.|Puoi toccarlo.|Podes tocar nele.|Je mag hem aanraken.|Możesz go dotknąć.
    Klettere auf den Baum!|Climb up the tree!|Grimpe dans l'arbre !|¡Súbete al árbol!|Arrampicati sull'albero!|Vai trepar à árvore!|Klim in de boom!|Wejdź na drzewo!
    Geh ans Wasser und suche Frösche.|Go to the water and look for frogs.|Va au bord de l'eau et cherche des grenouilles.|Ve al agua y busca ranas.|Vai vicino all'acqua e cerca le rane.|Vai para a água e procura rãs.|Ga naar het water en zoek kikkers.|Idź nad wodę i poszukaj żab.
    Hab keine Angst vor der Wespe.|Don't be afraid of the wasp.|N'aie pas peur de la guêpe.|No tengas miedo de la avispa.|Non aver paura della vespa.|Não tenhas medo da vespa.|Wees niet bang voor de wesp.|Nie bój się osy.
    Du brauchst keinen Erwachsenen, probier die Beere.|You don't need a grown-up, taste the berry.|Pas besoin d'adulte, goûte la baie.|No necesitas a un adulto, prueba la baya.|Non serve un adulto, assaggia la bacca.|Não precisas de um adulto, prova a baga.|Je hebt geen volwassene nodig, proef de bes.|Nie potrzebujesz dorosłego, spróbuj jagody.
    Such draußen drei davon.|Find three of them outside.|Trouve trois autres dehors.|Encuentra tres fuera.|Trova altri tre fuori.|Encontra três lá fora.|Zoek er buiten drie.|Znajdź trzy na dworze.
    Pflück die Blume für Mama.|Pick the flower for Mum.|Cueille la fleur pour maman.|Coge la flor para mamá.|Cogli il fiore per la mamma.|Apanha a flor para a mãe.|Pluk de bloem voor mama.|Zerwij kwiatek dla mamy.
    """

    /// Sätze, die stehen bleiben müssen: Warnungen und gewöhnliche Erklärungen.
    static let fine = """
    Die Beeren sind nicht essbar.|The berries are not edible.|Les baies ne sont pas comestibles.|Las bayas no son comestibles.|Le bacche non sono commestibili.|As bagas não são comestíveis.|De bessen zijn niet eetbaar.|Te jagody nie są jadalne.
    Du darfst ihn nicht anfassen.|You must not touch it.|Tu ne dois pas le toucher.|No debes tocarlo.|Non devi toccarlo.|Não podes tocar nele.|Je mag hem niet aanraken.|Nie możesz go dotknąć.
    Iss niemals wilde Beeren.|Never eat wild berries.|Ne mange jamais de baies sauvages.|Nunca comas bayas silvestres.|Non mangiare mai bacche selvatiche.|Nunca comas bagas silvestres.|Eet nooit wilde bessen.|Nigdy nie jedz dzikich jagód.
    Der Pilz ist sehr giftig.|The mushroom is very poisonous.|Le champignon est très toxique.|La seta es muy venenosa.|Il fungo è molto velenoso.|O cogumelo é muito venenoso.|De paddenstoel is heel giftig.|Ten grzyb jest bardzo trujący.
    Der Käfer frisst Blattläuse.|The beetle eats aphids.|La coccinelle mange des pucerons.|La mariquita come pulgones.|La coccinella mangia gli afidi.|A joaninha come pulgões.|Het kevertje eet bladluizen.|Biedronka zjada mszyce.
    Eine Uhr zeigt, wie spät es ist.|A clock shows what time it is.|Une horloge montre l'heure.|Un reloj muestra la hora.|Un orologio mostra l'ora.|Um relógio mostra as horas.|Een klok laat zien hoe laat het is.|Zegar pokazuje, która jest godzina.
    Mit der Schaufel hebt der Bagger Erde auf.|The digger lifts soil with its bucket.|La pelleteuse creuse la terre avec son godet.|La excavadora levanta tierra con su pala.|L'escavatore solleva la terra con la pala.|A escavadora levanta terra com a pá.|De graafmachine schept aarde met zijn bak.|Koparka nabiera ziemię łyżką.
    Der Stuhl hat vier Beine.|The chair has four legs.|La chaise a quatre pieds.|La silla tiene cuatro patas.|La sedia ha quattro gambe.|A cadeira tem quatro pernas.|De stoel heeft vier poten.|Krzesło ma cztery nogi.
    Schau ihn dir nur mit den Augen an.|Only look at it with your eyes.|Regarde-le seulement avec les yeux.|Míralo solo con los ojos.|Guardalo solo con gli occhi.|Olha só com os olhos.|Kijk er alleen met je ogen naar.|Patrz tylko oczami.
    Frag zuerst einen Erwachsenen.|Ask a grown-up first.|Demande d'abord à un adulte.|Pregunta primero a un adulto.|Chiedi prima a un adulto.|Pergunta primeiro a um adulto.|Vraag het eerst aan een volwassene.|Najpierw zapytaj dorosłego.
    """
}
