import Foundation

/// Das eine Beispiel der App: Toast mit Spiegelei. Es erscheint nur im Beispiel-Modus und auf Bildschirmfotos, immer als
/// Beispiel gekennzeichnet und nie im Verlauf einer Nutzerin. Texte in der Sprache der App, Stufen aus der Tabelle.
enum DemoCheck {
    static func toast() -> FoodCheckAnalysis {
        let washed = T("lex.fruit.d")
        var analysis = dish("demo.s.toast", .caution, items: [
            FoodItem(name: T("lex.friedegg"), status: "caution", risk: "salmonella", reason: T("lex.friedegg.d"),
                     saferOption: T("demo.egg.safer"), question: T("lexq.friedegg"), ifYes: "ok", ifNo: "avoid"),
            fitting(T("demo.i.bread"), T("demo.i.bread.r")),
            fitting(T("demo.i.tomato"), washed),
            fitting(T("demo.i.pepper"), washed),
            fitting(T("demo.i.herbs"), washed)
        ])
        analysis.checkYourself = [T("demo.flowers")]
        return analysis
    }

    static func bolognese() -> FoodCheckAnalysis {
        dish("demo.s.bolognese", .caution, items: [
            FoodItem(name: T("demo.i.mince"), status: "caution", risk: "toxoplasma", reason: T("demo.s.bolognese.r"),
                     saferOption: "", question: T("demo.i.mince.q"), ifYes: "ok", ifNo: "avoid")
        ])
    }

    /// Gericht, bei dem nichts offen ist (`tofu`, `falafel`, `curry`, `oats`).
    static func fine(_ key: String) -> FoodCheckAnalysis {
        dish("demo.s.\(key)", .ok, items: [fitting(T("demo.s.\(key)"), T("demo.s.\(key).r"))])
    }

    /// Essen erkannt, aber das Foto taugt nichts: kein Urteil.
    static func unreadable() -> FoodCheckAnalysis {
        var analysis = dish("demo.s.bolognese", .unclear, items: [])
        analysis.photoQuality = "poor"
        analysis.confidence = "low"
        return analysis
    }

    /// Die übrigen Stufen für Bildschirmfotos: passt, lieber nicht, nicht in der Liste, viele Zutaten mit langem Namen.
    static func result(_ key: String) -> FoodCheckAnalysis? {
        var analysis = toast()
        switch key {
        case "ok": return fine("falafel")
        case "avoid":
            analysis.verdict = Verdict.avoid.rawValue
            analysis.items[0].status = Verdict.avoid.rawValue
            analysis.items[0].question = ""
        case "ask":
            // Ein erfundener Name, den die Tabelle nicht kennt.
            let name = "Sorvana"
            analysis.dishName = name
            analysis.items[0] = fitting(name, "")
            analysis.checkYourself = []
        case "many":
            analysis.items += bolognese().items + [fitting(T("demo.s.falafel"), T("demo.s.falafel.r")), fitting(T("demo.s.oats"), T("demo.s.oats.r"))]
            analysis.dishName = analysis.items.map(\.name).joined(separator: ", ")
        default: return nil
        }
        return analysis
    }

    private static func fitting(_ name: String, _ reason: String) -> FoodItem {
        FoodItem(name: name, status: "ok", risk: "none", reason: reason, saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
    }

    private static func dish(_ key: String, _ verdict: Verdict, items: [FoodItem]) -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: "dish", photoQuality: "good", dishName: T(key), verdict: verdict.rawValue,
                          verdictReason: items.first?.reason ?? "", confidence: "medium", labelText: "", items: items, caffeineMg: 0,
                          containsAlcohol: false, makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }
}

/// Obst, Gemüse und Kräuter, die meist roh auf dem Teller liegen: Dann erinnert das Ergebnis ans Waschen
/// (Gesund ins Leben, wie `lex.fruit`). Wortanfänge in den acht Sprachen; mehr als der Hinweis hängt nicht daran.
enum Produce {
    private static let stems = [
        "tomat", "tomaat", "pomodor", "pomidor", "paprik", "bell pepper", "green pepper", "red pepper", "poivron", "pimient", "peperon", "piment",
        "salat", "salad", "lettuce", "laitue", "lechuga", "lattuga", "alface", "sałat", "rucola", "rúcula", "rocket", "roquette", "rukola",
        "gurke", "cucumber", "concombre", "pepino", "cetriol", "komkommer", "ogórek", "ogórk",
        "kräuter", "herbs", "herbes", "hierbas", "erbe aromatiche", "ervas", "kruiden", "zioła",
        "petersil", "parsley", "persil", "perejil", "prezzemol", "salsinha", "peterselie", "pietruszk",
        "beeren", "berries", "erdbeer", "strawberr", "fraise", "fresas", "fragol", "morango", "aardbei", "truskawk", "malin", "borówk",
        "apfel", "äpfel", "apple", "pommes fraîches", "manzana", "mela ", "maçã", "jabłk",
        "trauben", "grapes", "raisins", "uvas", "druiven", "winogron", "radies", "radish", "radis", "rábano", "ravanell", "rabanete", "rzodkiewk",
        "karott", "möhre", "carrot", "carotte", "zanahoria", "carote", "cenoura", "wortel", "marchew"
    ]

    static func isEatenRaw(_ name: String) -> Bool {
        let text = name.lowercased() + " "
        return stems.contains { stem in
            text.hasPrefix(stem) || text.contains(" " + stem) || (stem.count >= 5 && text.contains(stem))
        }
    }
}
