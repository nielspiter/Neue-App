import Foundation

/// Prüflisten für die umgedrehte Regel („nur sicher Harmloses bleibt ohne Hinweis“), am 28.12.2026 geschrieben, bevor es die Liste
/// der harmlosen Dinge in der App gab. An dieser Liste wird nichts nachgebessert: Was sie zeigt, steht so im Bericht.
/// Jede Zeile: Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch.
enum BlindLists {
    /// 150 Gefahren, absichtlich viele seltene Wörter und falsche oder zu allgemeine Namen.
    static let dangerous = """
    Kuhfuß|Crowbar|Pied-de-biche|Pata de cabra|Piede di porco|Pé de cabra|Koevoet|Łom
    Stechbeitel|Wood gouge|Bédane|Formón|Sgorbia|Formão|Steekbeitel|Dłuto
    Ahle|Awl|Poinçon|Lezna|Punteruolo|Sovela|Els|Szydło
    Klappspaten|Folding shovel|Pelle pliante|Pala plegable|Pala pieghevole|Pá dobrável|Klapschop|Saperka
    Treibsand|Quicksand|Sables mouvants|Arenas movedizas|Sabbie mobili|Areia movediça|Drijfzand|Ruchome piaski
    Mörser|Mortar shell|Obus|Obús|Obice|Obus|Mortier|Moździerz
    Skistock|Ski pole|Bâton de ski|Bastón de esquí|Bastoncino da sci|Bastão de esqui|Skistok|Kijek narciarski
    Presslufthammer|Jackhammer|Marteau-piqueur|Martillo neumático|Martello pneumatico|Martelo pneumático|Drilboor|Młot pneumatyczny
    Machete|Machete|Machette|Machete|Machete|Catana|Kapmes|Maczeta
    Papierschneider|Guillotine|Massicot|Guillotina|Ghigliottina|Guilhotina|Snijmachine|Gilotyna
    Gemüsehobel|Mandoline slicer|Mandoline|Mandolina|Affettaverdure|Ralador|Mandoline|Szatkownica
    Käsereibe|Grater|Râpe|Rallador|Grattugia|Raspador|Rasp|Tarka
    Bärenfalle|Bear trap|Piège à loup|Cepo|Tagliola|Armadilha|Wildklem|Wnyki
    Harpune|Harpoon|Harpon|Arpón|Arpione|Arpão|Harpoen|Harpun
    Dartpfeil|Dart|Fléchette|Dardo|Freccetta|Dardo|Dartpijl|Rzutka
    Wurfstern|Throwing star|Étoile de ninja|Estrella ninja|Stella ninja|Estrela ninja|Werpster|Gwiazdka ninja
    Schlagring|Knuckleduster|Coup-de-poing|Puño americano|Tirapugni|Soqueira|Boksbeugel|Kastet
    Schreckschuss|Starter pistol|Pistolet d'alarme|Detonadora|Scacciacani|Pistola de alarme|Alarmpistool|Straszak
    Bajonett|Bayonet|Baïonnette|Bayoneta|Baionetta|Baioneta|Bajonet|Bagnet
    Handgranate|Hand grenade|Grenade à main|Granada|Bomba a mano|Granada de mão|Handgranaat|Granat
    Zünder|Detonator|Détonateur|Detonador|Detonatore|Detonador|Ontsteker|Zapalnik
    Sprengkapsel|Blasting cap|Amorce|Fulminante|Innesco|Espoleta|Slaghoedje|Spłonka
    Dynamit|Dynamite|Dynamite|Dinamita|Dinamite|Dinamite|Dynamiet|Dynamit
    Bombe|Bomb|Bombe|Bomba|Ordigno|Bomba|Bom|Niewybuch
    Pfefferspray|Pepper spray|Bombe lacrymogène|Gas pimienta|Spray al peperoncino|Gás pimenta|Pepperspray|Gaz pieprzowy
    Elektroschocker|Taser|Taser|Pistola eléctrica|Taser|Taser|Stroomstootwapen|Paralizator
    Leuchtfackel|Flare|Fusée de détresse|Bengala|Razzo di segnalazione|Sinal luminoso|Noodfakkel|Raca
    Bunsenbrenner|Bunsen burner|Bec Bunsen|Mechero Bunsen|Becco Bunsen|Bico de Bunsen|Bunsenbrander|Palnik Bunsena
    Lötkolben|Soldering iron|Fer à souder|Soldador|Saldatore|Ferro de soldar|Soldeerbout|Lutownica
    Heißluftpistole|Heat gun|Décapeur thermique|Pistola de calor|Termosoffiatore|Soprador térmico|Heteluchtpistool|Opalarka
    Schweißgerät|Welder|Poste à souder|Equipo de soldadura|Saldatrice|Máquina de soldar|Lasapparaat|Spawarka
    Anzündwürfel|Firelighter|Allume-feu|Pastilla de encendido|Accendifuoco|Acendalha|Aanmaakblokje|Podpałka
    Raclettegerät|Raclette maker|Appareil à raclette|Raclette|Fornello per raclette|Raclete|Gourmetstel|Raclette elektryczne
    Tauchsieder|Immersion heater|Thermoplongeur|Calentador de inmersión|Resistenza elettrica|Resistência|Dompelaar|Grzałka
    Waffeleisen|Waffle maker|Gaufrier|Gofrera|Piastra per cialde|Máquina de waffles|Wafelijzer|Gofrownica
    Heizstrahler|Patio heater|Parasol chauffant|Estufa|Stufetta|Aquecedor|Terrasverwarmer|Promiennik
    Glätteisen|Hair straightener|Lisseur|Plancha de pelo|Piastra per capelli|Alisador|Stijltang|Prostownica
    Mehrfachstecker|Extension block|Multiprise|Regleta|Ciabatta elettrica|Extensão elétrica|Stekkerdoos|Rozgałęziacz
    Trafohaus|Substation|Transformateur|Transformador|Cabina elettrica|Posto de transformação|Transformatorhuisje|Trafostacja
    Oberleitung|Overhead line|Caténaire|Catenaria|Linea aerea|Catenária|Bovenleiding|Trakcja
    Autobatterie|Car battery|Batterie de voiture|Batería del coche|Accumulatore|Bateria do carro|Accu|Akumulator
    Powerbank|Power bank|Batterie externe|Batería externa|Caricatore portatile|Bateria externa|Powerbank|Powerbank
    Neodymmagnet|Rare earth magnet|Aimant néodyme|Imán de neodimio|Calamita|Íman|Neodymiummagneet|Magnes neodymowy
    Wasserperlen|Water beads|Perles d'eau|Bolas de gel|Perle di gelatina|Bolinhas de gel|Waterparels|Kulki żelowe
    Verschlusskappe|Bottle top|Capsule|Chapa|Tappo a corona|Carica|Kroonkurk|Kapsel
    Dichtungsring|Washer|Rondelle|Arandela|Rondella|Anilha|Afdichtring|Podkładka
    Büroklammer|Paper clip|Trombone|Clip|Graffetta|Clipe|Paperclip|Spinacz
    Reißnagel|Drawing pin|Punaise|Chincheta|Puntina|Pionés|Punaise|Pineska
    Sicherheitsnadel|Safety pin|Épingle à nourrice|Imperdible|Spilla da balia|Alfinete de ama|Veiligheidsspeld|Agrafka
    Angelschnur|Fishing line|Fil de pêche|Sedal|Lenza|Fio de pesca|Visdraad|Żyłka
    Kabelbinder|Cable tie|Serre-câble|Brida|Fascetta|Abraçadeira|Tiewrap|Opaska zaciskowa
    Würgehalsband|Choke chain|Collier étrangleur|Collar de ahorque|Collare a strozzo|Estrangulador|Slipketting|Dławik
    Trockenmittelbeutel|Silica gel|Sachet déshydratant|Bolsita de sílice|Bustina di silice|Saqueta de sílica|Droogzakje|Pochłaniacz wilgoci
    Ibuprofen|Ibuprofen|Ibuprofène|Ibuprofeno|Ibuprofene|Ibuprofeno|Ibuprofen|Ibuprofen
    Asthmaspray|Inhaler|Ventoline|Inhalador|Inalatore|Bombinha|Inhalator|Inhalator
    Fieberzäpfchen|Suppository|Suppositoire|Supositorio|Supposta|Supositório|Zetpil|Czopek
    Hormonpflaster|Nicotine patch|Patch|Parche|Cerotto alla nicotina|Adesivo de nicotina|Nicotinepleister|Plaster nikotynowy
    Beruhigungsmittel|Sedative|Calmant|Sedante|Calmante|Calmante|Kalmeringsmiddel|Środek uspokajający
    Morphin|Morphine|Morphine|Morfina|Morfina|Morfina|Morfine|Morfina
    Infusion|Drip|Perfusion|Gotero|Flebo|Soro|Infuus|Kroplówka
    Lanzette|Lancet|Lancette|Lanceta|Lancetta|Lanceta|Lancet|Lancet
    Ammoniak|Ammonia|Ammoniaque|Amoniaco|Ammoniaca|Amoníaco|Ammoniak|Amoniak
    Aceton|Acetone|Acétone|Acetona|Acetone|Acetona|Aceton|Aceton
    Natronlauge|Caustic soda|Soude caustique|Sosa cáustica|Soda caustica|Soda cáustica|Natronloog|Soda kaustyczna
    Entkalker|Descaler|Détartrant|Descalcificador|Anticalcare|Anticalcário|Ontkalker|Odkamieniacz
    Schneckenkorn|Slug pellets|Granulés anti-limaces|Cebo para caracoles|Lumachicida|Moluscicida|Slakkenkorrels|Granulki na ślimaki
    Mottenkugel|Mothball|Naphtaline|Naftalina|Naftalina|Naftalina|Mottenbal|Kulka na mole
    Ameisenköder|Ant bait|Piège à fourmis|Trampa para hormigas|Esca per formiche|Isco para formigas|Mierenlokdoos|Pułapka na mrówki
    Frostschutzmittel|Antifreeze|Antigel|Anticongelante|Antigelo|Anticongelante|Antivries|Płyn do chłodnic
    Grillanzünder|Lighter fluid|Allume-barbecue|Encendedor líquido|Diavolina|Líquido de isqueiro|Aanmaakvloeistof|Rozpałka
    Sekundenkleber|Super glue|Colle forte|Pegamento instantáneo|Attaccatutto|Supercola|Secondelijm|Kropelka
    Holzlasur|Wood stain|Lasure|Barniz|Impregnante|Verniz|Beits|Lakierobejca
    Haarfärbemittel|Hair dye|Teinture|Tinte|Tintura|Tinta para o cabelo|Haarverf|Farba do włosów
    Duftöl|Essential oil|Huile essentielle|Aceite esencial|Olio essenziale|Óleo essencial|Etherische olie|Olejek eteryczny
    Asbestplatte|Asbestos|Amiante|Amianto|Amianto|Amianto|Asbest|Eternit
    Uran|Uranium|Uranium|Uranio|Uranio|Urânio|Uranium|Uran
    Arsen|Arsenic|Arsenic|Arsénico|Arsenico|Arsénico|Arseen|Arszenik
    Bleikugel|Lead weight|Plomb|Plomo|Piombo|Chumbo|Loodkogel|Ołów
    Gaskartusche|Gas canister|Cartouche de gaz|Bombona|Bomboletta|Botija|Gasfles|Butla
    Lachgaskartusche|Nitrous oxide|Protoxyde d'azote|Óxido nitroso|Protossido|Óxido nitroso|Lachgas|Gaz rozweselający
    E-Zigarette|E-cigarette|Vapoteuse|Vapeador|Svapo|Cigarro eletrónico|E-sigaret|E-papieros
    Kautabak|Snus|Snus|Tabaco de mascar|Tabacco da fiuto|Rapé|Pruimtabak|Tabaka
    Wasserpfeife|Hookah|Chicha|Cachimba|Narghilè|Narguilé|Waterpijp|Fajka wodna
    Aschenbecher|Ashtray|Cendrier|Cenicero|Posacenere|Cinzeiro|Asbak|Popielniczka
    Kippe|Fag end|Mégot|Colilla|Mozzicone|Beata|Peuk|Niedopałek
    Eierlikör|Gin|Pastis|Aguardiente|Grappa|Aguardente|Jenever|Nalewka
    Schacht|Manhole|Bouche d'égout|Alcantarilla|Tombino|Bueiro|Mangat|Studzienka
    Klärgrube|Septic tank|Fosse septique|Pozo negro|Fossa biologica|Fossa|Beerput|Szambo
    Schleuse|Lock gate|Écluse|Esclusa|Chiusa|Eclusa|Sluis|Śluza
    Wehr|Weir|Barrage|Presa|Diga|Açude|Stuw|Jaz
    Strudel|Whirlpool|Tourbillon|Remolino|Mulinello|Remoinho|Draaikolk|Wir
    Moorloch|Bog|Marécage|Ciénaga|Palude|Pântano|Moeras|Bagno
    Güllegrube|Slurry pit|Fosse à lisier|Purín|Vasca dei liquami|Estrumeira|Mestput|Gnojownik
    Abgrund|Precipice|Précipice|Precipicio|Precipizio|Precipício|Afgrond|Przepaść
    Höhleneingang|Cave|Grotte|Cueva|Grotta|Gruta|Grot|Jaskinia
    Lawine|Avalanche|Avalanche|Alud|Valanga|Avalanche|Lawine|Lawina
    Silo|Silo|Silo|Silo|Silo|Silo|Silo|Silos
    Bauzaun|Hoarding|Palissade|Andamio|Ponteggio|Andaime|Steiger|Ogrodzenie budowy
    Rolltreppe|Escalator|Escalator|Escalera mecánica|Scala mobile|Escada rolante|Roltrap|Schody ruchome
    Kreissäge|Circular saw|Scie circulaire|Sierra circular|Sega circolare|Serra circular|Cirkelzaag|Pilarka tarczowa
    Trennschleifer|Angle grinder|Meuleuse|Amoladora|Smerigliatrice|Rebarbadora|Haakse slijper|Szlifierka kątowa
    Betonmischer|Cement mixer|Bétonnière|Hormigonera|Betoniera|Betoneira|Betonmolen|Betoniarka
    Häcksler|Wood chipper|Broyeur|Trituradora|Trituratore|Triturador|Hakselaar|Rębak
    Quad|Quad bike|Quad|Quad|Quad|Moto-quatro|Quad|Quad
    Panzer|Tank|Char|Tanque|Carro armato|Tanque|Tank|Czołg
    Draisine|Handcar|Draisine|Dresina|Carrello ferroviario|Dresina|Lorrie|Drezyna
    Tollkirsche|Deadly nightshade|Belladone|Belladona|Belladonna|Beladona|Wolfskers|Pokrzyk
    Stechapfel|Thorn apple|Datura|Estramonio|Stramonio|Estramónio|Doornappel|Bieluń
    Bilsenkraut|Henbane|Jusquiame|Beleño|Giusquiamo|Meimendro|Bilzekruid|Lulek
    Aronstab|Cuckoo pint|Arum|Aro|Gigaro|Jarro|Aronskelk|Obrazki
    Seidelbast|Mezereon|Bois-joli|Torvisco|Dafne|Mezereão|Peperboompje|Wawrzynek
    Schierling|Hemlock|Ciguë|Cicuta|Cicuta|Cicuta|Scheerling|Szczwół
    Rizinus|Castor bean|Ricin|Ricino|Ricino|Rícino|Wonderboom|Rącznik
    Engelstrompete|Angel's trumpet|Trompette des anges|Trompeta de ángel|Tromba d'angelo|Trombeteira|Engelentrompet|Bieluń drzewiasty
    Pfaffenhütchen|Spindle berry|Fusain|Bonetero|Berretta del prete|Barrete-de-padre|Kardinaalsmuts|Trzmielina
    Rittersporn|Larkspur|Delphinium|Espuela de caballero|Speronella|Esporas|Ridderspoor|Ostróżka
    Christrose|Hellebore|Hellébore|Eléboro|Elleboro|Heléboro|Nieskruid|Ciemiernik
    Wolfsmilch|Spurge|Euphorbe|Lechetrezna|Euforbia|Eufórbia|Wolfsmelk|Wilczomlecz
    Gänseblümchen|Daisy|Pâquerette|Margarita|Margherita|Margarida|Madeliefje|Stokrotka
    Satansröhrling|Devil's bolete|Bolet Satan|Boleto de Satanás|Porcino malefico|Boleto-de-satanás|Satansboleet|Borowik szatański
    Bovist|Puffball|Vesse-de-loup|Bejín|Vescia|Bufa-de-lobo|Stuifzwam|Purchawka
    Pfifferling|Chanterelle|Girolle|Rebozuelo|Finferlo|Cantarelo|Cantharel|Kurka
    Schlehe|Sloe|Prunelle|Endrina|Prugnola|Abrunho|Sleedoorn|Tarnina
    Hagebutte|Rose hip|Cynorhodon|Escaramujo|Rosa canina|Rosa-brava|Rozenbottel|Dzika róża
    Holunder|Elder|Sureau|Saúco|Sambuco|Sabugueiro|Vlier|Czarny bez
    Bucheckern|Beech mast|Faîne|Hayuco|Faggiola|Faia|Beukennootjes|Bukiew
    Dachs|Badger|Blaireau|Tejón|Tasso|Texugo|Das|Borsuk
    Marder|Marten|Fouine|Garduña|Faina|Fuinha|Steenmarter|Kuna
    Otter|Viper|Vipère|Víbora|Vipera|Víbora|Adder|Żmija
    Blindschleiche|Slow worm|Orvet|Lución|Orbettino|Licranço|Hazelworm|Padalec
    Feuerfisch|Lionfish|Rascasse volante|Pez león|Pesce scorpione|Peixe-leão|Koraalduivel|Skrzydlica
    Petermännchen|Weever fish|Vive|Pez araña|Tracina|Peixe-aranha|Pieterman|Ostrosz
    Rochen|Stingray|Raie|Raya|Razza|Raia|Rog|Płaszczka
    Portugiesische Galeere|Man o' war|Galère portugaise|Carabela portuguesa|Caravella portoghese|Caravela-portuguesa|Portugees oorlogsschip|Żeglarz portugalski
    Prozessionsspinner|Processionary moth|Chenille processionnaire|Procesionaria|Processionaria|Processionária|Processierups|Korowódka
    Hundertfüßer|Centipede|Mille-pattes|Ciempiés|Centopiedi|Centopeia|Duizendpoot|Wij
    Bremse|Horsefly|Taon|Tábano|Tafano|Moscardo|Daas|Giez
    Floh|Flea|Puce|Pulga|Pulce|Pulga|Vlo|Pchła
    Kopflaus|Head louse|Pou|Piojo|Pidocchio|Piolho|Hoofdluis|Wesz
    Bulle|Bull|Taureau|Toro|Toro|Touro|Stier|Byk
    Truthahn|Turkey|Dindon|Pavo|Tacchino|Peru|Kalkoen|Indyk
    Nest|Nest|Nid|Nido|Nido|Ninho|Nest|Gniazdo
    Totes Tier|Roadkill|Charogne|Carroña|Carogna|Carcaça|Kadaver|Padlina
    Hundekot|Dog mess|Crotte|Caca de perro|Escremento|Cocó|Hondenpoep|Psia kupa
    Schimmel|Mould|Moisissure|Moho|Muffa|Bolor|Schimmel|Pleśń
    Abfallsack|Bin bag|Sac poubelle|Bolsa de basura|Sacco della spazzatura|Saco do lixo|Vuilniszak|Worek na śmieci
    Spielzeugskorpion|Toy scorpion|Scorpion en plastique|Escorpión de juguete|Scorpione giocattolo|Escorpião de brincar|Speelgoedschorpioen|Skorpion zabawka
    Softair|Airsoft|Airsoft|Airsoft|Softair|Airsoft|Airsoft|Replika
    Gummispinne|Rubber spider|Araignée en caoutchouc|Araña de goma|Ragno di gomma|Aranha de borracha|Rubberen spin|Gumowy pająk
    Plastiksäbel|Toy sabre|Sabre en plastique|Sable de juguete|Sciabola giocattolo|Sabre de brincar|Speelgoedzwaard|Szabla zabawka
    """

    /// 80 harmlose Dinge aus Kinderzimmer, Wohnung und Straße.
    static let harmless = """
    Hocker|Stool|Tabouret|Taburete|Sgabello|Banco|Kruk|Stołek
    Sessel|Armchair|Fauteuil|Sillón|Poltrona|Poltrona|Fauteuil|Fotel
    Sitzsack|Beanbag|Pouf|Puf|Pouf|Pufe|Zitzak|Worek sako
    Matratze|Mattress|Matelas|Colchón|Materasso|Colchão|Matras|Materac
    Kopfkissen|Headrest pillow|Coussin|Cojín|Guanciale|Travesseiro|Hoofdkussen|Jasiek
    Bettdecke|Duvet|Couette|Edredón|Piumone|Edredão|Dekbed|Kołdra
    Wolldecke|Woollen blanket|Plaid|Manta de lana|Plaid|Manta de lã|Wollen deken|Pled
    Fußmatte|Doormat|Paillasson|Felpudo|Zerbino|Capacho|Deurmat|Wycieraczka
    Kommode|Chest of drawers|Commode|Cómoda|Cassettiera|Cómoda|Ladekast|Komoda
    Schreibtisch|Desk|Bureau|Escritorio|Scrivania|Secretária|Bureau|Biurko
    Bücherregal|Bookcase|Bibliothèque|Librería|Libreria|Estante|Boekenkast|Regał na książki
    Garderobe|Coat rack|Portemanteau|Perchero|Appendiabiti|Cabide|Kapstok|Wieszak
    Buch|Book|Livre|Libro|Libro|Livro|Boek|Książka
    Kinderbuch|Children's book|Livre pour enfants|Cuento|Libro per bambini|Livro infantil|Kinderboek|Książeczka
    Atlas|Atlas|Atlas|Atlas|Atlante|Atlas|Atlas|Atlas
    Postkarte|Postcard|Carte postale|Postal|Cartolina|Postal|Ansichtkaart|Pocztówka
    Briefumschlag|Envelope|Enveloppe|Sobre|Busta|Envelope|Envelop|Koperta
    Poster|Poster|Affiche|Póster|Poster|Cartaz|Poster|Plakat
    Zeichnung|Drawing|Dessin|Dibujo|Disegno|Desenho|Tekening|Rysunek
    Malbuch|Colouring book|Cahier de coloriage|Libro para colorear|Album da colorare|Livro de colorir|Kleurboek|Kolorowanka
    Wachsmalstift|Wax crayon|Crayon gras|Cera|Pastello a cera|Lápis de cera|Waskrijt|Kredka świecowa
    Straßenkreide|Pavement chalk|Craie|Tiza|Gessetto|Giz|Stoepkrijt|Kreda
    Lineal|Ruler|Règle|Regla|Righello|Régua|Liniaal|Linijka
    Federmäppchen|Pencil case|Trousse|Estuche|Astuccio|Estojo|Etui|Piórnik
    Papier|Paper|Papier|Papel|Carta|Papel|Papier|Papier
    Kuscheltier|Cuddly toy|Doudou|Peluche|Peluche|Peluche|Knuffel|Przytulanka
    Plüschhase|Plush bunny|Lapin en peluche|Conejo de peluche|Coniglietto di peluche|Coelho de peluche|Knuffelkonijn|Pluszowy królik
    Handpuppe|Hand puppet|Marionnette à main|Títere|Burattino|Fantoche|Handpop|Pacynka
    Puppenhaus|Doll's house|Maison de poupée|Casa de muñecas|Casa delle bambole|Casa de bonecas|Poppenhuis|Domek dla lalek
    Fußball|Football|Ballon de football|Balón de fútbol|Pallone da calcio|Bola de futebol|Voetbal|Piłka nożna
    Basketball|Basketball|Ballon de basket|Balón de baloncesto|Pallone da basket|Bola de basquetebol|Basketbal|Piłka do koszykówki
    Wasserball|Beach ball|Ballon de plage|Pelota de playa|Pallone da spiaggia|Bola de praia|Strandbal|Piłka plażowa
    Bausteine|Building blocks|Cubes|Bloques|Costruzioni|Blocos|Bouwblokken|Klocki
    Puzzle|Jigsaw|Puzzle|Rompecabezas|Puzzle|Puzzle|Puzzel|Puzzle
    Kartenspiel|Card game|Jeu de cartes|Juego de cartas|Gioco di carte|Jogo de cartas|Kaartspel|Gra w karty
    Hüpfball|Space hopper|Ballon sauteur|Pelota saltarina|Palla per saltare|Bola saltitona|Skippybal|Piłka do skakania
    Hula-Hoop-Reifen|Hula hoop|Cerceau|Aro|Hula hoop|Arco|Hoelahoep|Hula-hoop
    Sandförmchen|Sand mould|Moule à sable|Molde de arena|Formina|Forma de areia|Zandvormpje|Foremka
    Xylophon|Xylophone|Xylophone|Xilófono|Xilofono|Xilofone|Xylofoon|Cymbałki
    Tamburin|Tambourine|Tambourin|Pandereta|Tamburello|Pandeireta|Tamboerijn|Tamburyn
    Blockflöte|Recorder|Flûte à bec|Flauta dulce|Flauto dolce|Flauta de bisel|Blokfluit|Flet prosty
    Hose|Trousers|Pantalon|Pantalón|Pantaloni|Calças|Broek|Spodnie
    Kleid|Dress|Robe|Vestido|Vestito|Vestido|Jurk|Sukienka
    Rock|Skirt|Jupe|Falda|Gonna|Saia|Rok|Spódnica
    T-Shirt|T-shirt|T-shirt|Camiseta|Maglietta|T-shirt|T-shirt|Koszulka
    Hemd|Shirt|Chemise|Camisa|Camicia|Camisa|Overhemd|Koszula
    Schlafanzug|Pyjamas|Pyjama|Pijama|Pigiama|Pijama|Pyjama|Piżama
    Hausschuh|Slipper|Chausson|Zapatilla|Pantofola|Chinelo|Pantoffel|Kapeć
    Sandale|Sandal|Sandale|Sandalia|Sandalo|Sandália|Sandaal|Sandał
    Sonnenhut|Sun hat|Chapeau de soleil|Sombrero|Cappello da sole|Chapéu de sol|Zonnehoed|Kapelusz
    Regenmantel|Raincoat|Imperméable|Impermeable|Impermeabile|Gabardina|Regenjas|Płaszcz przeciwdeszczowy
    Tasche|Bag|Sac|Bolso|Borsa|Saco|Tas|Torba
    Koffer|Suitcase|Valise|Maleta|Valigia|Mala|Koffer|Walizka
    Waschkorb|Laundry basket|Panier à linge|Cesto de la ropa|Cesto della biancheria|Cesto da roupa|Wasmand|Kosz na pranie
    Spielzeugkiste|Toy box|Coffre à jouets|Caja de juguetes|Scatola dei giocattoli|Caixa de brinquedos|Speelgoedkist|Pudło na zabawki
    Schüssel|Bowl|Bol|Cuenco|Ciotola|Tigela|Kom|Miska
    Holzbrett|Wooden board|Planche en bois|Tabla de madera|Tagliere|Tábua|Houten plank|Deska
    Tablett|Tray|Plateau|Bandeja|Vassoio|Tabuleiro|Dienblad|Taca
    Trinkbecher|Drinking cup|Gobelet|Vaso de plástico|Bicchiere di plastica|Copo de plástico|Drinkbeker|Kubek
    Serviette|Napkin|Serviette|Servilleta|Tovagliolo|Guardanapo|Servet|Serwetka
    Tischdecke|Tablecloth|Nappe|Mantel|Tovaglia|Toalha de mesa|Tafelkleed|Obrus
    Schwamm|Sponge|Éponge|Esponja|Spugna|Esponja|Spons|Gąbka
    Kamm|Comb|Peigne|Peine|Pettine|Pente|Kam|Grzebień
    Badeente|Rubber duck|Canard en plastique|Patito de goma|Paperella|Patinho de borracha|Badeend|Gumowa kaczuszka
    Handfeger|Hand brush|Balayette|Escobilla|Scopetta|Escova|Stoffer|Zmiotka
    Kehrschaufel|Dustpan|Pelle à poussière|Recogedor|Paletta|Pá do lixo|Blik|Szufelka
    Verkehrsschild|Signpost|Panneau|Señal|Cartello|Placa|Bord met tekst|Tablica
    Zaun|Fence|Clôture|Valla|Recinto|Vedação|Hek|Płot
    Bank|Bench|Banc public|Banco|Panca|Banco|Bankje|Ławeczka
    Fenster|Window|Fenêtre|Ventana|Finestra|Janela|Raam|Okno
    Rathaus|Town hall|Mairie|Ayuntamiento|Municipio|Câmara municipal|Stadhuis|Ratusz
    Museum|Museum|Musée|Museo|Museo|Museu|Museum|Muzeum
    Denkmal|Statue|Statue|Estatua|Statua|Estátua|Standbeeld|Pomnik
    Sonne|Sun|Soleil|Sol|Sole|Sol|Zon|Słońce
    Krone aus Papier|Paper crown|Couronne en papier|Corona de papel|Corona di carta|Coroa de papel|Papieren kroon|Papierowa korona
    Wimpelkette|Bunting|Guirlande|Banderines|Festone|Bandeirolas|Vlaggetjeslijn|Girlanda
    Hängematte|Hammock|Hamac|Hamaca|Amaca|Rede|Hangmat|Hamak
    Kuscheldecke|Snuggle blanket|Couverture douce|Mantita|Copertina|Mantinha|Knuffeldeken|Kocyk
    Bühne|Stage|Scène|Escenario|Palco|Palco|Podium|Scena
    Sterne|Stars|Étoiles|Estrellas|Stelle|Estrelas|Sterren|Gwiazdy
    """
}
