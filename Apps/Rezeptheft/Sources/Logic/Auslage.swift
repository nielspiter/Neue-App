import CoreGraphics
import Foundation

/// Bildwelt „Aufgeschnitten“: Jede Zutat eines Rezepts ist eine flache Form, die Stückzahl stimmt mit dem Rezept.
/// Hier nur die Rechnung (welche Form, wie viele, wohin). Formen: ZutatFormen.swift, Zeichnen: Views/ZutatView.swift.
struct RezeptZutat: Identifiable, Equatable, Sendable {
    /// Stelle in der Zutatenliste.
    var id: Int
    var form: ZutatForm
    /// Ungefähres Gewicht der ganzen Menge in Gramm, nur für die Größe im Bild.
    var grams: Double
    /// Stückzahl („2 Zitronen“); nil bei Mengen („200 g Mehl“).
    var pieces: Double?
    /// Gibt die Zutat dem Gericht den Namen („Zitronen-Risotto“)?
    var inTitle: Bool
    /// Schritt (ab 0), in dem die Zutat zum ersten Mal vorkommt.
    var firstStep: Int
}

/// Ein Teil in der Auslage.
struct Teil: Identifiable, Equatable, Sendable {
    /// „3-1“ = zweites Stück der vierten Zutat. Bleibt beim Ändern der Portionen gleich.
    var id: String
    var form: ZutatForm
    var big: Bool
    /// Sehr kleine Zutaten (Zimt, Knoblauchzehe) etwas kleiner.
    var small: Bool
    /// Das wievielte Stück derselben Zutat (ab 0): Keine zwei liegen ganz gleich da.
    var copy: Int
    var firstStep: Int
}

enum Zutaten {
    static func make(title: String, ingredients: [IngredientLine], steps: [String]) -> [RezeptZutat] {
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
        let titleWords = StepIngredients.words(title).filter { !dishes.contains($0) }
        let titleForms = Set(titleWords.compactMap(known))
        return ingredients.enumerated().map { pair in
            let line = pair.element
            let form = Zutaten.form(for: line.name.isEmpty ? line.raw : line.name, unit: line.unit)
            return RezeptZutat(id: pair.offset, form: form, grams: grams(line, form: form), pieces: pieces(line),
                               inTitle: titleForms.contains(form) || names(line.name, in: titleWords), firstStep: first[pair.offset])
        }
    }

    /// Wörter, die das Gericht nennen und nicht die Zutat: „riz à risotto“ soll in „Risotto au citron“ nicht vor der Zitrone stehen.
    private static let dishes: Set<String> = ["risotto", "risotti", "salat", "salad", "salade", "suppe", "soup", "soupe"]

    /// Wie viele Zutaten nach diesem Schritt dabei sind.
    static func included(_ list: [RezeptZutat], through step: Int) -> Int {
        list.filter { $0.firstStep <= step }.count
    }

    /// Kommt der Wortstamm der Zutat im Titel vor?
    static func names(_ ingredient: String, in title: [String]) -> Bool {
        let head = ingredient.split(whereSeparator: { $0 == "," || $0 == "(" }).first.map(String.init) ?? ingredient
        let nouns = StepIngredients.words(head).filter { $0.count >= 3 && !StepIngredients.fillers.contains($0) }
        return nouns.contains { noun in
            let stem = noun.count >= 5 ? String(noun.dropLast()) : noun
            if stem.count < 4 { return title.contains(stem) }
            return title.contains { $0.contains(stem) }
        }
    }

    private static func pieces(_ line: IngredientLine) -> Double? { pieces(line.quantity, line.unit) }

    /// Stückzahl einer Menge; nil bei Gramm, Bund oder ohne Menge.
    static func pieces(_ quantity: Double?, _ unit: MeasureUnit?) -> Double? {
        guard let quantity, quantity > 0 else { return nil }
        switch unit {
        case nil, .piece, .clove, .slice: return quantity
        default: return nil
        }
    }

    private static func grams(_ line: IngredientLine, form: ZutatForm) -> Double {
        guard let quantity = line.quantity, quantity > 0 else { return 16 }
        if let base = line.unit?.toBase { return quantity * base }
        switch line.unit {
        case .pinch: return quantity
        case .clove: return quantity * 6
        case .can: return quantity * 400
        case .jar: return quantity * 250
        case .pack: return quantity * 60
        case .bunch, .handful: return quantity * 35
        case .slice: return quantity * 30
        default: break
        }
        switch form {
        case .knoblauch, .zimt, .olive, .kapern, .chili: return quantity * 6
        default: return quantity * 90
        }
    }

    // MARK: Auslage

    /// Alle Teile eines Rezepts: Stücke einzeln (höchstens 12), Mengen als ein Teil. Groß ist nur, was im Titel steht.
    /// `even`: alle gleich groß (Rezeptseite).
    static func teile(_ list: [RezeptZutat], factor: Double = 1, even: Bool = false) -> [Teil] {
        var out: [Teil] = []
        for zutat in list {
            let count = zutat.pieces.map { min(12, max(1, Int(($0 * factor).rounded()))) } ?? 1
            let grams = zutat.grams * factor
            let big = !even && zutat.inTitle && count <= 2 && grams > 30
            let small = zutat.pieces == nil ? grams <= 30.3 : grams / Double(count) < 20
            for copy in 0..<count {
                out.append(Teil(id: "\(zutat.id)-\(copy)", form: zutat.form, big: big, small: small, copy: copy, firstStep: zutat.firstStep))
            }
        }
        return out
    }

    /// Zutaten nach Bedeutung für das Bild, jede Form einmal. Zuerst zählt der Titel, dann das Gewicht;
    /// Brühe, Wein, Öl, Salz und Pfeffer wiegen nur ein Zehntel, sonst sähe jede Suppe gleich aus.
    static func rangfolge(_ list: [RezeptZutat]) -> [RezeptZutat] {
        func rank(_ zutat: RezeptZutat) -> Double {
            let quiet: Set<ZutatForm> = [.bruehe, .weissweinGlas, .rotweinGlas, .oel, .milch, .wasser, .essig, .sojasosse, .salz, .pfeffer]
            return (zutat.inTitle ? 1_000_000 : 0) + zutat.grams * (quiet.contains(zutat.form) ? 0.1 : 1)
        }
        let sorted = list.enumerated().sorted { a, b in
            let left = rank(a.element), right = rank(b.element)
            return left == right ? a.offset < b.offset : left > right
        }
        var seen = Set<ZutatForm>()
        return sorted.map(\.element).filter { seen.insert($0.form).inserted }
    }

    /// Kleines Zeichen: eine große Hauptzutat und bis zu zwei kleine.
    static func zeichen(_ list: [RezeptZutat]) -> [ZutatForm] { rangfolge(list).prefix(3).map(\.form) }

    /// Was am Ende auf dem Teller liegt: jedes Stück, bei mehr als zwölf nur noch je Zutat eines.
    static func angerichtet(_ list: [RezeptZutat], factor: Double = 1) -> [Teil] {
        let all = teile(list, factor: factor, even: true)
        let shown = all.count <= 12 ? all : Array(all.filter { $0.copy == 0 }.prefix(12))
        // Was dem Gericht den Namen gibt, liegt in der Mitte.
        let titled = Set(list.filter(\.inTitle).map(\.form))
        return shown.filter { titled.contains($0.form) } + shown.filter { !titled.contains($0.form) }
    }

    /// Plätze auf einem runden Teller (Feld 1 × 1): wenige in der Mitte, der Rest im Kranz darum. Nichts überdeckt sich oder ragt auf den Rand.
    static func tellerPlaetze(_ count: Int) -> [CGRect] {
        guard count > 0 else { return [] }
        let middle = count <= 4 ? 0 : (count <= 8 ? 1 : 3)
        let size: CGFloat = count == 1 ? 0.4 : (count <= 4 ? 0.24 : (count <= 8 ? 0.2 : 0.17))
        func ring(_ amount: Int, radius: CGFloat, turn: CGFloat) -> [CGRect] {
            (0..<amount).map { index in
                let angle = CGFloat(index) / CGFloat(amount) * 2 * .pi + turn
                return CGRect(x: 0.5 + cos(angle) * radius - size / 2, y: 0.5 + sin(angle) * radius - size / 2, width: size, height: size)
            }
        }
        let outer = count - middle
        let radius: CGFloat = count == 1 ? 0 : (count <= 4 ? 0.19 : 0.29)
        return ring(middle, radius: middle == 1 ? 0 : 0.11, turn: .pi / 6) + ring(outer, radius: radius, turn: -.pi / 2)
    }

    /// Fläche je Teil: Große Teile belegen 2 × 2 Felder links oben, der Rest füllt die Zeilen gleichmäßig bis zum rechten Rand.
    /// Es gilt die kleinste Spaltenzahl, deren Höhe unter `maxHeight` bleibt und die keine einsame letzte Zeile lässt.
    static func place(_ big: [Bool], width: CGFloat, maxHeight: CGFloat, minColumns: Int) -> (rects: [CGRect], height: CGFloat) {
        guard !big.isEmpty, width > 0 else { return ([], 0) }
        var fallback: (rects: [CGRect], height: CGFloat)?
        var last: (rects: [CGRect], height: CGFloat) = ([], 0)
        let bigCount = min(2, big.filter { $0 }.count)
        for columns in max(minColumns, bigCount * 2)...12 {
            let tried = attempt(big, columns: columns, width: width)
            last = (tried.rects, tried.height)
            guard tried.height <= maxHeight else { continue }
            if !tried.lonely { return last }
            if fallback == nil { fallback = last }
        }
        return fallback ?? last
    }

    private static let gapShare: CGFloat = 0.16

    private static func attempt(_ big: [Bool], columns: Int, width: CGFloat) -> (rects: [CGRect], height: CGFloat, lonely: Bool) {
        let count = CGFloat(columns)
        let cell = width / (count + (count - 1) * gapShare)
        let gap = cell * gapShare
        var rects = [CGRect](repeating: .zero, count: big.count)
        let bigs = Array(big.indices.filter { big[$0] }.prefix(2))
        var rest = big.indices.filter { !bigs.contains($0) }
        var y: CGFloat = 0

        func fill(_ items: [Int], x: CGFloat, y: CGFloat, width: CGFloat, size: CGFloat) {
            let free = items.count > 1 ? (width - size) / CGFloat(items.count - 1) : 0
            let step = min(free, size * 1.9)
            for (offset, item) in items.enumerated() {
                rects[item] = CGRect(x: x + CGFloat(offset) * step, y: y, width: size, height: size)
            }
        }

        if !bigs.isEmpty {
            let side = cell * 2 + gap
            for (offset, item) in bigs.enumerated() {
                rects[item] = CGRect(x: CGFloat(offset) * (side + gap), y: 0, width: side, height: side)
            }
            let taken = bigs.count * 2
            let beside = Array(rest.prefix(2 * (columns - taken)))
            if !beside.isEmpty {
                let left = CGFloat(taken) * (cell + gap)
                let top = (beside.count + 1) / 2
                fill(Array(beside.prefix(top)), x: left, y: 0, width: width - left, size: cell)
                fill(Array(beside.dropFirst(top)), x: left, y: cell + gap, width: width - left, size: cell)
                rest.removeFirst(beside.count)
            }
            y = side
        }
        let remaining = rest.count
        if remaining > 0 {
            let rows = (remaining + columns - 1) / columns
            let widest = CGFloat((remaining + rows - 1) / rows)
            let size = min(cell * 1.2, (width - gap * (widest - 1)) / widest)
            var start = 0
            for row in 0..<rows {
                let amount = remaining / rows + (row < remaining % rows ? 1 : 0)
                if y > 0 { y += gap }
                fill(Array(rest[start..<(start + amount)]), x: 0, y: y, width: width, size: size)
                start += amount
                y += size
            }
        }
        return (rects, y, (1...2).contains(remaining) && big.count > 2)
    }

    // MARK: Zutat → Form

    /// Mit Einheit: „1 tsp paprika“ ist das Pulver, „1 red pepper“ die Frucht.
    static func form(for name: String, unit: MeasureUnit?) -> ZutatForm {
        let found = form(for: name)
        guard found == .paprika || found == .chili else { return found }
        switch unit {
        case .tsp, .tbsp, .pinch: return .paprikapulver
        default: return found
        }
    }

    /// Längstes passendes Stichwort, sonst eine neutrale Form des Supermarkt-Gangs.
    static func form(for name: String) -> ZutatForm { known(name) ?? fallback(Aisle.classify(name)) }

    /// Form aus der Stichwort-Tabelle, nil ohne Treffer.
    private static func known(_ name: String) -> ZutatForm? {
        let words = StepIngredients.words(name)
        let text = words.joined(separator: " ")
        var best: (form: ZutatForm, length: Int)?
        for entry in table {
            for keyword in entry.words where keyword.count > (best?.length ?? 0) {
                if DishArt.matches(keyword, text: text, words: words) { best = (entry.form, keyword.count) }
            }
        }
        return best?.form
    }

    private static func fallback(_ aisle: Aisle) -> ZutatForm {
        switch aisle {
        case .produce: return .wuerfelGruen
        case .dairy: return .milch
        case .meat: return .fleisch
        case .bakery: return .brot
        case .pantry: return .dose
        case .spices: return .gewuerz
        case .drinks: return .wasser
        case .frozen, .other: return .wuerfelGrau
        }
    }

    private struct Entry: Sendable {
        let form: ZutatForm
        let words: [String]

        init(_ form: ZutatForm, _ words: String) {
            self.form = form
            self.words = words.components(separatedBy: ",")
        }
    }

    /// Stichwörter in acht Sprachen, klein und ohne Akzente (Regeln wie `DishArt.matches`).
    private static let table: [Entry] = fruit + vegetables + chilled + pantry + meat

    private static let fruit: [Entry] = [
        Entry(.zitrone, "zitrone,lemon,citron,limone,limon,limao,limoes,citroen,cytryn"),
        Entry(.limette, "limette,lime,lima,limonka,limonki,citron vert,citrons verts"),
        Entry(.orange, "orange,naranja,arancia,arance,laranja,sinaasappel,pomarancz,mandarine,clementine,grapefruit"),
        Entry(.apfel, "apfel,apple,pomme,manzana,mela,mele,maca,macas,appel,jablk"),
        Entry(.birne, "birne,pear,poire,pera,gruszk,peren"),
        Entry(.erdbeere, "erdbeer,strawberr,fraise,fresa,fragol,morango,aardbei,truskawk,himbeer,raspberr,framboise,frambuesa,framboesa,lampon,framboos,malin,beeren,berries"),
        Entry(.blaubeere, "blaubeer,heidelbeer,blueberr,myrtille,arandano,mirtill,mirtilo,bosbes,borowk"),
        Entry(.kirsche, "kirsch,cherry,cherries,cerise,cereza,ciliegi,cereja,kers,kersen,wisni,johannisbeer,preiselbeer"),
        Entry(.banane, "banan,platano")
    ]

    private static let vegetables: [Entry] = [
        Entry(.tomate, "tomate,tomato,pomodor,pomidor,tomaat,tomaten,passata,ketchup,kirschtomate,cherrytomate,cherry tomato,tomate cerise,tomates cerises"),
        Entry(.paprika, "paprika,bell pepper,red pepper,green pepper,yellow pepper,poivron,pimiento,peperone,peperoni,pimento,papryka"),
        Entry(.chili, "chilischote,chili pepper,peperoncin,piment rouge,guindilla,malagueta,chilipeper,papryczk,jalapeno"),
        Entry(.zwiebel, "zwiebel,onion,oignon,cebolla,cipolla,cipolle,cebola,cebula,cebuli,uien,schalotte,shallot,echalote,ui"),
        Entry(.zwiebelRot, "rote zwiebel,roter zwiebel,red onion,oignon rouge,oignons rouges,cebolla roja,cebollas rojas,cebolla morada,cebollas moradas,cipolla rossa,cipolle rosse,cebola roxa,cebolas roxas,rode ui,rode uien,czerwona cebula,czerwone cebule,czerwonej cebuli"),
        Entry(.knoblauch, "knoblauch,garlic,ail,ajo,ajos,aglio,alho,alhos,knoflook,czosnek,czosnku"),
        Entry(.ingwer, "ingwer,ginger,gingembre,jengibre,zenzero,gengibre,gember,imbir"),
        Entry(.moehre, "karotte,mohre,carrot,carotte,zanahoria,carota,carote,cenoura,wortel,marchew"),
        Entry(.kuerbis, "kurbis,pumpkin,squash,potiron,calabaza,zucca,abobora,pompoen,dynia,butternut"),
        Entry(.kartoffel, "kartoffel,potato,pomme de terre,pommes de terre,patata,patate,batata,aardappel,ziemniak,susskartoffel,sweet potato"),
        Entry(.zucchini, "zucchini,zucchina,zucchine,courgette,curgete,calabacin,cukinia,cukinie"),
        Entry(.gurke, "gurke,cucumber,concombre,pepino,cetriolo,cetrioli,komkommer,ogorek,ogork"),
        Entry(.lauch, "lauch,leek,poireau,puerro,porro,por,prei,fruhlingszwiebel,spring onion,scallion,cebolleta,cipollotto,bosui"),
        Entry(.erbsen, "erbse,peas,petits pois,guisante,piselli,ervilha,erwt,groszek,zuckerschote"),
        Entry(.mais, "mais,corn,kukurydz,maiz,sweetcorn,milho"),
        Entry(.brokkoli, "brokkoli,broccoli,brocoli,brokul"),
        Entry(.blumenkohl, "blumenkohl,cauliflower,chou fleur,choux fleurs,coliflor,cavolfiore,bloemkool,kalafior,couve flor"),
        Entry(.aubergine, "aubergine,eggplant,berenjena,melanzan,berinjela,beringela,baklazan"),
        Entry(.rotebete, "rote bete,beetroot,betterave,remolacha,barbabietola,beterraba,bieten,burak,radieschen,radish"),
        Entry(.pilz, "pilze,pilz,champignon,mushroom,setas,funghi,cogumelo,paddenstoel,pieczark,grzyb,steinpilz,pfifferling"),
        Entry(.spinat, "spinat,spinach,epinard,espinaca,spinaci,espinafre,spinazie,szpinak,mangold,kale,grunkohl"),
        Entry(.salat, "salat,lettuce,laitue,lechuga,lattuga,alface,rucola,rocket,salata,weisskohl,cabbage,wirsing"),
        Entry(.petersilie, "petersilie,parsley,persil,perejil,prezzemolo,salsa fresca,salsinha,peterselie,pietruszk,koriander,coriander,cilantro,coentro,kolendr,schnittlauch,chives,dill,krauter,herbs,herbes,hierbas,erbe,ervas,kruiden,ziola,basilikum,basil,basilic,albahaca,basilico,manjericao,basilicum,bazyli,minze,mint,menthe"),
        Entry(.oregano, "oregano,origan,oregaos,thymian,thyme,thym,tomillo,timo,tomilho,tijm,tymianek,tymianku,rosmarin,rosemary,romarin,romero,rosmarino,alecrim,rozemarijn,rozmaryn,lorbeer,salbei,sage,majoran"),
        Entry(.olive, "olive,oliven,oliva,aceituna,azeitona,olijf,olijven,oliwki,oliwek"),
        Entry(.kapern, "kapern,capers,capres,alcaparra,capperi,kappertjes,kapary,kaparow")
    ]

    private static let chilled: [Entry] = [
        Entry(.ei, "eier,ei,eigelb,egg,eggs,oeuf,oeufs,huevo,huevos,uovo,uova,ovo,ovos,eieren,jajko,jajka,jajek,jaja"),
        Entry(.milch, "milch,milk,lait,leche,latte,leite,melk,mleko,mleka,sahne,cream,creme,nata,panna,natas,room,slagroom,smietan,joghurt,yogurt,yoghurt,yaourt,iogurte,quark,mascarpone,schmand,kokosmilch,coconut"),
        Entry(.butter, "butter,beurre,mantequilla,burro,manteiga,boter,maslo,masla,margarine"),
        Entry(.kaese, "kase,cheese,fromage,queso,formaggio,queijo,kaas,ser,gouda,cheddar,gruyere,emmental"),
        Entry(.parmesan, "parmesan,parmigiano,parmezan,parmesao,parmezaanse,pecorino,grana"),
        Entry(.feta, "feta,queijo feta,ser feta,sera feta,ziegenkase,goat cheese,chevre,halloumi"),
        Entry(.mozzarella, "mozzarella,burrata,ricotta"),
        Entry(.tofu, "tofu,tempeh")
    ]

    private static let pantry: [Entry] = [
        Entry(.reis, "reis,rice,riz,arroz,riso,rijst,ryz,ryzu,risotto,couscous,bulgur,quinoa,haferflocken,oats,avoine,avena,aveia,havermout,platki owsiane,sesam,kasza"),
        Entry(.nudeln, "nudel,nudeln,pasta,penne,noodle,pates,macarrao,massa,makaron,gnocchi,lasagne,farfalle,fusilli"),
        Entry(.spaghetti, "spaghetti,linguine,tagliatelle,fideos,esparguete,bandnudel"),
        Entry(.mehl, "mehl,flour,farine,harina,farina,farinha,bloem,maka,maki,starke,starch"),
        Entry(.backpulver, "backpulver,baking powder,levure,levadura,lievito,fermento,bakpoeder,proszek do pieczenia,proszku do pieczenia,hefe,yeast,vanillezucker,vanillinzucker"),
        Entry(.zucker, "zucker,sugar,sucre,azucar,zucchero,acucar,suiker,cukier,cukru"),
        Entry(.salz, "salz,salt,sel,sal,sale,zout,sol,soli"),
        Entry(.pfeffer, "pfeffer,black pepper,pepper,poivre,pimienta,pepe,pimenta,peper,pieprz,mohn"),
        Entry(.paprikapulver, "paprikapulver,paprika edelsuss,smoked paprika,paprika powder,pimenton,paprika dolce,colorau,paprikapoeder,papryka w proszku,papryki w proszku,papryka mielona,slodka papryka,slodkiej papryki,chilipulver,chili,harissa,cayenne"),
        Entry(.zimt, "zimt,cinnamon,cannelle,canela,cannella,kaneel,cynamon"),
        Entry(.kreuzkuemmel, "kreuzkummel,cumin,comino,cumino,cominho,komijn,kmin rzymski,kminu rzymskiego,kuminu,kummel,sesame"),
        Entry(.kurkuma, "curry,kurkuma,turmeric,curcuma,acafrao,safran,saffron"),
        Entry(.gewuerz, "muskat,noix de muscade,nuez moscada,noce moscata,noz moscada,muskatnuss,nootmuskaat,galka muszkatolowa,nutmeg,nelke,garam masala,gewurz,kakao,cocoa,cacao"),
        Entry(.senf, "senf,mustard,moutarde,mostaza,senape,mostarda,mosterd,musztard"),
        Entry(.honig, "honig,honey,miel,miele,mel,honing,miod,miodu,marmelade,jam,confiture"),
        Entry(.brot, "brot,bread,pain,panko,brood,chleb,toast,paniermehl,breadcrumb,semmelbrosel,tortilla,baguette"),
        Entry(.linsen, "linsen,lentil,lentille,lenteja,lenticchi,lentilha,linzen,soczewic"),
        Entry(.kichererbsen, "kichererbse,chickpea,pois chiche,garbanzo,ceci,grao de bico,kikkererwt,ciecierzyc,hummus,tahini"),
        Entry(.bohnen, "bohne,beans,haricot,frijol,judias,fagioli,feijao,bonen,fasol"),
        Entry(.schokolade, "schokolade,chocolate,chocolat,cioccolato,chocolade,czekolad"),
        Entry(.nuss, "nuss,nusse,walnusse,nuts,walnut,noix,nueces,noci,nozes,noten,orzech,erdnuss,peanut,pistazie"),
        Entry(.mandel, "mandel,almond,amande,almendra,mandorl,amendoa,amandel,migdal"),
        Entry(.oel, "olivenol,olive oil,huile,huile d olive,aceite,aceite de oliva,olio,olio d oliva,azeite,olijfolie,oliwa,oliwy,oliwa z oliwek,oliwy z oliwek,sonnenblumenol,rapsol,sesamol,speiseol,ol,oil,oleo,olie,olej,oleju"),
        Entry(.essig, "essig,apfelessig,cider vinegar,vinaigre de cidre,vinegar,vinaigre,vinagre,aceto,azijn,ocet,octu"),
        Entry(.sojasosse, "sojasauce,sojasosse,soy sauce,sauce soja,salsa de soja,salsa di soia,molho de soja,sos sojowy,worcester"),
        Entry(.weissweinGlas, "weisswein,white wine,vin blanc,vino blanco,vino bianco,vinho branco,witte wijn,biale wino,bialego wina,sekt,prosecco"),
        Entry(.rotweinGlas, "rotwein,red wine,vin rouge,vino tinto,vino rosso,vinho tinto,rode wijn,czerwone wino,czerwonego wina"),
        Entry(.bruehe, "bruhe,gemusebruhe,broth,stock,bouillon,caldo,brodo,bulion,bulionu,fond"),
        Entry(.wasser, "wasser,water,eau,agua,acqua,woda,wody")
    ]

    private static let meat: [Entry] = [
        Entry(.fleisch, "rind,beef,boeuf,ternera,manzo,rundvlees,wolowin,lamm,lamb,agneau,schwein,pork,porc,cerdo,maiale,wieprz,steak,carne"),
        Entry(.hackfleisch, "rinderhack,hackfleisch,hack,mince,ground beef,viande hachee,carne picada,carne macinata,macinato,gehakt,mieso mielone,miesa mielonego"),
        Entry(.haehnchen, "hahnchen,huhn,chicken,poulet,pollo,frango,kip,kurczak,pute,turkey,dinde"),
        Entry(.speck, "speck,bacon,lardons,pancetta,boczek,boczku,panceta"),
        Entry(.schinken, "schinken,ham,jambon,jamon,prosciutto,presunto,szynk,wurst,sausage,chorizo,salami"),
        Entry(.lachs, "lachs,salmon,saumon,salmone,salmao,zalm,losos"),
        Entry(.garnele, "garnele,shrimp,prawn,crevette,gamba,gamber,camarao,garnaal,garnalen,krewet"),
        Entry(.fisch, "fisch,fish,poisson,pescado,pesce,peixe,thunfisch,tuna,thon,atun,tonno,atum,kabeljau,bacalao,dorsz,sardelle,anchov")
    ]
}
