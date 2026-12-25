import Foundation
import SwiftData
import SwiftUI
import UIKit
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
    /// Sprache, in der der Fuchs geantwortet hat (setzt die App). So liest das iPhone alte Funde mit der richtigen Stimme vor.
    var language: String?

    var textLanguage: String { language ?? AppLang.effective }
    var followUps: [FollowUp] { questions ?? [] }

    enum CodingKeys: String, CodingKey {
        case subjectKind = "subject_kind", name, displayName = "display_name", category, confidence
        case lookCloser = "look_closer", alternative, explanation, funFact = "fun_fact", traits, safety
        case safetyNote = "safety_note", quiz, mission, parentTip = "parent_tip", refusal, questions, features, language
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
        SafetyRules.effective(kind: subjectKind, category: kind, proposed: SafetyLevel(rawValue: safety) ?? .none, traits: Set(traits))
    }

    /// Etwas Lebendiges oder Gewachsenes: Dann gilt immer der feste Schutzsatz der App, nie der Satz der KI.
    var isNature: Bool {
        SafetyRules.isNature(kind: subjectKind, category: kind, traits: Set(traits))
    }

    /// Schutzsatz: fest von der App; bei Dingen (nicht bei Natur) darf die KI einen Satz ergänzen.
    var safetyText: String? {
        SafetyRules.note(for: effectiveSafety, aiNote: isNature ? "" : safetyNote)
    }

    /// Eine kurze Zeile fürs Warnband („Nur anschauen, nicht anfassen“), `nil` bei harmlosen Dingen.
    var safetyLine: String? {
        effectiveSafety == .none ? nil : effectiveSafety.title
    }

    /// Die Familie weiß es besser: neuer Name. Erklärung, Quiz und Fragen galten dem alten Namen und fallen deshalb weg.
    /// Der Schutz bleibt mindestens so streng wie vorher.
    func renamed(to newName: String) -> FindAnalysis {
        var copy = self
        copy.safety = effectiveSafety.rawValue
        copy.safetyNote = ""
        copy.name = newName
        copy.displayName = newName
        copy.confidence = Certainty.guess.rawValue
        copy.explanation = []
        copy.funFact = ""
        copy.quiz = []
        copy.questions = []
        copy.features = []
        copy.mission = ""
        copy.parentTip = ""
        copy.lookCloser = ""
        copy.alternative = ""
        copy.language = AppLang.effective
        return copy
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

    /// Zeile über dem Namen: „Ziemlich sicher ein“. Fehlt der Artikel (oder kennt ihn die Sprache nicht), steht nur die Sicherheit da.
    func lead(name: String, displayName: String) -> String {
        guard let article = Self.article(name: name, displayName: displayName) else { return title }
        switch self {
        case .sure: return T("result.lead.sure", article)
        case .fairlySure: return T("result.lead.fairly_sure", article)
        case .guess: return T("result.lead.guess", article)
        }
    }

    /// „ein Marienkäfer“ und „Marienkäfer“ → „ein“. Nur kurze Wörter mit Leerzeichen, nie „l'“ oder ein Eigenschaftswort.
    static func article(name: String, displayName: String) -> String? {
        let full = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard full.count > name.count, full.lowercased().hasSuffix(" " + name.lowercased()) else { return nil }
        let word = String(full.dropLast(name.count)).trimmingCharacters(in: .whitespaces)
        let known = ["ein", "eine", "einen", "der", "die", "das", "a", "an", "the", "un", "une", "una", "uno", "um", "uma", "een", "le", "la", "les",
                     "el", "il", "lo", "o", "de", "het"]
        return known.contains(word.lowercased()) ? word.lowercased() : nil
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
    /// Umrisse möglicher Funde für die leere Kammer: So sieht auch ein Kind, das nicht liest, was hineingehört.
    var outlines: [String] {
        switch self {
        case .animals: return ["ladybug", "fish", "hare"]
        case .plants: return ["leaf", "tree", "camera.macro"]
        case .vehicles: return ["car.side", "bicycle", "airplane"]
        case .nature: return ["mountain.2", "cloud", "drop"]
        case .home: return ["chair.lounge", "lamp.table", "cup.and.saucer"]
        case .food: return ["carrot", "birthday.cake", "popcorn"]
        case .tech: return ["headphones", "clock", "desktopcomputer"]
        case .buildings: return ["house", "building.2", "building.columns"]
        case .toys: return ["teddybear", "soccerball", "paintpalette"]
        }
    }
    /// Feste Farbe des gezeichneten Stickers.
    var stickerColor: UIColor {
        switch self {
        case .animals: return UIColor(rgb: 0xF0672A)
        case .plants: return UIColor(rgb: 0x2E9E4F)
        case .vehicles: return UIColor(rgb: 0x2F6BFF)
        case .nature: return UIColor(rgb: 0x0E9BB8)
        case .home: return UIColor(rgb: 0xD6337C)
        case .food: return UIColor(rgb: 0xE5352B)
        case .tech: return UIColor(rgb: 0x5B5FE0)
        case .buildings: return UIColor(rgb: 0x8A4FD8)
        case .toys: return UIColor(rgb: 0xF2A100)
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

    /// Eine kurze Zeile für das Warnband.
    var title: String { T("safety.\(rawValue)") }
    var symbol: String {
        switch self {
        case .none: return "checkmark"
        case .askAdult: return "figure.and.child.holdinghands"
        case .dontTouch: return "hand.raised.fill"
        case .dontEat: return "mouth.fill"
        case .keepAway: return "exclamationmark.triangle.fill"
        }
    }
}

/// Feste Sicherheitsregeln, unabhängig von der KI. Bei Natur gilt immer: nur anschauen. Im Zweifel die strengere Stufe.
enum SafetyRules {
    static func effective(kind: String, category: FindCategory, proposed: SafetyLevel, traits: Set<String> = []) -> SafetyLevel {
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
        // Beeren, Nüsse oder Früchte im Freien nennt die KI manchmal „Essen“: draußen Gewachsenes ist nie „alles gut“.
        if traits.contains("grows") || (category == .food && traits.contains("outdoors")) { level = max(level, .dontEat) }
        if traits.contains("alive"), kind != "plant", category != .plants { level = max(level, .dontTouch) }
        return level
    }

    static func isNature(kind: String, category: FindCategory, traits: Set<String> = []) -> Bool {
        ["fungus", "plant", "animal"].contains(kind) || [.plants, .animals].contains(category)
            || traits.contains("grows") || traits.contains("alive")
    }

    /// Der feste Satz der App steht immer da. Ein Satz der KI kommt höchstens dahinter, ersetzt ihn aber nie.
    static func note(for level: SafetyLevel, aiNote: String) -> String? {
        guard level != .none else { return nil }
        let fixed = T("safety.\(level.rawValue).note")
        let extra = aiNote.trimmingCharacters(in: .whitespacesAndNewlines)
        return extra.isEmpty ? fixed : fixed + " " + extra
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
    var word: String { self == .small ? "small" : self == .middle ? "middle" : "big" }
    var title: String { T("age.\(word)") }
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

    static var isGiven: Bool { AIConsent.isGiven(for: AppRecipe.aiService) }
    static var date: Date? { isGiven ? UserDefaults.standard.object(forKey: key) as? Date : nil }

    /// Speichert die Erlaubnis im Kern (über `core`, damit auch dessen Anzeige sofort stimmt).
    @MainActor
    static func give(core: CoreServices?, now: Date = .now) {
        UserDefaults.standard.set(now, forKey: key)
        if let core { core.giveAIConsent() } else { AIConsent.give(for: AppRecipe.aiService) }
    }

    @MainActor
    static func withdraw(core: CoreServices?) {
        UserDefaults.standard.removeObject(forKey: key)
        if let core { core.withdrawAIConsent() } else { AIConsent.withdraw() }
    }
}

// MARK: - Gespeicherter Fund im Bau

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
    /// Wann das Ding zum ersten Mal in den Bau kam (bleibt, auch wenn es wiedergefunden wird).
    var firstDate: Date = Date()
    var timesFound: Int = 1
    /// Der ausgeschnittene Fund (PNG), nur wenn die Eltern Bilder im Bau erlauben.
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
    /// Neue Erklärung zum selben Ding übernehmen (z. B. nach dem zweiten Foto).
    func update(from analysis: FindAnalysis) {
        displayName = analysis.displayName
        categoryRaw = analysis.kind.rawValue
        confidenceRaw = analysis.certainty.rawValue
        traitsRaw = analysis.traits.joined(separator: ",")
        analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Bestimmt den festen Winkel des Stickers.
    var stickerSeed: Int { Int(firstDate.timeIntervalSince1970.rounded()) &+ name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } }
    var category: FindCategory { FindCategory(rawValue: categoryRaw) ?? .home }
    var traits: Set<String> { Set(traitsRaw.split(separator: ",").map(String.init)) }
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

    /// Die Aufgabe für die Startseite (Bildschirmfotos: `-shotMission tiny` zeigt eine bestimmte).
    static func today(_ date: Date = .now) -> Mission {
        ShotArgs.string("shotMission").flatMap { id in all.first { $0.id == id } } ?? ofTheDay(date)
    }

    /// Wurde die Aufgabe heute schon erfüllt?
    static func isDone(_ mission: Mission, finds: [Find], on date: Date = .now, calendar: Calendar = .current) -> Bool {
        finds.contains { calendar.isDate($0.date, inSameDayAs: date) && mission.isMet(by: $0) }
    }
}

// MARK: - Farben im Quiz

/// Farben, die ein Kind ohne Lesen erkennt. Wörter je Sprache stehen in den Texten („rot|rote“).
enum KidColor: String, CaseIterable {
    case red, blue, green, yellow, purple, orange, pink, black, white, brown, gray

    var color: Color { Color(uiColor: UIColor(rgb: rgb)) }

    private var rgb: UInt32 {
        switch self {
        case .red: return 0xE5352B
        case .blue: return 0x2F6BFF
        case .green: return 0x2E9E4F
        case .yellow: return 0xFFCB1F
        case .purple: return 0x8A4FD8
        case .orange: return 0xF58220
        case .pink: return 0xF06BA8
        case .black: return 0x15161C
        case .white: return 0xFFFFFF
        case .brown: return 0x8A5A32
        case .gray: return 0x9AA0AC
        }
    }

    /// Auf hellen Feldern ist ein weißer Haken nicht zu sehen.
    var needsDarkMark: Bool { [.yellow, .white, .gray, .orange].contains(self) }

    /// Farbwort in der Sprache des Inhalts.
    func title(in language: String) -> String { words(in: language).first ?? rawValue }

    private func words(in language: String) -> [String] {
        BundleCache.shared.bundle(for: language).localizedString(forKey: "color.\(rawValue)", value: nil, table: nil)
            .split(separator: "|").map(String.init)
    }

    /// Farbe zu einem Antwortwort („Rot“ → red), sonst `nil`.
    static func match(_ word: String, language: String) -> KidColor? {
        let clean = word.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters)).lowercased()
        return allCases.first { $0.words(in: language).contains { $0.lowercased() == clean } }
    }

    /// Alle Antworten sind Farben: Dann zeigt das Quiz Farbfelder statt Wörter.
    static func all(_ options: [String], language: String) -> [KidColor]? {
        let found = options.compactMap { match($0, language: language) }
        return found.count == options.count && !found.isEmpty ? found : nil
    }
}

// MARK: - Quiz aus dem eigenen Bau (ohne KI)

struct AlbumQuizItem: Identifiable, Hashable {
    enum Kind: Hashable { case knowledge, name, color }
    let id: String
    let kind: Kind
    let question: String
    let options: [String]
    let correct: Int
    /// Fund, zu dem die Frage gehört (für das Bild).
    let findName: String
    /// Sprache von Frage und Antworten (fürs Vorlesen).
    let language: String
}

/// Was das Quiz von einem Fund braucht.
struct QuizSource {
    var name: String
    var quiz: [QuizQuestion] = []
    /// Ohne Bild wäre „Wie heißt das?“ nicht lösbar.
    var hasPicture = true
    var traits: Set<String> = []
    var language: String = AppLang.effective
    var category: FindCategory?
}

enum AlbumQuiz {
    /// Kurzform ohne Merkmale: nur Wissensfragen und „Wie heißt das?“.
    static func build(from finds: [(name: String, quiz: [QuizQuestion])], count: Int = 5, seed: UInt64) -> [AlbumQuizItem] {
        build(from: finds.map { QuizSource(name: $0.name, quiz: $0.quiz) }, count: count, seed: seed)
    }

    /// Mischt gespeicherte KI-Fragen mit eigenen Bilderrätseln: „Wie heißt das?“ und „Welche Farbe siehst du?“.
    /// `seed` macht die Reihenfolge testbar.
    static func build(from finds: [QuizSource], count: Int = 5, seed: UInt64) -> [AlbumQuizItem] {
        var rng = SeededRandom(seed: seed)
        var items: [AlbumQuizItem] = []
        let names = Array(Set(finds.map(\.name).filter { !$0.isEmpty })).sorted()
        for (index, find) in finds.enumerated() {
            for (qIndex, q) in find.quiz.enumerated() where q.isValid {
                items.append(AlbumQuizItem(id: "q\(index)-\(qIndex)", kind: .knowledge, question: q.question, options: q.options,
                                           correct: q.correct, findName: find.name, language: find.language))
            }
            guard find.hasPicture else { continue }
            let others = names.filter { $0 != find.name }
            if others.count >= 2, !find.name.isEmpty {
                var wrong = others
                wrong.shuffle(using: &rng)
                // Erst Verwandtes aus derselben Kammer: Eine Taschenuhr neben einem Fisch wäre zu leicht.
                let near = Set(finds.filter { $0.category != nil && $0.category == find.category }.map(\.name))
                wrong = wrong.filter { near.contains($0) } + wrong.filter { !near.contains($0) }
                var options = [find.name] + wrong.prefix(2)
                options.shuffle(using: &rng)
                let correct = options.firstIndex(of: find.name) ?? 0
                items.append(AlbumQuizItem(id: "p\(index)", kind: .name, question: T("quiz.whatIsThis"), options: options,
                                           correct: correct, findName: find.name, language: AppLang.effective))
            }
            if let item = colorItem(for: find, id: "c\(index)", rng: &rng) { items.append(item) }
        }
        items.shuffle(using: &rng)
        #if DEBUG
        // Bildschirmfotos: `-shotQuiz color` beginnt mit dieser Art Frage.
        if let first = ShotArgs.string("shotQuiz") { items.sort { "\($0.kind)" == first && "\($1.kind)" != first } }
        #endif
        return Array(items.prefix(count))
    }

    /// Farbfrage, nur wenn der Fund genau eine der vier erkannten Farben hat (sonst wären zwei Antworten richtig).
    private static func colorItem(for find: QuizSource, id: String, rng: inout SeededRandom) -> AlbumQuizItem? {
        let visible = [KidColor.red, .yellow, .green, .blue].filter { find.traits.contains($0.rawValue) }
        guard visible.count == 1, let right = visible.first else { return nil }
        // Nah verwandte Farben nie nebeneinander: Rot und Orange könnte auch ein Erwachsener verwechseln.
        var wrong = [KidColor.blue, .red, .purple, .green, .yellow].filter { $0 != right && !(right == .blue && $0 == .purple) }
        wrong.shuffle(using: &rng)
        var options = [right] + wrong.prefix(2)
        options.shuffle(using: &rng)
        let language = AppLang.effective
        return AlbumQuizItem(id: id, kind: .color, question: T("quiz.color"), options: options.map { $0.title(in: language) },
                             correct: options.firstIndex(of: right) ?? 0, findName: find.name, language: language)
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

    /// - Parameter quiz: Antworten je Tag (`QuizLog.load()`), damit wirklich die Woche zählt und nicht der Fund.
    static func make(finds: [Find], quiz: [String: QuizLog.Day]? = nil, missions: Set<String> = [], now: Date = .now,
                     calendar: Calendar = .current) -> WeekReport {
        let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
        let week = finds.filter { $0.date >= start && $0.date <= now }
        let cats = FindCategory.allCases.filter { cat in week.contains { $0.category == cat } }
        // Ohne Tages-Protokoll (Funde aus einer älteren Fassung) zählen die Antworten am Fund.
        var asked = quiz == nil ? week.reduce(0) { $0 + $1.quizAsked } : 0
        var correct = quiz == nil ? week.reduce(0) { $0 + $1.quizCorrect } : 0
        var days = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { continue }
            if let log = quiz?[DailyAllowance.dayStamp(day, calendar: calendar)] {
                asked += log.asked
                correct += log.correct
            }
            let logged = missions.contains(DailyAllowance.dayStamp(day, calendar: calendar))
            if logged || Mission.isDone(Mission.ofTheDay(day, calendar: calendar), finds: week, on: day, calendar: calendar) { days += 1 }
        }
        return WeekReport(finds: week.count, categories: cats, quizRate: asked > 0 ? Double(correct) / Double(asked) : nil, missionsDone: days)
    }
}

/// Quiz-Antworten je Tag, nur auf dem iPhone, höchstens 30 Tage.
enum QuizLog {
    struct Day: Codable, Equatable {
        var asked = 0
        var correct = 0
    }

    private static let key = "kids.quizLog"

    static func load(defaults: UserDefaults = .standard) -> [String: Day] {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([String: Day].self, from: $0) } ?? [:]
    }

    static func record(right: Bool, now: Date = .now, defaults: UserDefaults = .standard) {
        var log = load(defaults: defaults)
        var day = log[DailyAllowance.dayStamp(now)] ?? Day()
        day.asked += 1
        if right { day.correct += 1 }
        log[DailyAllowance.dayStamp(now)] = day
        // Auch spätere Tage behalten, falls die Uhr des iPhones einmal zurückgestellt wurde.
        let keep = Set((-30..<30).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }.map { DailyAllowance.dayStamp($0) })
        log = log.filter { keep.contains($0.key) }
        if let data = try? JSONEncoder().encode(log) { defaults.set(data, forKey: key) }
    }

    static func clear(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }
}

/// Tage, an denen die Aufgabe des Tages geschafft wurde, nur auf dem iPhone, höchstens 30 Tage.
enum MissionLog {
    private static let key = "kids.missionLog"

    static func load(defaults: UserDefaults = .standard) -> Set<String> { Set(defaults.stringArray(forKey: key) ?? []) }

    static func record(now: Date = .now, defaults: UserDefaults = .standard) {
        let keep = Set((-30..<30).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }.map { DailyAllowance.dayStamp($0) })
        let days = load(defaults: defaults).union([DailyAllowance.dayStamp(now)]).intersection(keep)
        defaults.set(days.sorted(), forKey: key)
    }

    static func clear(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }
}

// MARK: - Prüfung der KI-Texte auf dem Gerät (zweite Sicherung neben der KI-Anleitung)

enum ContentGuard {
    /// Wörter je Sprache, bei denen die ganze Antwort durch eine freundliche Ablehnung ersetzt wird. Je Sprache getrennt,
    /// weil dasselbe Wort harmlos sein kann (niederländisch „beer“ = Bär). Bewusst kurz: „Blut“ (Mücke) oder „töten“
    /// (Spinne) kommen in Tier-Erklärungen harmlos vor.
    static let blockedWords: [String: [String]] = [
        "de": ["sex", "nackt", "porno", "droge", "drogen", "kokain", "alkohol", "bier", "bierflasche", "schnaps", "wodka",
               "zigarette", "zigaretten", "mord", "gewehr", "pistole"],
        "en": ["sex", "nude", "porn", "drugs", "cocaine", "alcohol", "beer", "vodka", "whisky", "cigarette", "cigarettes", "rifle", "handgun"],
        "fr": ["sexe", "porno", "drogue", "drogues", "cocaïne", "alcool", "bière", "vodka", "cigarette", "cigarettes", "meurtre", "fusil", "pistolet"],
        "es": ["sexo", "porno", "droga", "drogas", "cocaína", "alcohol", "cerveza", "vodka", "cigarrillo", "cigarrillos", "asesinato", "rifle", "pistola"],
        "it": ["sesso", "porno", "droga", "droghe", "cocaina", "alcol", "birra", "vodka", "sigaretta", "sigarette", "omicidio", "fucile", "pistola"],
        "pt": ["sexo", "porno", "pornografia", "droga", "drogas", "cocaína", "álcool", "cerveja", "vodca", "cigarro", "cigarros", "assassinato", "espingarda", "pistola"],
        "nl": ["seks", "porno", "drugs", "cocaïne", "alcohol", "bier", "wodka", "sigaret", "sigaretten", "moord", "geweer", "pistool"],
        "pl": ["seks", "porno", "narkotyki", "narkotyk", "kokaina", "alkohol", "alkoholu", "piwo", "piwa", "wódka", "wódki", "papieros",
               "papierosy", "papierosów", "morderstwo", "karabin", "pistolet"]
    ]
    /// Aussagen, die Sicherheit vortäuschen. Solche Sätze werden entfernt (nie „essbar“).
    static let falseSafetyWords: [String: [String]] = [
        "de": ["essbar", "essbare", "essbaren", "kann man essen", "darf man essen", "ungefährlich", "harmlos", "ungiftig", "nicht giftig", "darfst du anfassen", "kannst du anfassen"],
        "en": ["edible", "can eat it", "can be eaten", "safe to eat", "safe to touch", "harmless", "not poisonous", "non-toxic", "not dangerous"],
        "fr": ["comestible", "comestibles", "peut se manger", "peut le manger", "peut la manger", "inoffensif", "inoffensive", "sans danger", "pas dangereux", "pas toxique", "non toxique"],
        "es": ["comestible", "comestibles", "se puede comer", "se pueden comer", "inofensivo", "inofensiva", "no es peligroso", "no es peligrosa", "no es venenoso", "no es venenosa"],
        "it": ["commestibile", "commestibili", "si può mangiare", "si possono mangiare", "innocuo", "innocua", "non è pericoloso", "non è pericolosa", "non è velenoso", "non è velenosa"],
        "pt": ["comestível", "comestíveis", "pode-se comer", "pode comer", "podes comer", "inofensivo", "inofensiva", "não é perigoso", "não é perigosa", "não é venenoso", "não é venenosa"],
        "nl": ["eetbaar", "eetbare", "kun je eten", "mag je eten", "ongevaarlijk", "onschadelijk", "niet gevaarlijk", "niet giftig"],
        "pl": ["jadalny", "jadalna", "jadalne", "można zjeść", "można jeść", "niegroźny", "niegroźna", "niegroźne", "nieszkodliwy", "nieszkodliwa",
               "niejadowity", "nietrujący", "nietrująca", "nie jest trujący", "nie jest trująca", "nie jest groźny", "nie jest groźna"]
    ]

    /// Die deutsche Liste (für Tests).
    static var blocked: [String] { blockedList(for: "de") }
    static func blockedList(for language: String) -> [String] { blockedWords[language] ?? blockedWords["en"] ?? [] }
    static func falseSafetyList(for language: String) -> [String] { falseSafetyWords[language] ?? falseSafetyWords["en"] ?? [] }

    static func contains(_ text: String, any words: [String]) -> Bool {
        let lower = text.lowercased()
        return words.contains { word in
            if word.contains(" ") { return lower.contains(word) }
            return lower.range(of: "\\b\(NSRegularExpression.escapedPattern(for: word))\\b", options: .regularExpression) != nil
        }
    }

    static func apply(_ analysis: FindAnalysis) -> FindAnalysis {
        var a = analysis
        let language = analysis.textLanguage
        let blockedHere = blockedList(for: language)
        let falseHere = falseSafetyList(for: language)
        let all = [a.name, a.displayName, a.funFact, a.mission, a.parentTip, a.lookCloser, a.alternative, a.safetyNote]
            + a.explanation + a.quiz.flatMap { [$0.question] + $0.options }
            + a.followUps.flatMap { [$0.question, $0.answer] } + (a.features ?? [])
        if all.contains(where: { contains($0, any: blockedHere) }) {
            a = a.renamed(to: "")
            a.subjectKind = "unsuitable"
            a.traits = []
            a.refusal = T("guard.refusal")
            return a
        }
        func lies(_ text: String) -> Bool { contains(text, any: falseHere) }
        a.explanation = a.explanation.filter { !lies($0) }
        a.features = (a.features ?? []).filter { !lies($0) }
        if lies(a.funFact) { a.funFact = "" }
        if lies(a.safetyNote) { a.safetyNote = "" }
        if lies(a.mission) { a.mission = "" }
        if lies(a.parentTip) { a.parentTip = "" }
        a.quiz = a.quiz.filter { q in !([q.question] + q.options).contains(where: lies) }
        a.questions = a.followUps.filter { !lies($0.question) && !lies($0.answer) }
        return a
    }
}

// MARK: - Monats-Aufgabe (ohne Zeitdruck: was nicht klappt, verfällt still)

struct MonthChallenge: Identifiable, Equatable {
    let id: String
    /// `nil` = verschiedene Themen zählen.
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
