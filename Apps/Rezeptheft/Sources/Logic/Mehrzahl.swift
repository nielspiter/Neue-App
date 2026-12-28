import Foundation

/// „2 Zwiebeln“ statt „2 Zwiebel“: Beim Umrechnen der Portionen und beim Zusammenzählen ändert sich die Zahl, der Name muss mitgehen.
/// Nur für häufige Zutaten, die man einzeln zählt, in der Sprache des Rezepts. Unbekanntes bleibt, wie es im Rezept steht.
enum Mehrzahl {
    static func name(_ name: String, quantity: Double?, unit: MeasureUnit?, language: String = AppLanguage.current) -> String {
        guard unit == nil, let quantity, quantity > 0, let table = tables[language] else { return name }
        let end = name.firstIndex(where: { $0 == "," || $0 == "(" }) ?? name.endIndex
        let head = String(name[..<end])
        let tail = String(name[end...])
        let gap = head.hasSuffix(" ") ? " " : ""
        var words = head.split(separator: " ").map(String.init)
        guard let last = words.last, let forms = table[last.lowercased()] else { return name }
        let plural = quantity > 1.001
        // Ein Eigenschaftswort davor darf bleiben, wie es ist: „rote Zwiebel“ und „rote Zwiebeln“, „red onions“. Sonst nichts ändern.
        if words.count > 1 {
            let fits = language == "en" || (plural && ["de", "nl"].contains(language) && words.dropLast().allSatisfy { $0.hasSuffix("e") })
            guard fits else { return name }
        }
        guard let new = pick(forms, quantity: quantity, language: language) else { return name }
        let upper = last.first?.isUppercase == true
        words[words.count - 1] = upper ? new.prefix(1).uppercased() + String(new.dropFirst()) : new
        return words.joined(separator: " ") + gap + tail
    }

    /// Sprachen, in denen diese Zutat vorkommt.
    static func languages(_ word: String) -> Set<String>? { byWord[word.lowercased()] }

    private static let byWord: [String: Set<String>] = {
        var out: [String: Set<String>] = [:]
        for (language, table) in tables { for word in table.keys { out[word, default: []].insert(language) } }
        return out
    }()

    /// Polnisch hat zwei Mehrzahlen („2 cebule“, „5 cebul“) und bei Brüchen eine eigene Form: dort bleibt der Name stehen.
    private static func pick(_ forms: [String], quantity: Double, language: String) -> String? {
        guard language == "pl" else { return quantity > 1.001 ? forms.last : forms.first }
        let whole = Int(quantity.rounded())
        guard abs(quantity - Double(whole)) < 0.001, forms.count == 3 else { return nil }
        if whole == 1 { return forms[0] }
        let few = (2...4).contains(whole % 10) && !(12...14).contains(whole % 100)
        return few ? forms[1] : forms[2]
    }

    /// Sprache → jede Form (klein) → alle Formen, Einzahl zuerst.
    private static let tables: [String: [String: [String]]] = sources.mapValues { text in
        var table: [String: [String]] = [:]
        for entry in text.split(whereSeparator: \.isWhitespace) {
            let forms = entry.split(separator: "/").map(String.init)
            for form in forms { table[form] = forms }
        }
        return table
    }

    private static let sources: [String: String] = [
        "de": """
            zwiebel/zwiebeln frühlingszwiebel/frühlingszwiebeln schalotte/schalotten knoblauchzehe/knoblauchzehen zitrone/zitronen
            limette/limetten orange/orangen tomate/tomaten kartoffel/kartoffeln süßkartoffel/süßkartoffeln karotte/karotten möhre/möhren
            gurke/gurken aubergine/auberginen banane/bananen birne/birnen feige/feigen avocado/avocados paprikaschote/paprikaschoten
            chilischote/chilischoten apfel/äpfel ei/eier lorbeerblatt/lorbeerblätter
            """,
        "en": """
            onion/onions shallot/shallots clove/cloves lemon/lemons lime/limes orange/oranges tomato/tomatoes potato/potatoes
            carrot/carrots cucumber/cucumbers aubergine/aubergines eggplant/eggplants courgette/courgettes banana/bananas pear/pears
            fig/figs avocado/avocados pepper/peppers apple/apples egg/eggs
            """,
        "fr": """
            oignon/oignons échalote/échalotes citron/citrons orange/oranges tomate/tomates carotte/carottes concombre/concombres
            aubergine/aubergines courgette/courgettes banane/bananes poire/poires figue/figues avocat/avocats poivron/poivrons
            pomme/pommes œuf/œufs
            """,
        "es": """
            cebolla/cebollas chalota/chalotas limón/limones lima/limas naranja/naranjas tomate/tomates patata/patatas zanahoria/zanahorias
            pepino/pepinos berenjena/berenjenas calabacín/calabacines plátano/plátanos pera/peras higo/higos aguacate/aguacates
            pimiento/pimientos manzana/manzanas huevo/huevos
            """,
        "it": """
            cipolla/cipolle scalogno/scalogni limone/limoni arancia/arance pomodoro/pomodori patata/patate carota/carote
            cetriolo/cetrioli melanzana/melanzane zucchina/zucchine banana/banane pera/pere fico/fichi avocado/avocado
            peperone/peperoni mela/mele uovo/uova
            """,
        "nl": """
            ui/uien sjalot/sjalotten knoflookteentje/knoflookteentjes citroen/citroenen limoen/limoenen sinaasappel/sinaasappels
            tomaat/tomaten aardappel/aardappelen wortel/wortels komkommer/komkommers aubergine/aubergines courgette/courgettes
            banaan/bananen peer/peren vijg/vijgen avocado/avocado's paprika/paprika's appel/appels ei/eieren
            """,
        "pt": """
            cebola/cebolas chalota/chalotas limão/limões lima/limas laranja/laranjas tomate/tomates batata/batatas cenoura/cenouras
            pepino/pepinos beringela/beringelas curgete/curgetes banana/bananas pera/peras figo/figos abacate/abacates
            pimento/pimentos maçã/maçãs ovo/ovos
            """,
        "pl": """
            cebula/cebule/cebul szalotka/szalotki/szalotek cytryna/cytryny/cytryn limonka/limonki/limonek pomarańcza/pomarańcze/pomarańczy
            pomidor/pomidory/pomidorów ziemniak/ziemniaki/ziemniaków marchewka/marchewki/marchewek ogórek/ogórki/ogórków
            cukinia/cukinie/cukinii banan/banany/bananów gruszka/gruszki/gruszek figa/figi/fig papryka/papryki/papryk
            jabłko/jabłka/jabłek jajko/jajka/jajek
            """
    ]
}
