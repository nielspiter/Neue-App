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

    /// Nur Fragen mit 2 bis 4 verschiedenen Antworten, von denen genau eine stimmt: „Käfer“ neben „Marienkäfer“ zählt nicht.
    var isValid: Bool {
        !question.trimmingCharacters(in: .whitespaces).isEmpty
            && (2...4).contains(options.count)
            && options.indices.contains(correct)
            && options.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            && Set(options.map(WordPattern.plain)).count == options.count
            && !options.indices.contains { $0 != correct && NameOverlap.isSame(options[$0], options[correct]) }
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
    /// Oberbegriff („Käfer“ zu „Marienkäfer“), damit das Quiz nie beide anbietet. Optional, ältere Antworten haben ihn nicht.
    var group: String?
    /// Woher der Name kommt, wenn nicht vom Fuchs (setzt die App).
    var origin: NameOrigin?
    /// Kennung im Fuchs-Lexikon, von der KI ausgewählt. Optional: Ältere Funde und ein älterer Dienst haben sie nicht.
    var lexiconId: String?

    enum NameOrigin: String, Codable {
        /// Die Familie hat den Namen eingetippt.
        case family
        /// Das Merkmal passte nicht: Was es ist, weiß niemand.
        case unknown
    }

    var textLanguage: String { language ?? AppLang.effective }
    var followUps: [FollowUp] { questions ?? [] }

    enum CodingKeys: String, CodingKey {
        case subjectKind = "subject_kind", name, displayName = "display_name", category, confidence
        case lookCloser = "look_closer", alternative, explanation, funFact = "fun_fact", traits, safety
        case safetyNote = "safety_note", quiz, mission, parentTip = "parent_tip", refusal, questions, features, language, group, origin, lexiconId = "lexicon_id"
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

    /// Nur geraten und von niemandem bestätigt: Dann steht „Ich bin nicht sicher“ statt eines Namens da.
    /// Unter einem Warnschild bleibt der Name stehen, damit die Familie weiß, wovor gewarnt wird.
    func hidesName(confirmed: Bool) -> Bool {
        certainty == .guess && origin == nil && !confirmed && !effectiveSafety.isAlarm
    }

    /// Zeile über dem Namen: wie gut der Name erkannt ist. Neben einem Warnschild fehlt sie, sobald sie „sicher“ sagen würde:
    /// Ein Kind läse das als „ungefährlich“. „Nur geraten“ bleibt auch dort stehen.
    func nameLead(confirmed: Bool) -> String? {
        if hidesName(confirmed: confirmed) { return certainty.title }
        if effectiveSafety.isAlarm, certainty != .guess { return nil }
        return certainty.lead(name: name, displayName: displayName)
    }

    /// Sicherheitsstufe der App. Ohne Hinweis bleibt nur, was sicher harmlos ist (`isSurelyHarmless`). Alles andere heißt mindestens
    /// „Erst einen Erwachsenen fragen“; Regeln und Warnliste verschärfen das bei erkannter Gefahr.
    var effectiveSafety: SafetyLevel {
        if isSurelyHarmless { return .none }
        return max(knownDanger, isNature ? .dontTouch : .askFirst)
    }

    /// Nur wenn alles zusammenkommt: Der ganze Name steht auf der kurzen Liste, die KI ist sicher, meldet keine Gefahr, und weder
    /// Merkmale noch Warnliste sprechen dagegen.
    var isSurelyHarmless: Bool {
        guard certainty == .sure, origin == nil, safety == SafetyLevel.none.rawValue, !isNature,
              ["thing", "toy_art", "building", "sky"].contains(subjectKind), ![.food, .vehicles].contains(kind),
              Set(traits).isDisjoint(with: ["tiny", "uses_electricity", "edible_food", "lives_in_water", "has_wheels"]),
              let rule = HarmlessThings.rule(for: name, language: textLanguage), isPlainDisplayName,
              !rule.indoorsOnly || (traits.contains("indoors") && !traits.contains("outdoors")), rule.allowsMetal || !traits.contains("made_of_metal") else { return false }
        return knownDanger == .none && !HazardWords.mentionsDanger(features ?? [], language: textLanguage)
            && !HazardWords.looksSuspicious(features ?? [], allowsMetal: rule.allowsMetal, language: textLanguage)
    }

    /// „ein roter Ball“ sagt nicht mehr als „Ball“, „ein Ball mit Nägeln“ schon.
    private var isPlainDisplayName: Bool {
        let full = WordPattern.plain(displayName)
        if full.isEmpty || full == WordPattern.plain(name) || HarmlessThings.contains(displayName, language: textLanguage) { return true }
        let words = full.split(separator: " ")
        guard let first = words.first, Certainty.articles.contains(String(first)) else { return false }
        return HarmlessThings.contains(words.dropFirst().joined(separator: " "), language: textLanguage)
    }

    /// Was feste Regeln, KI und Warnliste zusammen an Gefahr kennen (die KI kann nur verschärfen, nie lockern).
    /// Auch die zweite Vermutung zählt: Könnte es ein Fliegenpilz sein, gilt die Warnung schon.
    private var knownDanger: SafetyLevel {
        let rules = SafetyRules.effective(kind: subjectKind, category: kind, proposed: SafetyLevel(rawValue: safety) ?? .askFirst,
                                          traits: Set(traits), certainty: certainty)
        let words = HazardWords.level(names: [name, displayName, alternative], marks: features ?? [],
                                      isToy: subjectKind == "toy_art" || kind == .toys, kind: origin == nil ? subjectKind : nil, language: textLanguage)
        return max(rules, words)
    }

    /// Etwas Lebendiges oder Gewachsenes: Dann gilt immer der feste Schutzsatz der App, nie der Satz der KI.
    var isNature: Bool {
        SafetyRules.isNature(kind: subjectKind, category: kind, traits: Set(traits))
    }

    /// Schutzsatz: immer fest von der App, nie von der KI.
    var safetyText: String? { SafetyRules.note(for: spokenSafety, aiNote: "") }

    /// Schild für Pilze und Giftpflanzen: „nicht anfassen, nicht essen“ statt „nur mit einem Erwachsenen“, denn die fasst niemand an.
    private var spokenSafety: SafetyLevel { effectiveSafety == .askAdult && isNature ? .dontEat : effectiveSafety }

    /// Eine kurze Zeile fürs Warnband („Nur anschauen, nicht anfassen“), `nil` bei harmlosen Dingen.
    var safetyLine: String? {
        effectiveSafety == .none ? nil : spokenSafety.title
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
        copy.group = nil
        copy.lexiconId = nil
        copy.origin = .family
        return copy
    }

    /// Gleicher Name = gleiches Ding? Nur, wenn der Name sicher genug ist. Zwei „Käfer“ sind nicht dasselbe Tier, derselbe Ball oder
    /// Stuhl zu Hause aber schon: Allgemeine Namen zählen nur bei Dingen und Spielzeug, und nie Wörter wie „Gegenstand“.
    var isSameThingByName: Bool {
        guard origin != .unknown, origin == .family || certainty != .guess else { return false }
        guard HazardWords.isGeneral(name, language: textLanguage) else { return true }
        return !isNature && ["thing", "toy_art"].contains(subjectKind) && [.home, .toys, .tech].contains(kind)
            && !HazardWords.isVague(name, language: textLanguage)
    }

    /// Der rote Ball ist nicht der blaue Ball.
    static func sameColors(_ a: Set<String>, _ b: Set<String>) -> Bool {
        let colors: Set<String> = ["red", "yellow", "green", "blue"]
        let x = a.intersection(colors), y = b.intersection(colors)
        return x.isEmpty || y.isEmpty || !x.isDisjoint(with: y)
    }

    /// Das Merkmal passte nicht: Der erste Name und alles, was dazu gehörte, fällt weg. Kammer, Farbe und Schutz bleiben.
    var asUnknown: FindAnalysis {
        var copy = renamed(to: T("find.unknown"))
        copy.origin = .unknown
        return copy
    }

    /// Die Fassung, die die App zeigt, vorliest, druckt und speichert, für die Altersstufe dieser Familie.
    var cleaned: FindAnalysis { cleaned(for: .current) }

    /// Kein Satz darin kommt von der KI: Erklärung, „Wusstest du?“, Merkmal, Rätsel und Nachfragen stehen im Fuchs-Lexikon oder in
    /// `FindFacts`. Zweimal anwenden ändert nichts mehr.
    func cleaned(for age: AgeBand) -> FindAnalysis {
        var copy = tidied
        guard copy.isUsable else { return copy }
        // Vor dem Ersetzen gemessen: Eine Gefahr, die nur in den Merkmalen der KI stand, bleibt.
        let level = max(effectiveSafety, copy.effectiveSafety)
        copy.safety = level.rawValue
        copy.safetyNote = ""
        // Name und zweite Vermutung sind auch KI-Text: kurz, ohne Satz.
        if !Self.isShortName(copy.name) {
            copy.name = FindFacts.unknownName(in: copy.textLanguage)
            copy.confidence = Certainty.guess.rawValue
            copy.group = nil
            copy.lexiconId = nil
        }
        if level != .none, Certainty.article(name: copy.name, displayName: copy.displayName) == nil { copy.displayName = copy.name }
        if !Self.isShortName(copy.alternative) { copy.alternative = "" }
        copy.group = copy.group.flatMap { Self.isShortName($0) ? $0 : nil }
        let hit = Lexicon.hit(for: copy).flatMap { level.isAlarm ? Lexicon.underShield($0, for: copy, level: level) : $0 }
        // Unter dem Schild gibt es nichts zu raten und nichts, was näher heranlockt.
        let asks = hit?.canAsk == true && !level.isAlarm
        copy.features = asks ? [hit?.entry.feature].compactMap { $0 } : []
        copy.quiz = asks ? [hit?.entry.quiz].compactMap { $0 } : []
        copy.questions = asks ? hit?.entry.followUps ?? [] : []
        copy.explanation = hit?.entry.explanation(for: age) ?? FindFacts.explanation(for: copy)
        copy.funFact = hit?.entry.funFact(for: age) ?? FindFacts.funFact(for: copy)
        copy.parentTip = FindFacts.parentTip(for: copy)
        // Pilze und Pflanzen nennt der Fuchs nie auf Verdacht, und ohne Namen gibt es nichts zu bestätigen.
        let isGrown: Bool = [.fungus, .plant].contains(FindFacts.group(for: copy))
        let isUnnamed: Bool = copy.name == FindFacts.unknownName(in: copy.textLanguage)
        let isNamed: Bool = copy.certainty == .guess && !level.isAlarm && !isGrown && !isUnnamed
        copy.lookCloser = copy.origin == nil && copy.certainty != .sure ? FindFacts.question(for: copy, isNamed: isNamed) : ""
        return copy
    }

    private static func isShortName(_ text: String) -> Bool {
        text.count <= 50 && !text.hasSuffix(".") && !text.contains(where: { "!?:;".contains($0) }) && text.split(separator: " ").count <= 6
    }

    /// Für den Bau: wie `cleaned`. Was heute abgelehnt würde, aber schon im Bau liegt, wird zum unbekannten Fund.
    var forDen: FindAnalysis {
        let clean = cleaned
        return clean.isUsable ? clean : asUnknown.cleaned
    }

    /// Freie Texte aufgeräumt und gefiltert: höchstens drei gültige Quizfragen, keine Leerzeilen, Unsicherheit bei Pilzen nie „sicher“.
    var tidied: FindAnalysis {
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
        if copy.certainty == .sure {
            copy.lookCloser = ""
            copy.alternative = ""
        }
        // Rätsel zu etwas nur Geratenem würden die Vermutung zur Tatsache machen.
        if copy.certainty == .guess { copy.quiz = [] }
        // Aufgaben kommen nur aus der festen Liste der App (`FindTask`).
        copy.mission = ""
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

    /// Zeile über dem Namen: „Ziemlich sicher erkannt: ein“. Fehlt der Artikel (oder kennt ihn die Sprache nicht), steht nur die Sicherheit da.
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
        return articles.contains(word.lowercased()) ? word.lowercased() : nil
    }

    static let articles: Set<String> = ["ein", "eine", "einen", "der", "die", "das", "a", "an", "the", "un", "une", "una", "uno", "um", "uma", "een",
                                        "le", "la", "les", "el", "il", "lo", "o", "de", "het"]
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
    /// `askFirst` vergibt nur die App: für Geratenes und Unbekanntes.
    case none, askAdult = "ask_adult", dontTouch = "dont_touch", dontEat = "dont_eat", askFirst = "ask_first", keepAway = "keep_away"

    private var rank: Int {
        switch self {
        case .none: return 0
        case .dontTouch: return 1
        // Strenger als „nicht anfassen“, denn der Satz sagt beides: „nicht anfassen, nicht essen“.
        case .dontEat: return 2
        case .askFirst: return 3
        // Ab hier ist eine Gefahr erkannt, nicht nur nichts bekannt.
        case .askAdult: return 4
        case .keepAway: return 5
        }
    }
    static func < (a: SafetyLevel, b: SafetyLevel) -> Bool { a.rank < b.rank }

    /// Erkannte Gefahr sieht deutlich anders aus als der freundliche Hinweis, der bei fast jedem Fund steht.
    var isAlarm: Bool { self >= .askAdult }

    /// Eine kurze Zeile für das Warnband.
    var title: String { T("safety.\(rawValue)") }
    var symbol: String {
        switch self {
        case .none: return "checkmark"
        // Freundlich: Kind und Erwachsener fragen zusammen.
        case .dontTouch, .dontEat, .askFirst: return "figure.and.child.holdinghands"
        case .askAdult: return "hand.raised.fill"
        case .keepAway: return "exclamationmark.triangle.fill"
        }
    }
}

/// Feste Sicherheitsregeln, unabhängig von der KI. Bei Natur gilt immer: nur anschauen. Im Zweifel die strengere Stufe.
enum SafetyRules {
    static func effective(kind: String, category: FindCategory, proposed: SafetyLevel, traits: Set<String> = [],
                          certainty: Certainty = .sure) -> SafetyLevel {
        var level = proposed
        if isNature(kind: kind, category: category, traits: traits) {
            // Der feste Satz bei Tieren und Pflanzen sagt schon „nicht anfassen“ und „Erwachsene fragen“. Pilze und die giftigsten
            // Pflanzen hebt die App selbst (unten und `WorstFinds`).
            if level == .askAdult { level = .dontTouch }
        } else if level == .dontTouch || level == .dontEat {
            // Bei einem Ding meint die KI damit eine Gefahr: Klinge, Seife.
            level = .askAdult
        }
        let isAnimal = kind == "animal" || category == .animals
        // Geraten heißt unbekannt: erst fragen, nicht anfassen, nicht essen.
        if certainty == .guess { level = max(level, .askFirst) }
        // Essen, das der Fuchs nicht sicher erkennt, könnte auch etwas anderes sein.
        if kind == "food" || category == .food || traits.contains("edible_food"), certainty != .sure { level = max(level, .askFirst) }
        switch kind {
        case "fungus":
            // Jeder Pilz bekommt das Schild, auch der, den die KI für essbar hält.
            level = max(level, .askAdult)
        case "plant":
            level = max(level, .dontEat)
        case "animal":
            level = max(level, .dontTouch)
        case "vehicle":
            level = max(level, .askFirst)
        default:
            break
        }
        if category == .plants { level = max(level, .dontEat) }
        if isAnimal { level = max(level, .dontTouch) }
        // Beeren, Nüsse oder Früchte im Freien nennt die KI manchmal „Essen“: draußen Gewachsenes ist nie „alles gut“.
        if !isAnimal, traits.contains("grows") || (category == .food && traits.contains("outdoors")) { level = max(level, .dontEat) }
        if traits.contains("alive") { level = max(level, .dontTouch) }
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

    /// Die Altersstufe, die die Eltern gewählt haben (Bildschirmfotos: `-shotAge 3-5`).
    static var current: AgeBand {
        ShotArgs.string("shotAge").flatMap(AgeBand.init) ?? FamilyProfile(answers: OnboardingStore.load()).ageBand
    }
    var symbol: String {
        switch self {
        case .small: return "teddybear"
        case .middle: return "backpack"
        case .big: return "binoculars"
        }
    }
}

enum Interest: String, CaseIterable, Identifiable {
    case animals, plants, vehicles, sky, rocks, tech, food, buildings
    var id: String { rawValue }
    var title: String { T("interest.\(rawValue)") }
    /// Kammer im Bau zum Thema: Dazu fragt das Quiz zuerst.
    var category: FindCategory {
        switch self {
        case .animals: return .animals
        case .plants: return .plants
        case .vehicles: return .vehicles
        case .sky, .rocks: return .nature
        case .tech: return .tech
        case .food: return .food
        case .buildings: return .buildings
        }
    }
    var symbol: String {
        switch self {
        case .animals: return "tortoise"
        case .plants: return "camera.macro"
        case .vehicles: return "truck.box"
        case .sky: return "cloud.sun"
        case .rocks: return "diamond"
        case .tech: return "lightbulb"
        case .food: return "fork.knife"
        case .buildings: return "building.2"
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

    /// Angaben für die KI: nur, dass die App eigene Texte hat. Alter und Lieblingsthemen bleiben auf dem iPhone.
    var context: [String: String] { ["lexicon": "1"] }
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
        confidenceRaw = analysis.origin?.rawValue ?? analysis.certainty.rawValue
        traitsRaw = analysis.traits.joined(separator: ",")
        analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    /// Immer nach den Regeln von heute, auch bei alten Einträgen: Ansicht, Vorlesen, Quiz und Buch nehmen alle diesen Weg.
    var analysis: FindAnalysis? {
        guard let data = analysisData else { return nil }
        // Die Texte hängen am Alter: Ändern die Eltern es, erzählt der Fuchs anders.
        let key = "\(AgeBand.current.rawValue)-\(data.hashValue)-\(data.count)" as NSString
        if let known = Self.read.object(forKey: key), known.data == data { return known.value }
        guard let value = (try? JSONDecoder().decode(FindAnalysis.self, from: data))?.forDen else { return nil }
        Self.read.setObject(ReadAnalysis(value, data: data), forKey: key)
        return value
    }

    private final class ReadAnalysis {
        let value: FindAnalysis
        let data: Data
        init(_ value: FindAnalysis, data: Data) {
            self.value = value
            self.data = data
        }
    }
    /// Entdecker-Buch und Quiz lesen alle Funde auf einmal.
    private static let read = NSCache<NSString, ReadAnalysis>()

    /// Schreibt alte Einträge einmal nach den heutigen Regeln um, auch den Namen.
    func applyRules() {
        guard let today = analysis else { return }
        name = today.name
        update(from: today)
    }

    /// Neue Erklärung zum selben Ding übernehmen (z. B. nach dem zweiten Foto).
    func update(from analysis: FindAnalysis) {
        displayName = analysis.displayName
        categoryRaw = analysis.kind.rawValue
        confidenceRaw = analysis.origin?.rawValue ?? analysis.certainty.rawValue
        traitsRaw = analysis.traits.joined(separator: ",")
        analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Nur geraten oder ganz unbekannt: Das bleibt es auch im Bau.
    var isGuess: Bool { confidenceRaw == Certainty.guess.rawValue || isUnknown }
    var isUnknown: Bool { confidenceRaw == FindAnalysis.NameOrigin.unknown.rawValue }
    /// Name, wie er überall im Bau steht: „Vielleicht: Käfer“, wenn der Fuchs nur geraten hat.
    var shownName: String { isGuess && !isUnknown ? T("find.maybe", name) : name }

    /// Eine Zeile Ehrlichkeit unter jedem Fund im Bau.
    var certaintyText: String {
        switch confidenceRaw {
        case FindAnalysis.NameOrigin.family.rawValue: return T("detail.byFamily")
        case FindAnalysis.NameOrigin.unknown.rawValue: return T("detail.unknown")
        default:
            let certainty = Certainty(rawValue: confidenceRaw) ?? .guess
            // Neben einem Warnschild steht nirgends „sicher“ (siehe `FindAnalysis.nameLead`).
            if certainty != .guess, let analysis, analysis.effectiveSafety.isAlarm { return T("result.ai") }
            return certainty.title + ". " + T("result.ai")
        }
    }

    /// Die Familie weiß es besser, auch noch Tage später.
    func rename(to newName: String) {
        guard let old = analysis else {
            name = newName
            confidenceRaw = FindAnalysis.NameOrigin.family.rawValue
            return
        }
        name = newName
        update(from: old.renamed(to: newName))
    }

    /// Bestimmt den festen Winkel des Stickers.
    var stickerSeed: Int { Int(firstDate.timeIntervalSince1970.rounded()) &+ name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } }
    var category: FindCategory { FindCategory(rawValue: categoryRaw) ?? .home }
    var traits: Set<String> { Set(traitsRaw.split(separator: ",").map(String.init)) }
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
    /// Stelle des Funds in der Liste, aus der das Quiz entstand (zwei Funde dürfen gleich heißen).
    var findIndex = 0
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
    var group: String?
    /// Nur geraten oder unbekannt: Nach dem Namen wird nie gefragt, und er steht auch nicht zur Wahl.
    var isGuess = false
}

/// Passen zwei Namen auf dasselbe Ding?
enum NameOverlap {
    /// Gleich, oder der eine steckt als letztes Wort im anderen („Käfer“ in „Marienkäfer“, „chien“ in „chien de berger“).
    static func isSame(_ a: String, _ b: String) -> Bool {
        let x = WordPattern.plain(a), y = WordPattern.plain(b)
        if x == y { return true }
        let (short, long) = x.count <= y.count ? (x, y) : (y, x)
        let words = long.split(separator: " ")
        let parts = short.split(separator: " ")
        return short.count >= 3 && !parts.isEmpty && parts.allSatisfy { part in words.contains { $0.hasSuffix(part) } }
    }

    /// Darf `other` als falsche Antwort neben `right` stehen?
    static func excludes(_ other: QuizSource, from right: QuizSource) -> Bool {
        if isSame(other.name, right.name) { return true }
        if let group = right.group, !group.isEmpty, isSame(group, other.name) { return true }
        if let group = other.group, !group.isEmpty, isSame(group, right.name) { return true }
        // Kennt die App den Oberbegriff nicht, hilft die Kammer: Neben „Eiche“ steht nie „Baum“, neben „Hund“ nie „Dackel“.
        guard let theme = right.category, theme == other.category else { return false }
        return HazardWords.isGeneral(right.name, language: right.language) || HazardWords.isGeneral(other.name, language: other.language)
            || isTwin(right.name, other.name)
    }

    /// Zwei übliche Namen für dasselbe.
    private static let twins: [Set<String>] = [["pusteblume", "lowenzahn"], ["katze", "kater"], ["hase", "kaninchen"], ["handy", "smartphone"],
                                               ["sofa", "couch"], ["bagger", "baggerlader"], ["dmuchawiec", "mniszek"], ["soffione", "tarassaco"],
                                               ["paardenbloem", "pluizenbol"], ["dandelion", "dandelion clock"], ["hare", "rabbit"]]
    private static func isTwin(_ a: String, _ b: String) -> Bool { twins.contains([WordPattern.plain(a), WordPattern.plain(b)]) }
}

enum AlbumQuiz {
    /// Kurzform ohne Merkmale: nur Wissensfragen und „Wie heißt das?“.
    static func build(from finds: [(name: String, quiz: [QuizQuestion])], count: Int = 5, seed: UInt64) -> [AlbumQuizItem] {
        build(from: finds.map { QuizSource(name: $0.name, quiz: $0.quiz) }, count: count, seed: seed)
    }

    /// Mischt die Rätsel aus dem Fuchs-Lexikon mit eigenen Bilderrätseln: „Wie heißt das?“ und „Welche Farbe siehst du?“.
    /// `seed` macht die Reihenfolge testbar. Zu den Lieblingsthemen der Familie fragt der Fuchs zuerst.
    static func build(from finds: [QuizSource], count: Int = 5, seed: UInt64, favorites: Set<FindCategory> = []) -> [AlbumQuizItem] {
        var rng = SeededRandom(seed: seed)
        var items: [AlbumQuizItem] = []
        for (index, find) in finds.enumerated() {
            for (qIndex, q) in find.quiz.enumerated() where q.isValid && !find.isGuess {
                items.append(AlbumQuizItem(id: "q\(index)-\(qIndex)", kind: .knowledge, question: q.question, options: q.options,
                                           correct: q.correct, findName: find.name, findIndex: index, language: find.language))
            }
            guard find.hasPicture else { continue }
            if let options = nameOptions(for: find, among: finds, rng: &rng) {
                items.append(AlbumQuizItem(id: "p\(index)", kind: .name, question: T("quiz.whatIsThis"), options: options,
                                           correct: options.firstIndex(of: find.name) ?? 0, findName: find.name, findIndex: index, language: AppLang.effective))
            }
            if let item = colorItem(for: find, index: index, rng: &rng) { items.append(item) }
        }
        items.shuffle(using: &rng)
        if !favorites.isEmpty {
            func isFavorite(_ item: AlbumQuizItem) -> Bool { finds[item.findIndex].category.map(favorites.contains) ?? false }
            items = items.filter(isFavorite) + items.filter { !isFavorite($0) }
        }
        #if DEBUG
        // Bildschirmfotos: `-shotQuiz color` beginnt mit dieser Art Frage.
        if let first = ShotArgs.string("shotQuiz") { items.sort { "\($0.kind)" == first && "\($1.kind)" != first } }
        #endif
        return Array(items.prefix(count))
    }

    /// Drei Namen, von denen genau einer zum Bild passt. `nil`, wenn der Bau dafür nicht genug hergibt.
    private static func nameOptions(for find: QuizSource, among finds: [QuizSource], rng: inout SeededRandom) -> [String]? {
        guard !find.name.isEmpty, !find.isGuess else { return nil }
        var seen = Set<String>()
        var wrong = finds.filter { !$0.name.isEmpty && !$0.isGuess && !NameOverlap.excludes($0, from: find) }
            .sorted { $0.name < $1.name }.filter { seen.insert($0.name).inserted }
        wrong.shuffle(using: &rng)
        // Erst Verwandtes aus derselben Kammer: Eine Taschenuhr neben einem Fisch wäre zu leicht.
        func isNear(_ other: QuizSource) -> Bool { other.category != nil && other.category == find.category }
        var options = [find.name]
        for other in wrong.filter(isNear) + wrong.filter({ !isNear($0) }) where options.count < 3 {
            // Auch die falschen Antworten sind untereinander verschieden.
            if options.dropFirst().allSatisfy({ !NameOverlap.isSame($0, other.name) }) { options.append(other.name) }
        }
        guard options.count == 3 else { return nil }
        options.shuffle(using: &rng)
        return options
    }

    /// Farbfrage, nur wenn der Fund genau eine der vier erkannten Farben hat (sonst wären zwei Antworten richtig).
    private static func colorItem(for find: QuizSource, index: Int, rng: inout SeededRandom) -> AlbumQuizItem? {
        let visible = [KidColor.red, .yellow, .green, .blue].filter { find.traits.contains($0.rawValue) }
        guard visible.count == 1, let right = visible.first else { return nil }
        // Nah verwandte Farben nie nebeneinander: Rot und Orange könnte auch ein Erwachsener verwechseln.
        var wrong = [KidColor.blue, .red, .purple, .green, .yellow].filter { $0 != right && !(right == .blue && $0 == .purple) }
        wrong.shuffle(using: &rng)
        var options = [right] + wrong.prefix(2)
        options.shuffle(using: &rng)
        let language = AppLang.effective
        return AlbumQuizItem(id: "c\(index)", kind: .color, question: T("quiz.color"), options: options.map { $0.title(in: language) },
                             correct: options.firstIndex(of: right) ?? 0, findName: find.name, findIndex: index, language: language)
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
                     band: AgeBand = .current, calendar: Calendar = TextLanguage.calendar) -> WeekReport {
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
            if logged || Mission.isDone(Mission.ofTheDay(day, band: band, calendar: calendar), finds: week, on: day, calendar: calendar) { days += 1 }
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
