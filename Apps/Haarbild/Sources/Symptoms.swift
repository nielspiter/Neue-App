import Foundation

/// Beschwerden, die jemand beim Nachfragen eintippt und die in eine Praxis gehören, auch wenn das Foto nichts zeigt.
/// Erkannt wird auf dem iPhone, nur anhand von Wörtern, in allen acht Sprachen. Das ist keine Diagnose, und lieber steht der
/// Hinweis einmal zu viel da als einmal zu wenig.
enum Symptom: String, CaseIterable, Codable {
    /// `sudden` meint plötzlichen oder starken Ausfall.
    case pain, itch, scar, wound, redness, sudden, patchy

    var title: String { T("symptom.\(rawValue)") }

    /// Gespeicherte Form („pain,scar“) zurück in die Liste.
    static func list(_ raw: String) -> [Symptom] {
        let ids = raw.split(separator: ",").map(String.init)
        return allCases.filter { ids.contains($0.rawValue) }
    }

    static func raw(_ list: [Symptom]) -> String { allCases.filter(list.contains).map(\.rawValue).joined(separator: ",") }

    /// Hinweis zu eingetippten Beschwerden, `nil` ohne.
    static func note(_ list: [Symptom]) -> String? {
        list.isEmpty ? nil : T("doctor.typed", list.map(\.title).joined(separator: ", "))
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
        .sudden: ["plotzlich", "schlagartig", "buschel", "uber nacht", "auf einmal", "von heute auf morgen", "all at once", "tout a coup", "dun coup", "de golpe", "allimprovvis", "di colpo", "de uma vez", "de um dia para o outro", "opeens", "in een keer", "z dnia na dzien", "raptown", "sudden", "clump", "overnight", "handful", "soudain", "brusque", "par touffe",
                  "par poignee", "repentin", "de repente", "mechones", "subit", "improvvis", "=ciocche", "=tufos", "plotseling", "=ineens", "plukken",
                  "nagle", "naglym", "garsci"],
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

    /// „Auf einmal“ kann auch „gleichzeitig“ heißen. Geht es im selben Satzteil um Fotos, zählt es nur mit einem Wort für Ausfall.
    private static let atOnce: Set<String> = ["auf einmal", "all at once", "tout a coup", "dun coup", "de golpe", "de uma vez", "di colpo", "in een keer"]
    private static let photoWords = ["foto", "photo", "bild", "aufnahm", "picture", "imag", "immag", "afbeeld", "zdjec"]
    private static let lossWords = ["ausfall", "haarausfall", "ausgefall", "haarverlust", "fallen", "verlier", "verlor", "weniger", "kahl", "loss", "losing", "lost",
                                    "falling", "fell", "shed", "bald", "chute", "tomb", "perd", "caida", "cae", "cayo", "pierd", "menos", "cadut", "cadono", "meno",
                                    "queda", "cai", "caiu", "uitval", "haaruitval", "verlies", "verloor", "minder", "kaal", "wypad", "stracil", "mniej"]

    /// Starker Ausfall ohne das Wort „plötzlich“: Haar, Ausfall und Stärke im selben Satzteil, in beliebiger Reihenfolge.
    private struct HeavyLoss {
        let hair: [String]
        let loss: [String]
        let strength: [String]
    }

    private static let heavyLoss = [
        HeavyLoss(hair: ["haar", "kopfhaar"], loss: ["ausfall", "haarausfall", "haarverlust", "ausgefallen", "=fallen", "=gehen", "verlier", "verlor"],
                  strength: ["stark", "massiv", "extrem", "heftig", "schnell", "=viel", "=viele", "=rasant"]),
        HeavyLoss(hair: ["hair"], loss: ["hair loss", "hairloss", "falling", "fall out", "falls out", "shedding", "losing", "lost"],
                  strength: ["=fast", "quick", "rapid", "a lot", "=lots", "heav", "sever", "massiv", "excessiv", "extrem"]),
        HeavyLoss(hair: ["cheveu"], loss: ["chute", "tomb", "=perds", "perdu"], strength: ["beaucoup", "=fort", "=forte", "=vite", "rapid", "massiv", "intens", "enorm"]),
        HeavyLoss(hair: ["=pelo", "cabello"], loss: ["caida", "=cae", "=caen", "cayendo", "pierdo", "perdiendo"], strength: ["=mucho", "=mucha", "fuert", "rapid", "intens", "masiv"]),
        HeavyLoss(hair: ["capell"], loss: ["caduta", "cadono", "cadendo", "perdo", "perdendo", "perdita"], strength: ["=molto", "=molti", "=tanti", "=forte", "rapid", "veloc", "intens", "massicc"]),
        HeavyLoss(hair: ["cabelo"], loss: ["queda", "=cai", "=caem", "=cair", "caindo", "perco", "perdendo"], strength: ["=muito", "=muita", "=forte", "rapid", "intens", "massiv", "depressa"]),
        HeavyLoss(hair: ["haar", "=haren"], loss: ["haaruitval", "uitval", "=valt", "=vallen", "verlies", "verloor", "haarverlies"], strength: ["=veel", "=snel", "hevig", "sterk", "=erg", "=ernstige"]),
        HeavyLoss(hair: ["wlos"], loss: ["wypad", "=trace", "utrat"], strength: ["mocno", "siln", "=duzo", "szybk", "bardzo", "intensyw", "masow"])
    ]

    private static func isHeavyLoss(_ words: [String]) -> Bool {
        func places(_ patterns: [String]) -> [Int] { words.indices.filter { index in patterns.contains { matches($0, words, at: index) } } }
        return heavyLoss.contains { group in
            guard !places(group.hair).isEmpty else { return false }
            // „Die Haare fallen schön“, „gehen schnell zu frisieren“: Diese zwei Wörter brauchen das „aus“.
            let losses = places(group.loss).filter { !["fallen", "gehen"].contains(words[$0]) || words.contains("aus") }
            return losses.contains { !isNegated(words, at: $0) } && places(group.strength).contains { !isNegated(words, at: $0) }
        }
    }

    /// Meint „auf einmal“ hier die Fotos?
    private static func isAboutPhotos(_ words: [String]) -> Bool {
        func has(_ stems: [String]) -> Bool { words.contains { word in stems.contains { word.hasPrefix($0) } } }
        return has(photoWords) && !has(lossWords)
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

    /// - Parameter language: Sprache der App, für Wörter, die nur dort eindeutig sind.
    static func found(in text: String, language: String = AppLang.current) -> [Symptom] {
        let phrases = parts(text)
        return allCases.filter { symptom in
            let patterns = (common[symptom] ?? []) + (own[language]?[symptom] ?? [])
            return phrases.contains { words in
                if symptom == .sudden, isHeavyLoss(words) { return true }
                let isAboutPhotos = isAboutPhotos(words)
                return words.indices.contains { index in
                    patterns.contains { matches($0, words, at: index) && !(isAboutPhotos && atOnce.contains($0)) } && !isNegated(words, at: index)
                }
            }
        }
    }
}

/// Der eine Hinweis auf die Hautarztpraxis: eingetippte Beschwerden, dazu was die Auswertung gesehen hat. Überall gleich.
enum DoctorHint {
    static func text(_ analysis: HairAnalysis?, symptoms: [Symptom]) -> String? {
        var lines: [String] = []
        if let typed = Symptom.note(symptoms) { lines.append(typed) }
        if let analysis {
            if analysis.seeDoctor {
                lines.append(analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
            } else if analysis.scalp == "irritated" {
                lines.append(T("doctor.irritated"))
            }
        }
        return lines.isEmpty ? nil : lines.joined(separator: " ")
    }

    static func text(_ check: HairCheck) -> String? { text(check.analysis, symptoms: check.typedSymptoms) }
}
