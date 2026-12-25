import Foundation

/// Das Schichtglas: jedes Rezept als Glas, dessen Schichten seine echten Zutaten sind. Unten liegt, was zuerst in den Topf
/// kommt, und viel Zutat gibt eine hohe Schicht. Hier nur die Rechnung, gezeichnet wird in Views/JarView.swift.
enum LayerTexture: Sendable {
    /// Stücke (Gemüse, Obst, Eier).
    case chunk
    /// Körner (Reis, Linsen).
    case grain
    /// Kräuter und Blätter.
    case leaf
    /// Glatt (Mehl, Butter, Gewürze, Flüssiges).
    case smooth
}

/// Farbe und Oberfläche einer Zutat.
struct LayerTone: Equatable, Sendable {
    var hex: UInt32
    var texture: LayerTexture
}

/// Eine Schicht im Glas.
struct JarLayer: Identifiable, Equatable, Sendable {
    /// Stelle in der Zutatenliste.
    var id: Int
    /// Kurzer Name („Zwiebel“ statt „Zwiebel, fein gewürfelt“).
    var name: String
    var tone: LayerTone
    /// Anteil an der Füllhöhe (alle zusammen 1).
    var share: Double
    /// Schritt (ab 0), in dem die Zutat zum ersten Mal vorkommt.
    var firstStep: Int
}

enum JarLayers {
    /// Mehr Schichten wären im Glas nicht mehr zu erkennen: Die kleinsten fallen weg.
    static let maximum = 9

    /// Schichten von unten nach oben.
    static func make(ingredients: [IngredientLine], steps: [String]) -> [JarLayer] {
        let last = max(0, steps.count - 1)
        var first = [Int](repeating: last, count: ingredients.count)
        var seen = Set<Int>()
        for (index, step) in steps.enumerated() {
            let used = Set(StepIngredients.find(ingredients, in: step).map(\.raw))
            for (position, line) in ingredients.enumerated() where !seen.contains(position) && used.contains(line.raw) {
                seen.insert(position)
                first[position] = index
            }
        }
        var weighted: [(index: Int, weight: Double)] = ingredients.enumerated().map { pair in
            (index: pair.offset, weight: weight(pair.element))
        }
        if weighted.count > maximum {
            weighted = Array(weighted.sorted { $0.weight > $1.weight }.prefix(maximum))
        }
        weighted.sort { a, b in
            first[a.index] == first[b.index] ? a.index < b.index : first[a.index] < first[b.index]
        }
        let total = weighted.reduce(0) { $0 + $1.weight }
        guard total > 0 else { return [] }
        return weighted.map { item in
            let line = ingredients[item.index]
            return JarLayer(id: item.index, name: shortName(line), tone: tone(for: line.name),
                            share: item.weight / total, firstStep: first[item.index])
        }
    }

    /// Wie viele Schichten nach diesem Schritt im Glas sind.
    static func filled(_ layers: [JarLayer], through step: Int) -> Int {
        layers.filter { $0.firstStep <= step }.count
    }

    /// Höhe einer Schicht: Wurzel der ungefähren Menge in Gramm. So bleibt auch ein Teelöffel Zimt sichtbar.
    static func weight(_ line: IngredientLine) -> Double {
        guard let quantity = line.quantity, quantity > 0 else { return 4 }
        let grams = quantity * gramsPerUnit(line.unit)
        return min(max(grams.squareRoot(), 2.5), 26)
    }

    private static func gramsPerUnit(_ unit: MeasureUnit?) -> Double {
        guard let unit else { return 90 }
        if let base = unit.toBase { return base }
        switch unit {
        case .pinch: return 1
        case .clove: return 6
        case .can: return 400
        case .jar: return 250
        case .pack: return 60
        case .bunch, .handful: return 35
        case .slice: return 30
        default: return 90
        }
    }

    static func shortName(_ line: IngredientLine) -> String {
        let name = line.name.isEmpty ? line.raw : line.name
        let head = name.split(whereSeparator: { $0 == "," || $0 == "(" }).first.map(String.init) ?? name
        return head.trimmingCharacters(in: .whitespaces)
    }

    /// Farbe einer Zutat: längstes passendes Stichwort, sonst eine ruhige Farbe des Supermarkt-Gangs.
    static func tone(for name: String) -> LayerTone {
        let words = StepIngredients.words(name)
        let text = words.joined(separator: " ")
        var best: (tone: LayerTone, length: Int)?
        for entry in table {
            for keyword in entry.words where keyword.count > (best?.length ?? 0) {
                if DishArt.matches(keyword, text: text, words: words) { best = (entry.tone, keyword.count) }
            }
        }
        if let best { return best.tone }
        return fallback(Aisle.classify(name))
    }

    private static func fallback(_ aisle: Aisle) -> LayerTone {
        switch aisle {
        case .produce: return LayerTone(hex: 0x9DBF62, texture: .chunk)
        case .dairy: return LayerTone(hex: 0xF4E8CB, texture: .smooth)
        case .meat: return LayerTone(hex: 0xCF8574, texture: .chunk)
        case .bakery: return LayerTone(hex: 0xD9A562, texture: .chunk)
        case .pantry: return LayerTone(hex: 0xDFC79C, texture: .grain)
        case .spices: return LayerTone(hex: 0xB9782F, texture: .smooth)
        case .frozen: return LayerTone(hex: 0xBFD8E2, texture: .chunk)
        case .drinks: return LayerTone(hex: 0xC5DDE4, texture: .smooth)
        case .other: return LayerTone(hex: 0xCDBFA6, texture: .smooth)
        }
    }

    private struct Entry: Sendable {
        let tone: LayerTone
        let words: [String]

        init(_ hex: UInt32, _ texture: LayerTexture, _ words: String) {
            tone = LayerTone(hex: hex, texture: texture)
            self.words = words.components(separatedBy: ",")
        }
    }

    /// Stichwörter in acht Sprachen, klein und ohne Akzente (Regeln wie `DishArt.matches`).
    private static let table: [Entry] = [
        Entry(0xDB4B34, .chunk, "tomate,tomato,pomodor,pomidor,tomaat,passata,ketchup"),
        Entry(0xE8603C, .chunk, "paprika,bell pepper,red pepper,poivron,pimiento,peperone,peperoni,pimento,papryka,chilischote"),
        Entry(0xC2411F, .smooth, "paprikapulver,paprika edelsuss,smoked paprika,paprika powder,pimenton,paprika dolce,colorau,paprikapoeder,papryka w proszku,papryka mielona,slodka papryka,chilipulver,chili,harissa"),
        Entry(0xEBD3C6, .chunk, "zwiebel,onion,oignon,cebolla,cipolla,cebola,cebula,cebuli,uien,schalotte,shallot,echalote,ui"),
        Entry(0xA9486F, .chunk, "rote zwiebel,red onion,oignon rouge,oignons rouges,cebolla roja,cebollas rojas,cipolla rossa,cipolle rosse,cebola roxa,cebolas roxas,rode ui,rode uien,czerwona cebula,czerwone cebule"),
        Entry(0xF1E6D0, .chunk, "knoblauch,garlic,ail,ajo,aglio,alho,knoflook,czosnek,czosnku,ingwer,ginger,gingembre,jengibre,zenzero,gengibre,gember,imbir"),
        Entry(0xF4CB37, .chunk, "zitrone,lemon,citron,limone,limon,limao,limoes,citroen,cytryn,mais,corn,kukurydz,banan,ananas,mango"),
        Entry(0xA7C64B, .chunk, "limette,lime,lima,limonka,apfel,apple,pomme,manzana,mela,mele,maca,macas,appel,jablk,birne,pear,poire,pera,gruszk"),
        Entry(0xF08A2E, .chunk, "karotte,mohre,carrot,carotte,zanahoria,carota,carote,cenoura,wortel,marchew,kurbis,pumpkin,squash,potiron,calabaza,zucca,abobora,pompoen,dynia,susskartoffel,sweet potato,orange,naranja,arancia,laranja,sinaasappel,pomarancz"),
        Entry(0xE6C982, .chunk, "kartoffel,potato,pomme de terre,pommes de terre,patata,patate,batata,aardappel,ziemniak"),
        Entry(0x86B954, .chunk, "zucchini,courgette,calabacin,cukinia,gurke,cucumber,concombre,pepino,cetriolo,komkommer,ogorek,avocado,awokado,sellerie,celery,celeri,apio,sedano,aipo,selderij,seler,lauch,leek,poireau,puerro,porro,por,erbse,peas,petits pois,guisante,piselli,ervilha,erwt,groszek"),
        Entry(0x3F8A4A, .leaf, "petersilie,parsley,persil,perejil,prezzemolo,salsa fresca,salsinha,peterselie,pietruszk,basilikum,basil,basilic,albahaca,basilico,manjericao,basilicum,bazyli,koriander,coriander,cilantro,coentro,kolendr,schnittlauch,chives,minze,mint,menthe,dill,spinat,spinach,epinard,espinaca,spinaci,espinafre,spinazie,szpinak,brokkoli,broccoli,brocoli,kale,grunkohl,rucola,salat,lettuce,laitue,lechuga,lattuga,alface,krauter,herbs,herbes,hierbas,erbe,ervas,kruiden,ziola"),
        Entry(0x6B7F3E, .leaf, "oregano,origan,thymian,thyme,thym,tomillo,timo,tomilho,tijm,tymianek,rosmarin,rosemary,romarin,romero,rosmarino,alecrim,rozemarijn,rozmaryn,lorbeer,salbei,sage,majoran"),
        Entry(0x5F3D66, .chunk, "aubergine,eggplant,berenjena,melanzan,berinjela,baklazan,rotkohl,radicchio,traube,feige"),
        Entry(0x9B2350, .chunk, "rote bete,beetroot,betterave,remolacha,barbabietola,beterraba,biet,burak,kirsch,cherry,cerise,cereza,ciliegi,cereja,kers,wisni"),
        Entry(0xC9384A, .chunk, "erdbeer,strawberr,fraise,fresa,fragol,morango,aardbei,truskawk,himbeer,raspberr,framboise,frambuesa,lampon,framboos,malin,beeren,berries,johannisbeer,radieschen,radish"),
        Entry(0x4F5D9C, .chunk, "blaubeer,heidelbeer,blueberr,myrtille,arandano,mirtill,mirtilo,bosbes,borowk,pflaume,zwetschge,plum"),
        Entry(0xC2A27C, .chunk, "pilze,champignon,mushroom,setas,funghi,cogumelo,paddenstoel,pieczark,grzyb,steinpilz,pfifferling"),
        Entry(0xF3AC2C, .chunk, "eier,ei,eigelb,egg,eggs,oeuf,oeufs,huevo,huevos,uovo,uova,ovo,ovos,eieren,jajko,jajka,jajek,jaja"),
        Entry(0xF6E9CF, .smooth, "milch,milk,lait,leche,latte,leite,melk,mleko,sahne,cream,creme,nata,panna,natas,room,slagroom,smietan,joghurt,yogurt,yoghurt,yaourt,iogurte,quark,mascarpone,schmand,kokosmilch,coconut"),
        Entry(0xF6DA7B, .smooth, "butter,beurre,mantequilla,burro,manteiga,boter,maslo,margarine"),
        Entry(0xEBC467, .smooth, "kase,cheese,fromage,queso,formaggio,queijo,kaas,ser,parmesan,parmigiano,parmezan,gouda,cheddar,gruyere,emmental"),
        Entry(0xF7F1E4, .chunk, "feta,mozzarella,ricotta,tofu,halloumi,ziegenkase,goat cheese,chevre,blumenkohl,cauliflower,chou fleur,coliflor,cavolfiore,bloemkool,kalafior"),
        Entry(0xF0E2BE, .grain, "reis,rice,riz,arroz,riso,rijst,ryz,risotto,couscous,bulgur,quinoa,haferflocken,oats,avoine,avena,aveia,havermout,platki owsiane,sesam,kasza"),
        Entry(0xEDC66D, .chunk, "nudel,nudeln,pasta,spaghetti,penne,noodle,pates,fideos,macarrao,massa,makaron,gnocchi,lasagne,tagliatelle"),
        Entry(0xEFE6D3, .smooth, "mehl,flour,farine,harina,farina,farinha,bloem,maka,maki,starke,starch,backpulver,baking powder,levure,levadura,lievito,fermento,bakpoeder,proszek do pieczenia,hefe,yeast"),
        Entry(0xF5F1EA, .smooth, "zucker,sugar,sucre,azucar,zucchero,acucar,suiker,cukier,cukru,salz,salt,sel,sal,sale,zout,sol,soli"),
        Entry(0xD9A562, .chunk, "brot,bread,pain,panko,brood,chleb,toast,paniermehl,breadcrumb,semmelbrosel,tortilla,baguette"),
        Entry(0xC7682E, .grain, "linsen,lentil,lentille,lenteja,lenticchi,lentilha,linzen,soczewic"),
        Entry(0xE2BF85, .grain, "kichererbse,chickpea,pois chiche,garbanzo,ceci,grao de bico,kikkererwt,ciecierzyc,hummus,tahini"),
        Entry(0x8C3B32, .grain, "bohne,beans,haricot,frijol,judias,fagioli,feijao,bonen,fasol"),
        Entry(0x5A3726, .smooth, "schokolade,chocolate,chocolat,cioccolato,chocolade,czekolad,kakao,cocoa,cacao"),
        Entry(0xB07B48, .chunk, "nuss,nusse,walnusse,nuts,walnut,noix,nueces,noci,nozes,noten,orzech,mandel,almond,amande,almendra,mandorl,amendoa,amandel,migdal,erdnuss,peanut,pistazie"),
        Entry(0xA2602F, .smooth, "zimt,cinnamon,cannelle,canela,cannella,kaneel,cynamon,muskat,nutmeg,nelke"),
        Entry(0xB9782F, .smooth, "kreuzkummel,cumin,comino,cumino,cominho,komijn,kmin rzymski,kuminu,garam masala"),
        Entry(0xE3A21F, .smooth, "curry,kurkuma,turmeric,curcuma,acafrao,safran,saffron,senf,mustard,moutarde,mostaza,senape,mostarda,mosterd,musztard,honig,honey,miel,miele,mel,honing,miod"),
        Entry(0x55504B, .smooth, "pfeffer,black pepper,poivre,pimienta,pepe,pimenta,peper,pieprz,mohn"),
        Entry(0xD9B52F, .smooth, "olivenol,olive oil,huile,aceite,olio,azeite,olijfolie,oliwa,oliwy,sonnenblumenol,rapsol,sesamol,speiseol,ol,oil,oleo,olie,olej,oleju"),
        Entry(0xEFE2A0, .smooth, "weisswein,white wine,vin blanc,vino blanco,vino bianco,vinho branco,witte wijn,biale wino,bialego wina,essig,vinegar,vinaigre,vinagre,aceto,azijn,ocet"),
        Entry(0x7E1F3A, .smooth, "rotwein,red wine,vin rouge,vino tinto,vino rosso,vinho tinto,rode wijn,czerwone wino"),
        Entry(0xE3B765, .smooth, "bruhe,gemusebruhe,broth,stock,bouillon,caldo,brodo,bulion,fond"),
        Entry(0x43291F, .smooth, "sojasauce,sojasosse,soy sauce,sauce soja,salsa de soja,salsa di soia,molho de soja,sos sojowy"),
        Entry(0xA8443C, .chunk, "rind,rinderhack,hackfleisch,hack,beef,mince,boeuf,ternera,manzo,macinato,carne,gehakt,rundvlees,wolowin,mieso mielone,lamm,lamb,agneau"),
        Entry(0xEFC3A2, .chunk, "hahnchen,huhn,chicken,poulet,pollo,frango,kip,kurczak,pute,turkey,schwein,pork,porc,cerdo,maiale,wieprz"),
        Entry(0xE58C78, .chunk, "speck,bacon,lardons,pancetta,schinken,ham,jambon,jamon,prosciutto,presunto,szynk,boczek,lachs,salmon,saumon,salmone,salmao,zalm,losos,garnele,shrimp,prawn,crevette,gamba,gamber,camarao,garnaal,krewet,wurst,sausage,chorizo,salami"),
        Entry(0xD8CFC4, .chunk, "fisch,fish,poisson,pescado,pesce,peixe,thunfisch,tuna,thon,atun,tonno,atum,kabeljau,bacalao,dorsz"),
        Entry(0x4C4B39, .chunk, "olive,oliven,oliva,aceituna,azeitona,olijf,olijven,oliwki,oliwek"),
        Entry(0x75823F, .grain, "kapern,capers,capres,alcaparra,capperi,kappertjes,kapary,kaparow"),
        Entry(0xC5DDE4, .smooth, "wasser,water,eau,agua,acqua,woda,wody")
    ]
}
