import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (passt zu proxy/src/recipes/kids.ts)

struct QuizQuestion: Codable, Hashable {
    var question: String
    var options: [String]
    var correct: Int

    /// Nur Fragen mit 2 bis 4 Antworten und gültiger richtiger Antwort.
    var isValid: Bool {
        !question.trimmingCharacters(in: .whitespaces).isEmpty
            && (2...4).contains(options.count)
            && options.indices.contains(correct)
            && options.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
}

/// Nachfrage eines neugierigen Kindes mit Antwort ("Warum ...?"). Kommt mit der ersten Antwort, kostet nichts extra.
struct FollowUp: Codable, Hashable {
    var question: String
    var answer: String
}

struct FindAnalysis: Codable, Hashable {
    var subjectKind: String
    var name: String
    var displayName: String
    var category: String
    var confidence: String
    var lookCloser: String
    var alternative: String
    var explanation: [String]
    var funFact: String
    var traits: [String]
    var safety: String
    var safetyNote: String
    var quiz: [QuizQuestion]
    var mission: String
    var parentTip: String
    var refusal: String
    /// Optional, damit ältere gespeicherte Funde (ohne Nachfragen) weiter lesbar sind.
    var questions: [FollowUp]?
    /// Erkennungsmerkmale („rote Flügeldecken“). Optional wie `questions`.
    var features: [String]?

    var followUps: [FollowUp] { questions ?? [] }

    enum CodingKeys: String, CodingKey {
        case subjectKind = "subject_kind", name, displayName = "display_name", category, confidence
        case lookCloser = "look_closer", alternative, explanation, funFact = "fun_fact", traits, safety
        case safetyNote = "safety_note", quiz, mission, parentTip = "parent_tip", refusal, questions, features
    }

    /// Menschen, unklare und ungeeignete Fotos werden nie erklärt und kosten keine Gratis-Entdeckung.
    var isRefused: Bool {
        ["person", "unclear", "unsuitable"].contains(subjectKind)
    }

    var isUsable: Bool {
        !isRefused && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var kind: FindCategory { FindCategory(rawValue: category) ?? .home }
    var certainty: Certainty { Certainty(rawValue: confidence) ?? .guess }

    /// Sicherheitsstufe nach den festen Regeln der App (kann die KI nur verschärfen, nie lockern).
    var effectiveSafety: SafetyLevel {
        SafetyRules.effective(kind: subjectKind, category: kind, proposed: SafetyLevel(rawValue: safety) ?? .none)
    }

    /// Aufgeräumt: höchstens drei gültige Quizfragen, Texte ohne Leerzeilen, Unsicherheit bei Pilzen nie "sicher".
    var cleaned: FindAnalysis {
        var copy = ContentGuard.apply(self)
        copy.name = copy.name.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.displayName = copy.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if copy.displayName.isEmpty { copy.displayName = copy.name }
        copy.explanation = copy.explanation.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.prefix(3).map { $0 }
        copy.quiz = copy.quiz.filter(\.isValid).prefix(3).map { $0 }
        copy.questions = copy.followUps
            .map { FollowUp(question: $0.question.trimmingCharacters(in: .whitespacesAndNewlines),
                            answer: $0.answer.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .filter { !$0.question.isEmpty && !$0.answer.isEmpty }
            .prefix(3).map { $0 }
        copy.features = (copy.features ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.prefix(3).map { $0 }
        copy.traits = Array(Set(copy.traits.filter { Trait(rawValue: $0) != nil })).sorted()
        if ["fungus", "plant"].contains(copy.subjectKind), copy.certainty == .sure { copy.confidence = Certainty.fairlySure.rawValue }
        if copy.certainty == .sure { copy.lookCloser = ""; copy.alternative = "" }
        if copy.isRefused {
            copy.explanation = []
            copy.quiz = []
            copy.traits = []
            copy.questions = []
            copy.features = []
        }
        return copy
    }
}

// MARK: - Feste Begriffe

enum Certainty: String, CaseIterable {
    case sure, fairlySure = "fairly_sure", guess

    var title: String { T("certainty.\(rawValue)") }
    var symbol: String {
        switch self {
        case .sure: return "star.fill"
        case .fairlySure: return "star.leadinghalf.filled"
        case .guess: return "questionmark.circle.fill"
        }
    }
    /// Füllstand des kleinen Rings im Ergebnis.
    var level: Double {
        switch self {
        case .sure: return 1
        case .fairlySure: return 0.66
        case .guess: return 0.33
        }
    }
}

enum FindCategory: String, CaseIterable, Identifiable {
    case animals, plants, vehicles, nature, home, food, tech, buildings, toys
    var id: String { rawValue }

    var title: String { T("cat.\(rawValue)") }
    var symbol: String {
        switch self {
        case .animals: return "pawprint.fill"
        case .plants: return "leaf.fill"
        case .vehicles: return "car.side.fill"
        case .nature: return "mountain.2.fill"
        case .home: return "house.fill"
        case .food: return "carrot.fill"
        case .tech: return "gearshape.2.fill"
        case .buildings: return "building.columns.fill"
        case .toys: return "puzzlepiece.fill"
        }
    }
    /// Feste Farbe je Album-Seite (Farbton 0...1).
    var hue: Double {
        switch self {
        case .animals: return 0.07
        case .plants: return 0.33
        case .vehicles: return 0.58
        case .nature: return 0.12
        case .home: return 0.92
        case .food: return 0.02
        case .tech: return 0.68
        case .buildings: return 0.78
        case .toys: return 0.48
        }
    }
}

enum SafetyLevel: String, CaseIterable, Comparable {
    case none, askAdult = "ask_adult", dontTouch = "dont_touch", dontEat = "dont_eat", keepAway = "keep_away"

    private var rank: Int {
        switch self {
        case .none: return 0
        case .askAdult: return 1
        case .dontEat: return 2
        case .dontTouch: return 3
        case .keepAway: return 4
        }
    }
    static func < (a: SafetyLevel, b: SafetyLevel) -> Bool { a.rank < b.rank }

    var title: String { T("safety.\(rawValue)") }
    var symbol: String {
        switch self {
        case .none: return "checkmark.shield.fill"
        case .askAdult: return "figure.and.child.holdinghands"
        case .dontTouch: return "hand.raised.fill"
        case .dontEat: return "mouth.fill"
        case .keepAway: return "exclamationmark.triangle.fill"
        }
    }
}

/// Feste Sicherheitsregeln, unabhängig von der KI. Bei Natur gilt immer: nur anschauen.
enum SafetyRules {
    static func effective(kind: String, category: FindCategory, proposed: SafetyLevel) -> SafetyLevel {
        var level = proposed
        switch kind {
        case "fungus":
            level = max(level, .dontTouch)
        case "plant":
            level = max(level, .dontEat)
        case "animal":
            level = max(level, .dontTouch)
        default:
            break
        }
        if category == .plants { level = max(level, .dontEat) }
        if category == .animals { level = max(level, .dontTouch) }
        return level
    }

    /// Text, den die App bei Natur immer zeigt, auch wenn die KI keinen Hinweis liefert.
    static func note(for level: SafetyLevel, aiNote: String) -> String? {
        guard level != .none else { return nil }
        let trimmed = aiNote.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? T("safety.\(level.rawValue).note") : trimmed
    }
}

enum Trait: String, CaseIterable {
    case red, yellow, green, blue, round, soft, hard, shiny
    case hasWheels = "has_wheels", alive, grows, hasLegs = "has_legs", flies
    case livesInWater = "lives_in_water", makesSound = "makes_sound", usesElectricity = "uses_electricity"
    case madeOfWood = "made_of_wood", madeOfMetal = "made_of_metal", madeOfStone = "made_of_stone"
    case edibleFood = "edible_food", outdoors, indoors, tiny, huge
}

enum AgeBand: String, CaseIterable, Identifiable {
    case small = "3-5", middle = "6-8", big = "9-11"
    var id: String { rawValue }
    var title: String { T("age.\(self == .small ? "small" : self == .middle ? "middle" : "big")") }
    var symbol: String {
        switch self {
        case .small: return "teddybear.fill"
        case .middle: return "backpack.fill"
        case .big: return "binoculars.fill"
        }
    }
}

enum Interest: String, CaseIterable, Identifiable {
    case animals, plants, vehicles, sky, rocks, tech, food, buildings
    var id: String { rawValue }
    var title: String { T("interest.\(rawValue)") }
    var english: String {
        switch self {
        case .animals: return "animals"
        case .plants: return "plants and flowers"
        case .vehicles: return "vehicles and machines"
        case .sky: return "sky and weather"
        case .rocks: return "stones and minerals"
        case .tech: return "how things work"
        case .food: return "food and cooking"
        case .buildings: return "buildings and bridges"
        }
    }
    var symbol: String {
        switch self {
        case .animals: return "tortoise.fill"
        case .plants: return "camera.macro"
        case .vehicles: return "truck.box.fill"
        case .sky: return "cloud.sun.fill"
        case .rocks: return "diamond.fill"
        case .tech: return "lightbulb.fill"
        case .food: return "fork.knife"
        case .buildings: return "building.2.fill"
        }
    }
}

/// Einstellungen der Familie (aus dem Fragebogen, im Elternbereich änderbar).
struct FamilyProfile: Equatable {
    var ageBand: AgeBand = .middle
    var interests: [Interest] = []
    var autoRead: Bool = true

    init(answers: OnboardingAnswers) {
        ageBand = answers["age"].flatMap(AgeBand.init) ?? .middle
        interests = answers.list("interests").compactMap(Interest.init)
        autoRead = answers["read"] != "button"
    }

    func apply(to answers: inout OnboardingAnswers) {
        answers.values["age"] = ageBand.rawValue
        answers.values["interests"] = interests.map(\.rawValue).joined(separator: ",")
        answers.values["read"] = autoRead ? "auto" : "button"
    }

    /// Angaben für die KI: nur Altersstufe und Interessen, nie Name oder Ort.
    var context: [String: String] {
        var out = ["age_band": ageBand.rawValue]
        if !interests.isEmpty { out["interests"] = interests.map(\.english).joined(separator: ", ") }
        return out
    }
}

// MARK: - Zustimmung der Eltern (vor dem ersten Foto, Apple 5.1.2(i))

/// Die Erlaubnis selbst speichert der Kern (`AIConsent`, gilt je KI-Dienst: wechselt der Dienst, wird neu gefragt).
/// Die App merkt sich zusätzlich das Datum für den Elternbereich.
enum ParentConsent {
    static let key = "kids.consentDate"

    static var isGiven: Bool { AIConsent.isGiven(for: AppRecipe.config.aiService) }
    static var date: Date? { isGiven ? UserDefaults.standard.object(forKey: key) as? Date : nil }

    /// Speichert die Erlaubnis im Kern (über `core`, damit auch dessen Anzeige sofort stimmt).
    @MainActor
    static func give(core: CoreServices?, now: Date = .now) {
        UserDefaults.standard.set(now, forKey: key)
        if let core { core.giveAIConsent() } else { AIConsent.give(for: AppRecipe.config.aiService) }
    }

    @MainActor
    static func withdraw(core: CoreServices?) {
        UserDefaults.standard.removeObject(forKey: key)
        if let core { core.withdrawAIConsent() } else { AIConsent.withdraw() }
    }
}

// MARK: - Gespeicherter Fund im Album

@Model
final class Find {
    var date: Date = Date()
    var name: String = ""
    var displayName: String = ""
    var categoryRaw: String = FindCategory.home.rawValue
    var confidenceRaw: String = Certainty.guess.rawValue
    var traitsRaw: String = ""
    var analysisData: Data?
    var quizCorrect: Int = 0
    var quizAsked: Int = 0
    var favorite: Bool = false
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: FindAnalysis, photo: Data?) {
        name = analysis.name
        displayName = analysis.displayName
        categoryRaw = analysis.kind.rawValue
        confidenceRaw = analysis.certainty.rawValue
        traitsRaw = analysis.traits.joined(separator: ",")
        analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: FindAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(FindAnalysis.self, from: $0) }
    }
    var category: FindCategory { FindCategory(rawValue: categoryRaw) ?? .home }
    var traits: Set<String> { Set(traitsRaw.split(separator: ",").map(String.init)) }

    // Messlatte Nr. 37: Eine Vermutung bleibt in jeder Ansicht eine Vermutung (Album, Verlauf, Detail, Quiz, PDF).
    var certainty: Certainty { Certainty(rawValue: confidenceRaw) ?? .guess }
    /// Name für Listen und Kacheln: bei einer Vermutung mit Fragezeichen.
    var listName: String { certainty == .guess ? "\(name)?" : name }
    /// Kurzer Hinweis für Detail, Verlauf und PDF; `nil`, wenn sicher.
    var certaintyNote: String? { certainty == .sure ? nil : T("certainty.short.\(certainty.rawValue)") }
    /// Darf als Wissen abgefragt werden (Bilderrätsel im Quiz)? Nur, was nicht bloß vermutet ist.
    var isQuizzable: Bool { certainty != .guess }

    /// Gleicher Name ein zweites Mal entdeckt: Sicherheit steigt auf die bessere der beiden, fällt nie.
    func merge(certainty new: Certainty) {
        let order: [Certainty] = [.guess, .fairlySure, .sure]
        if (order.firstIndex(of: new) ?? 0) > (order.firstIndex(of: certainty) ?? 0) { confidenceRaw = new.rawValue }
    }
}

// MARK: - Entdecker-Aufgaben (auf dem Gerät, ohne KI geprüft)

struct Mission: Identifiable, Hashable {
    let id: String
    /// Eines dieser Merkmale (oder die Kategorie) reicht.
    let traits: [String]
    let category: FindCategory?
    let symbol: String

    var title: String { T("mission.\(id)") }

    func isMet(by find: Find) -> Bool {
        if let category, find.category == category { return true }
        return !find.traits.isDisjoint(with: traits)
    }

    static let all: [Mission] = [
        Mission(id: "red", traits: ["red"], category: nil, symbol: "circle.fill"),
        Mission(id: "round", traits: ["round"], category: nil, symbol: "circle.circle"),
        Mission(id: "wheels", traits: ["has_wheels"], category: .vehicles, symbol: "bicycle"),
        Mission(id: "alive", traits: ["alive"], category: .animals, symbol: "ladybug.fill"),
        Mission(id: "soft", traits: ["soft"], category: nil, symbol: "cloud.fill"),
        Mission(id: "green", traits: ["green", "grows"], category: .plants, symbol: "leaf.fill"),
        Mission(id: "metal", traits: ["made_of_metal", "shiny"], category: nil, symbol: "wrench.adjustable.fill"),
        Mission(id: "wood", traits: ["made_of_wood"], category: nil, symbol: "tree.fill"),
        Mission(id: "sound", traits: ["makes_sound"], category: nil, symbol: "speaker.wave.2.fill"),
        Mission(id: "tiny", traits: ["tiny"], category: nil, symbol: "magnifyingglass"),
        Mission(id: "stone", traits: ["made_of_stone"], category: .nature, symbol: "mountain.2.fill"),
        Mission(id: "electric", traits: ["uses_electricity"], category: .tech, symbol: "bolt.fill"),
        Mission(id: "yellow", traits: ["yellow"], category: nil, symbol: "sun.max.fill"),
        Mission(id: "flies", traits: ["flies"], category: nil, symbol: "bird.fill")
    ]

    /// Jeden Tag eine andere Aufgabe, für alle gleich vorhersehbar (kein Zufall, kein Druck).
    static func ofTheDay(_ date: Date = .now, calendar: Calendar = .current) -> Mission {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }

    /// Wurde die Aufgabe heute schon erfüllt?
    static func isDone(_ mission: Mission, finds: [Find], on date: Date = .now, calendar: Calendar = .current) -> Bool {
        finds.contains { calendar.isDate($0.date, inSameDayAs: date) && mission.isMet(by: $0) }
    }
}

// MARK: - Quiz aus dem Album (ohne KI)

struct AlbumQuizItem: Identifiable, Hashable {
    let id: String
    let question: String
    let options: [String]
    let correct: Int
    /// Fund, zu dem die Frage gehört (für das Foto).
    let findName: String
}

enum AlbumQuiz {
    /// Mischt gespeicherte KI-Fragen und eigene Bilderrätsel ("Wie heißt das?") aus den Funden.
    /// `seed` macht die Reihenfolge testbar.
    static func build(from finds: [(name: String, quiz: [QuizQuestion])], count: Int = 5, seed: UInt64) -> [AlbumQuizItem] {
        var rng = SeededRandom(seed: seed)
        var items: [AlbumQuizItem] = []
        let names = Array(Set(finds.map(\.name).filter { !$0.isEmpty })).sorted()
        for (index, find) in finds.enumerated() {
            for (qIndex, q) in find.quiz.enumerated() where q.isValid {
                items.append(AlbumQuizItem(id: "q\(index)-\(qIndex)", question: q.question, options: q.options, correct: q.correct, findName: find.name))
            }
            // Bilderrätsel nur, wenn es genug andere Namen gibt.
            let others = names.filter { $0 != find.name }
            if others.count >= 2, !find.name.isEmpty {
                var wrong = others
                wrong.shuffle(using: &rng)
                var options = [find.name] + wrong.prefix(2)
                options.shuffle(using: &rng)
                let correct = options.firstIndex(of: find.name) ?? 0
                items.append(AlbumQuizItem(id: "p\(index)", question: T("quiz.whatIsThis"), options: options, correct: correct, findName: find.name))
            }
        }
        items.shuffle(using: &rng)
        return Array(items.prefix(count))
    }
}

/// Einfacher, vorhersehbarer Zufall (für Tests und gleiche Reihenfolge an einem Tag).
struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - Wochenbericht für Eltern

struct WeekReport: Equatable {
    var finds: Int
    var categories: [FindCategory]
    var quizRate: Double?
    var missionsDone: Int

    static func make(finds: [Find], now: Date = .now, calendar: Calendar = .current) -> WeekReport {
        let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
        let week = finds.filter { $0.date >= start && $0.date <= now }
        let cats = FindCategory.allCases.filter { cat in week.contains { $0.category == cat } }
        let asked = week.reduce(0) { $0 + $1.quizAsked }
        let correct = week.reduce(0) { $0 + $1.quizCorrect }
        var days = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { continue }
            if Mission.isDone(Mission.ofTheDay(day, calendar: calendar), finds: week, on: day, calendar: calendar) { days += 1 }
        }
        return WeekReport(finds: week.count, categories: cats, quizRate: asked > 0 ? Double(correct) / Double(asked) : nil, missionsDone: days)
    }
}

// MARK: - Prüfung der KI-Texte auf dem Gerät (zweite Sicherung neben der KI-Anleitung)

enum ContentGuard {
    /// Wörter, bei denen die ganze Antwort durch eine freundliche Ablehnung ersetzt wird.
    /// Bewusst kurz: Wörter wie "Blut" (Mücke) oder "töten" (Spinne) kommen in Tier-Erklärungen harmlos vor.
    static let blocked: [String] = [
        "sex", "nackt", "naked", "porno", "porn", "drogen", "drugs", "kokain", "cocaine",
        "alkohol", "alcohol", "bier", "beer", "schnaps", "vodka", "wodka", "zigarette", "zigaretten", "cigarette",
        "mord", "murder", "gewehr", "rifle"
    ]
    /// Aussagen, die Sicherheit vortäuschen. Solche Sätze werden entfernt (nie "essbar").
    static let falseSafety: [String] = [
        "essbar", "edible", "kann man essen", "darf man essen", "can eat it", "safe to eat", "safe to touch",
        "ungefährlich", "harmless", "ungiftig", "not poisonous", "nicht giftig"
    ]

    static func contains(_ text: String, any words: [String]) -> Bool {
        let lower = text.lowercased()
        return words.contains { word in
            if word.contains(" ") { return lower.contains(word) }
            return lower.range(of: "\\b\(NSRegularExpression.escapedPattern(for: word))\\b", options: .regularExpression) != nil
        }
    }

    static func apply(_ analysis: FindAnalysis) -> FindAnalysis {
        var a = analysis
        let all = [a.name, a.displayName, a.funFact, a.mission, a.parentTip, a.lookCloser, a.alternative]
            + a.explanation + a.quiz.flatMap { [$0.question] + $0.options }
            + a.followUps.flatMap { [$0.question, $0.answer] } + (a.features ?? [])
        if all.contains(where: { contains($0, any: blocked) }) {
            a.subjectKind = "unsuitable"
            a.name = ""
            a.displayName = ""
            a.refusal = T("guard.refusal")
            a.explanation = []
            a.quiz = []
            a.traits = []
            a.funFact = ""
            a.mission = ""
            a.parentTip = ""
            a.questions = []
            a.features = []
            return a
        }
        a.explanation = a.explanation.filter { !contains($0, any: falseSafety) }
        if contains(a.funFact, any: falseSafety) { a.funFact = "" }
        if contains(a.safetyNote, any: falseSafety) { a.safetyNote = "" }
        a.quiz = a.quiz.filter { q in !([q.question] + q.options).contains { contains($0, any: falseSafety) } }
        a.questions = a.followUps.filter { !contains($0.question, any: falseSafety) && !contains($0.answer, any: falseSafety) }
        return a
    }
}

// MARK: - Monats-Aufgabe (ohne Zeitdruck: was nicht klappt, verfällt still)

struct MonthChallenge: Identifiable, Equatable {
    let id: String
    /// `nil` = verschiedene Album-Seiten zählen.
    let category: FindCategory?
    let target: Int

    var title: String { T("month.\(id)", target) }

    static let all: [MonthChallenge] = [
        MonthChallenge(id: "pages", category: nil, target: 4),
        MonthChallenge(id: "animals", category: .animals, target: 5),
        MonthChallenge(id: "plants", category: .plants, target: 5),
        MonthChallenge(id: "vehicles", category: .vehicles, target: 4),
        MonthChallenge(id: "home", category: .home, target: 5),
        MonthChallenge(id: "nature", category: .nature, target: 4)
    ]

    static func ofTheMonth(_ date: Date = .now, calendar: Calendar = .current) -> MonthChallenge {
        let c = calendar.dateComponents([.year, .month], from: date)
        return all[((c.year ?? 0) * 12 + (c.month ?? 0)) % all.count]
    }

    func progress(finds: [Find], now: Date = .now, calendar: Calendar = .current) -> Int {
        let month = finds.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        if let category { return min(target, month.filter { $0.category == category }.count) }
        return min(target, Set(month.map(\.category)).count)
    }
}
