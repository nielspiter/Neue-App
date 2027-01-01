import Foundation

/// Beschwerden, die in eine Hautarztpraxis gehören, auch wenn das Foto nichts zeigt.
/// Eine Angabe ist nur, was jemand angetippt hat (`loss`). Aus getipptem Text entsteht nie eine Angabe, nur eine Frage: Wörter allein
/// unterscheiden nicht, ob etwas besser geworden ist, jemand anderen betrifft oder längst vorbei ist. Erkannt wird auf dem iPhone.
enum Symptom: String, CaseIterable, Codable {
    /// `sudden` steht nur in älteren Checks, dort aus dem Text erkannt; es wird nie als Angabe gezeigt. `loss` ist der Schalter,
    /// `lossAsked` die offene Frage danach: Ein Text klang nach Ausfall, beantwortet ist nichts.
    case pain, itch, scar, wound, redness, sudden, patchy, loss, lossAsked

    var title: String { T("symptom.\(rawValue)") }

    /// Gespeicherte Form („pain,scar“) zurück in die Liste.
    static func list(_ raw: String) -> [Symptom] {
        let ids = raw.split(separator: ",").map(String.init)
        return allCases.filter { ids.contains($0.rawValue) }
    }

    static func raw(_ list: [Symptom]) -> String { allCases.filter(list.contains).map(\.rawValue).joined(separator: ",") }

    /// Offene Fragen, `nil` ohne. Die Frage nach Haarausfall enthält immer den allgemeinen Rat zur Hautarztpraxis: Der darf nicht davon
    /// abhängen, ob jemand den Schalter antippt oder die KI etwas sagt. Ist der Schalter an, ist sie beantwortet.
    static func question(_ list: [Symptom]) -> String? {
        let isStated = list.contains(.loss), asksLoss = list.contains(.lossAsked) && !isStated
        var lines = asksLoss ? [T("loss.ask")] : []
        let open = list.filter { $0 != .loss && $0 != .lossAsked && !($0 == .sudden && (isStated || asksLoss)) }
        if !open.isEmpty { lines.append(T("doctor.typed", open.map(\.title).joined(separator: ", "))) }
        return lines.isEmpty ? nil : lines.joined(separator: " ")
    }

    /// „Trifft nicht zu“ gilt nur für das, was gerade gefragt wird. Bei eingeschaltetem Schalter ist die Frage nach Haarausfall nicht zu sehen;
    /// schaltet jemand ihn wieder aus, muss sie wiederkommen.
    static func declining(_ list: [Symptom], already: [Symptom]) -> [Symptom] {
        let isStated = list.contains(.loss)
        let asked = list.filter { $0 != .loss && !(isStated && ($0 == .lossAsked || $0 == .sudden)) }
        return allCases.filter { asked.contains($0) || already.contains($0) }
    }

    // MARK: Erkennen

    /// Wortanfänge („schmerz“ trifft „schmerzen“). Ein Wort mit „=“ davor muss genau so dastehen, eines mit Leerzeichen
    /// sind mehrere Wortanfänge hintereinander.
    private static let common: [Symptom: [String]] = [
        .pain: ["schmerz", "=weh", "wehtu", "=pain", "=pains", "painful", "=hurt", "=hurts", "hurting", "=sore", "soreness", "=ache", "=aches", "=aching",
                "tender", "douleur", "douloureu", "fait mal", "=dolor", "=dolores", "dolorid", "duele", "dolore", "dolorant", "fa male", "fanno male", "doloros",
                "pijn"],
        .itch: ["juck", "brenn", "itch", "=burn", "=burns", "burning", "demang", "grattent", "gratte", "brule", "brulure", "picazon", "=picor", "=pica",
                "quemazon", "=arde", "=arden", "escuece", "prur", "prude", "pizzic", "brucia", "bruciore", "coceira", "comich", "=ardor", "queimadura",
                "queimacao", "jeuk", "swedz", "swiad", "piecze", "pieka"],
        .scar: ["narbe", "narbig", "vernarb", "=scar", "=scars", "=scarring", "=scarred", "cicatri", "litteken", "blizn"],
        .wound: ["=wund", "=wunde", "=wunden", "=blutet", "=blutig", "=bluten", "blutung", "=eiter", "eitrig", "eitert", "pustel", "entzund", "=nasst", "nassende", "oozing", "=oozes", "weeping", "suinte", "supura", "=essuda", "=nattend", "=saczy", "wound",
                 "bleed", "=blood", "=pus", "pustul", "scab", "infect", "inflam", "=plaie", "=plaies", "saign", "croute", "herida", "sangr", "costra",
                 "ferita", "ferite", "sanguin", "crosta", "crosticin", "ferida", "infec", "infiam", "infecc", "=wond", "=wonden", "wondje", "bloed",
                 "korstje", "ontstek", "ontstoken", "krwaw", "strup", "=ropa", "ropn", "zapalen"],
        .redness: ["rotung", "gerotet", "redness", "rougeur", "rote stelle", "roten stelle", "rote fleck", "roten fleck", "roter fleck", "rote punkt",
                   "rote haut", "rote kopfhaut", "kopfhaut ist rot", "red spot", "red area", "red mark", "red bump", "red skin", "red scalp", "red patch",
                   "scalp is red", "tache rouge", "taches rouge", "plaque rouge", "zone rouge", "zones rouge", "peau rouge", "bouton rouge", "chevelu rouge",
                   "mancha roja", "zona roja", "punto rojo", "grano rojo", "granos rojo", "piel roja", "cabelludo rojo", "macchia rossa", "macchie rosse",
                   "chiazza rossa", "chiazze rosse", "zona rossa", "zone rosse", "punti rossi", "pelle rossa", "cute rossa", "mancha vermelha",
                   "manchas vermelha", "zona vermelha", "zonas vermelha", "ponto vermelho", "pontos vermelho", "pele vermelha", "cabeludo vermelho",
                   "rode plek", "rode vlek", "rode huid", "rode hoofdhuid", "rode stip", "hoofdhuid is rood", "czerwone plam", "czerwona plam",
                   "czerwone miejsc", "czerwone krost", "czerwone kropk", "czerwona skor", "skora jest czerwona", "rojez", "rojeces", "enrojec", "irritad", "arrossa", "rossore", "vermelhid", "avermelh",
                   "roodheid", "zaczerwien"],
        .patchy: ["kreisrund", "kahler fleck", "kahlen fleck", "kahle fleck", "runde loch", "rundes loch", "runden loch", "runde locher", "loch im haar", "locher im haar", "round hole", "hole in my hair", "bald area", "trou rond", "trou dans les cheveux", "trous dans les cheveux", "agujero en el pelo", "buco nei capelli", "buchi nei capelli", "buraco no cabelo", "rond gat", "gat in mijn haar", "lysa plam", "lyse plam", "dziura we wlosach", "runde stelle", "runden stelle", "runde kahle", "kahle stelle", "kahlen stelle", "kahlstelle", "fleckig", "patch",
                  "bald spot", "round spot", "=plaque", "=plaques", "zone ronde", "zones rondes", "pelade", "=calva", "=calvas", "redond", "placas",
                  "parche", "chiazz", "rotond", "pelada", "clareira", "kale plek", "ronde plek", "plackowat", "lyse", "lysy placek", "okragl", "=placki",
                  "alopecia areata"]
    ]

    /// Wörter, die in einer anderen der acht Sprachen etwas ganz anderes heißen: nur in ihrer eigenen.
    private static let own: [String: [Symptom: [String]]] = [
        "fr": [.pain: ["=mal"]],
        "es": [.wound: ["=llaga", "=llagas"]],
        "pt": [.pain: ["=dor", "=dores", "=doi", "=doem", "=doer"], .itch: ["=coca", "=cocam", "=cocar", "cocando", "=arde", "=queima"]],
        "nl": [.pain: ["=zeer"], .itch: ["=brandt", "=branden", "brandend", "=branderig"], .wound: ["=etter"]],
        "pl": [.pain: ["=bol", "=bolu", "boli", "=bole", "bolesn"], .wound: ["=rana", "=rany", "=ran"]]
    ]

    /// Klingt der Text nach Haarausfall? Absichtlich weit und ohne Rücksicht auf Verneinung oder Besserung: Die App macht damit nur auf den
    /// Schalter aufmerksam und behauptet nichts.
    private static let lossWords = [
        "ausfall", "haarausfall", "haarverlust", "ausgefall", "ausgeh", "ausgegang", "=fallen", "=fallt", "=fielen", "haare gehen", "haar geht", "verlier", "verlor", "buschel",
        "plotzlich", "schlagartig", "massenhaft", "kahl", "=loss", "hairloss", "=lose", "losing", "loosing", "=lost", "falling", "=fall", "falls out", "fell out",
        "coming out", "comes out", "shed", "clump", "chunk", "handful", "sudden", "thinning", "chute", "tombe", "perd", "perte", "poignee", "touffe", "soudain",
        "caida", "=cae", "=caen", "cayendo", "=cayo", "pierd", "perdi", "mechones", "punado", "repentin", "de repente", "cadut", "cadono", "cadendo", "perdo", "perdendo",
        "perdit", "ciocche", "manciat", "improvvis", "queda", "=cai", "=caem", "=cair", "caindo", "caiu", "perder", "perco", "tufos", "subit", "uitval",
        "haaruitval", "haarverlies", "=valt", "=vallen", "verlies", "verliez", "verloor", "=plukken", "plotseling", "=kaal", "wypad", "=trac", "=trace", "strac", "utrat",
        "=garsc", "garsci", "nagle", "=lysie", "lysiej", "uber nacht", "von heute auf morgen", "overnight", "going bald", "tout a coup", "dun coup", "brusque",
        "de golpe", "di colpo", "allimprovvis", "calvo", "careca", "de um dia para o outro", "opeens", "=ineens", "z dnia na dzien", "raptown", "naglym"
    ]
    /// Kann auch „gleichzeitig“ heißen: Geht es im selben Satzteil um Fotos oder Checks, zählt es nur mit einem Wort für weniger Haar.
    private static let atOnce = ["auf einmal", "all at once", "de uma vez", "in een keer"]
    private static let photoWords = ["foto", "photo", "bild", "aufnahm", "picture", "imag", "immag", "afbeeld", "zdjec", "check"]
    private static let lessWords = ["weniger", "dunn", "licht", "bald", "thin", "less", "moins", "menos", "meno", "minder", "dun", "mniej"]

    static func mentionsLoss(_ text: String) -> Bool {
        // Ein Komma trennt hier nichts: „Haare gehen, seit März, aus“.
        let clauses = parts(text)
        func has(_ patterns: [String], _ words: [String]) -> Bool { words.indices.contains { index in patterns.contains { matches($0, words, at: index) } } }
        return has(lossWords, clauses.flatMap { $0 }) || clauses.contains { has(atOnce, $0) && (!has(photoWords, $0) || has(lessWords, $0)) }
    }

    private static let negations: Set<String> = [
        "kein", "keine", "keinen", "keiner", "keinerlei", "nicht", "nie", "ohne", "no", "not", "without", "never", "dont", "isnt", "doesnt", "pas", "sans",
        "aucun", "aucune", "jamais", "sin", "non", "senza", "nessun", "nessuna", "sem", "nao", "nenhum", "nenhuma", "geen", "niet", "zonder", "bez", "zadnych", "zadnego"
    ]
    /// „nicht nur Schmerzen“ ist keine Verneinung.
    private static let limits: Set<String> = ["nur", "only", "just", "seulement", "solo", "so", "apenas", "alleen", "tylko", "mehr", "seule"]

    /// Klein, ohne Akzente, in Satzteile und Wörter zerlegt.
    private static func parts(_ text: String) -> [[String]] {
        let plain = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
            .lowercased().replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "’", with: "").replacingOccurrences(of: "'", with: "")
        return plain.split(whereSeparator: { ".,;:!?\n()".contains($0) }).map { part in
            part.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        }
    }

    private static func matches(_ pattern: String, _ words: [String], at index: Int) -> Bool {
        if pattern.hasPrefix("=") { return words[index] == pattern.dropFirst() }
        let stems = pattern.split(separator: " ")
        guard index + stems.count <= words.count else { return false }
        return stems.indices.allSatisfy { words[index + $0].hasPrefix(stems[$0]) }
    }

    /// „Es juckt nicht“, „het jeukt helemaal niet“, „ça ne gratte pas“: Die Verneinung steht dahinter. Sie gilt nur, wenn der Gedanke dort
    /// auch endet. „Die Schmerzen gehen nicht weg“ und „es juckt nicht nur“ bleiben Beschwerden.
    private static let behind: Set<String> = ["nicht", "niet", "pas", "plus"]
    private static let fillers: Set<String> = ["gar", "uberhaupt", "auch", "mehr", "es", "tut", "helemaal", "ook", "meer", "het", "doet", "du", "tout", "non"]
    private static let joints: Set<String> = ["und", "en", "et", "oder", "of", "ou"]
    private static let turns: Set<String> = ["aber", "but", "mais", "pero", "ma", "mas", "maar", "ale", "sondern"]

    private static func isNegatedBehind(_ words: [String], at index: Int) -> Bool {
        var position = index + 1
        while position < words.count, fillers.contains(words[position]) { position += 1 }
        guard position < words.count, behind.contains(words[position]) else { return false }
        var next = position + 1
        while next < words.count, fillers.contains(words[next]) { next += 1 }
        return next == words.count || joints.contains(words[next]) || turns.contains(words[next])
    }

    private static func isNegated(_ words: [String], at index: Int) -> Bool {
        if isNegatedBehind(words, at: index) { return true }
        let lower = max(index - 3, 0)
        for position in stride(from: index - 1, through: lower, by: -1) where position >= 0 && negations.contains(words[position]) {
            // Nach „aber“ beginnt ein neuer Gedanke, nach „nicht nur“ folgt gerade doch etwas.
            let between = words[(position + 1)..<index]
            // „Es juckt nicht und schmerzt“: Das „nicht“ gehört zum Wort davor.
            if behind.contains(words[position]), between.contains(where: joints.contains) { continue }
            return !between.contains { limits.contains($0) || turns.contains($0) }
        }
        return false
    }

    /// Beschwerden, nach denen die App fragen soll. Haarausfall ist nicht dabei, dafür gibt es den Schalter (`mentionsLoss`).
    /// - Parameter language: Sprache der App, für Wörter, die nur dort eindeutig sind.
    static func found(in text: String, language: String = AppLang.current) -> [Symptom] {
        let phrases = parts(text)
        return allCases.filter { symptom in
            let patterns = (common[symptom] ?? []) + (own[language]?[symptom] ?? [])
            return phrases.contains { words in
                words.indices.contains { index in
                    patterns.contains { matches($0, words, at: index) } && !isNegated(words, at: index)
                }
            }
        }
    }
}

/// Der eine Hinweis auf die Hautarztpraxis, überall gleich: was angetippt wurde, was die Auswertung gesehen hat, und als Frage, was im Text vorkam.
struct DoctorHint {
    /// Angetippt oder auf dem Foto gesehen.
    private(set) var facts: [String] = []
    /// Nur im Text erkannt: Das fragt die App, sie behauptet es nicht.
    let question: String?

    /// - Parameter declined: Fragen, die mit „Trifft nicht zu“ beantwortet sind. Angetipptes und Hinweise der KI bleiben davon unberührt.
    init?(_ analysis: HairAnalysis?, symptoms: [Symptom], declined: [Symptom] = []) {
        question = Symptom.question(symptoms.filter { $0 == .loss || !declined.contains($0) })
        if symptoms.contains(.loss) { facts.append(T("doctor.loss")) }
        if let analysis {
            if analysis.seeDoctor {
                facts.append(analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
            } else if analysis.scalp == "irritated" {
                facts.append(T("doctor.irritated"))
            }
        }
        if facts.isEmpty, question == nil { return nil }
    }

    init?(_ check: HairCheck) { self.init(check.analysis, symptoms: check.typedSymptoms, declined: check.declinedSymptoms) }

    /// Plötzlicher Ausfall aus dem Fragebogen, solange kein anderer Hinweis auf die Praxis dasteht.
    static func onsetNote(beside hint: DoctorHint?, plan: HairPlan?, now: Date = .now) -> String? {
        hint == nil ? plan?.onsetNote(now: now) : nil
    }

    var title: String { facts.isEmpty ? T("doctor.question") : T("doctor.title") }
    var text: String { (facts + [question].compactMap { $0 }).joined(separator: " ") }
    /// Für den geteilten Text: ohne die Frage, sie richtet sich an die Person selbst.
    var shared: String? { facts.isEmpty ? nil : T("doctor.title") + ": " + facts.joined(separator: " ") }

    static func text(_ analysis: HairAnalysis?, symptoms: [Symptom]) -> String? { DoctorHint(analysis, symptoms: symptoms)?.text }
    static func text(_ check: HairCheck) -> String? { DoctorHint(check)?.text }
}
