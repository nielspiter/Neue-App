import Foundation

/// Hilfe in der App (Abgleich Nr. 198, 199): kurze, ehrliche Artikel dazu, wie GainPlate rechnet und was es nicht kann,
/// durchsuchbar, Deutsch und Englisch. Erreichbar im Profil unter „Hilfe und Kontakt“. Kein Netz nötig.
enum HelpCenter {
    /// Ein Artikel. Texte liegen in den Übersetzungen (`help3.<id>.title` / `.body`).
    enum Article: String, CaseIterable, Identifiable {
        case map, range, question, logging, diary, weekly, expenditure, protection, data, subscription, shortcuts
        // Paket P8 (Nr. 46): weitere Artikel für alle drei Ziele; Texte und Sichtbarkeit in `HelpArticlesP8.swift`.
        case energy, protein, macros, weightTrend, weighing, goalGain, goalMaintain, goalLose, loseSafety, appetite
        case training, programStyles, weekBudget, barcode, ownFoods, weekPlan, health, reminders, backup, missedDays
        case eatingOut
        // GP-0093 (D263): Artikel zu den neuen Funktionen der Stufe 2; Texte und Sichtbarkeit in `Z2HelpArticles.swift`.
        case weekStrip, originValues, pace, bmi, photoPrivacy
        // GP-0156 (D308): „Wie entsteht der Gesundheitswert?“ (Stufe 2, Texte und Sichtbarkeit in `Z2HelpArticles.swift`).
        case mealScore

        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .map: return "map"
            case .range: return "arrow.left.and.right"
            case .question: return "questionmark.bubble"
            case .logging: return "square.and.pencil"
            case .diary: return "book.closed"
            case .weekly: return "arrow.triangle.2.circlepath"
            case .expenditure: return "flame"
            case .protection: return "heart.text.square"
            case .data: return "lock.shield"
            case .subscription: return "creditcard"
            case .shortcuts: return "hand.tap"
            default: return P8Help.symbol(self)
            }
        }

        var title: String {
            switch self {
            case .map: return T("help3.map.title")
            case .range: return T("help3.range.title")
            case .question: return T("help3.question.title")
            case .logging: return T("help3.logging.title")
            case .diary: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.diary.title")) : T("help3.diary.title")
            case .weekly: return T("help3.weekly.title")
            case .expenditure: return T("help3.expenditure.title")
            case .protection: return T("help3.protection.title")
            case .data: return T("help3.data.title")
            case .subscription: return T("help3.subscription.title")
            case .shortcuts: return T("help3.shortcuts.title")
            default: return P8Help.title(self)
            }
        }

        var body: String {
            switch self {
            case .map: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.map.body")) : T("help3.map.body")
            case .range: return T("help3.range.body")
            case .question: return T("help3.question.body")
            case .logging: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.logging.body")) : T("help3.logging.body")
            case .diary: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.diary.body")) : T("help3.diary.body")
            case .weekly: return T("help3.weekly.body")
            case .expenditure: return T("help3.expenditure.body")
            case .protection: return NewSurface.isOn ? T("ns.help3.protection.body") : T("help3.protection.body")
            case .data: return T("help3.data.body")
            case .subscription: return NewSurface.isOn ? T(Stage2Wording.key("help3.subscription.body")) : T("help3.subscription.body")
            case .shortcuts: return NewSurface.isOn ? T(Stage2Wording.key("help3.shortcuts.body")) : T("help3.shortcuts.body")
            default: return P8Help.body(self)
            }
        }

        /// Wo man das in der App findet (eine Zeile unter dem Artikel, roter Faden).
        var whereToFind: String {
            switch self {
            case .map: return NewSurface.isOn ? T("ns.help3.map.where") : T("help3.map.where")
            case .range: return NewSurface.isOn ? T("ns.help3.range.where") : T("help3.range.where")
            case .question: return T("help3.question.where")
            case .logging: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.logging.where")) : T("help3.logging.where")
            case .diary: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.diary.where")) : T("help3.diary.where")
            case .weekly: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.weekly.where")) : T("help3.weekly.where")
            case .expenditure: return NewSurface.isOn ? T("ns.help3.expenditure.where") : T("help3.expenditure.where")
            case .protection: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.protection.where")) : T("help3.protection.where")
            case .data: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.data.where")) : T("help3.data.where")
            case .subscription: return NewSurface.isOn ? T(Stage2Wording.key("ns.help3.subscription.where")) : T("help3.subscription.where")
            case .shortcuts: return NewSurface.isOn ? T("ns.help3.shortcuts.where") : T("help3.shortcuts.where")
            default: return P8Help.whereToFind(self)
            }
        }
    }

    /// Suche ohne Rücksicht auf Groß-/Kleinschreibung und Umlaute/Akzente. Jedes Wort der Suche muss in Titel oder Text
    /// vorkommen. Leere Suche: alle, in fester Reihenfolge. Treffer im Titel zuerst.
    static func search(_ query: String, in items: [(id: String, title: String, body: String)]) -> [String] {
        let words = normalize(query).split(whereSeparator: { $0 == " " }).map(String.init).filter { !$0.isEmpty }
        guard !words.isEmpty else { return items.map(\.id) }
        let hits = items.filter { item in
            let text = normalize(item.title + " " + item.body)
            return words.allSatisfy { text.contains($0) }
        }
        let inTitle = hits.filter { item in words.allSatisfy { normalize(item.title).contains($0) } }
        let rest = hits.filter { item in !inTitle.contains { $0.id == item.id } }
        return (inTitle + rest).map(\.id)
    }

    static func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de"))
            .replacingOccurrences(of: "ß", with: "ss")
    }

    static func search(_ query: String) -> [Article] {
        let items = Article.allCases.map { (id: $0.rawValue, title: $0.title, body: $0.body) }
        return search(query, in: items).compactMap(Article.init(rawValue:))
    }

    /// Kontakt per E-Mail. Noch keine Adresse hinterlegt (weder in APP.md noch in STORE.md): die Knöpfe stehen dann
    /// ausgegraut mit „Adresse folgt“, statt eine leere Mail zu öffnen. Sobald es eine Adresse gibt, hier eintragen.
    static let supportEmail: String? = nil

    enum MailKind { case wish, bug }

    /// mailto-Link mit Betreff, oder `nil` ohne Adresse.
    static func mailURL(_ kind: MailKind, address: String? = HelpCenter.supportEmail, version: String = HelpCenter.appVersion) -> URL? {
        guard let address, address.contains("@") else { return nil }
        let subject = kind == .wish ? T("help3.mail.wishSubject", version) : T("help3.mail.bugSubject", version)
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address
        parts.queryItems = [URLQueryItem(name: "subject", value: subject)]
        return parts.url
    }

    static var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }
}
