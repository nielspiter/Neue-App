import Foundation
import PhotoCore

// Alles, was ein Kind tun soll, steht hier fest in der App und ist geprüft: nach Alter und nach Art des Funds.
// Die KI schreibt keine Aufgaben, und was sie dazu schickt, zeigt die App nicht.

// MARK: - Entdecker-Aufgabe des Tages (auf dem Gerät, ohne KI geprüft)

struct Mission: Identifiable, Hashable {
    let id: String
    /// Eines dieser Merkmale (oder die Kategorie) reicht.
    let traits: [String]
    let category: FindCategory?
    let symbol: String
    /// Merkmal und Kategorie müssen beide passen: Ein „Spielzeug mit Rädern“ ist kein echtes Auto.
    var needsBoth = false

    var title: String { T("mission.\(id)") }

    /// Farbfleck hinter der Aufgabe (neue Gestaltung): nur, wenn sie allein nach einer Farbe fragt. „Etwas, das wächst“ hat keinen.
    var dotColor: KidColor? {
        guard traits.count == 1, category == nil, let trait = traits.first else { return nil }
        return KidColor(rawValue: trait)
    }

    func isMet(by find: Find) -> Bool {
        let hasTrait = !find.traits.isDisjoint(with: traits)
        let hasCategory = category != nil && find.category == category
        return needsBoth ? hasTrait && hasCategory : hasTrait || hasCategory
    }

    /// 3 bis 5 Jahre: nur drinnen, nichts mit Rädern, Strom, Metall, Kleinteilen und keine Tiere.
    private static let small: [Mission] = [
        Mission(id: "in.red", traits: ["red"], category: nil, symbol: "circle.fill"),
        Mission(id: "in.toy", traits: [], category: .toys, symbol: "teddybear.fill"),
        Mission(id: "in.blue", traits: ["blue"], category: nil, symbol: "circle.fill"),
        Mission(id: "in.soft", traits: ["soft"], category: nil, symbol: "cloud.fill"),
        Mission(id: "in.wood", traits: ["made_of_wood"], category: nil, symbol: "chair.fill"),
        Mission(id: "in.yellow", traits: ["yellow"], category: nil, symbol: "sun.max.fill"),
        Mission(id: "in.round", traits: ["round"], category: nil, symbol: "circle.circle"),
        Mission(id: "in.green", traits: ["green"], category: nil, symbol: "circle.fill"),
        Mission(id: "in.big", traits: ["huge"], category: .home, symbol: "sofa.fill")
    ]

    /// 6 bis 8 Jahre: auch draußen, Tiere und Pflanzen nur anschauen.
    private static let middle: [Mission] = [
        Mission(id: "red", traits: ["red"], category: nil, symbol: "circle.fill"),
        Mission(id: "round", traits: ["round"], category: nil, symbol: "circle.circle"),
        Mission(id: "wheels", traits: ["has_wheels"], category: .toys, symbol: "car.fill", needsBoth: true),
        Mission(id: "alive", traits: ["alive"], category: .animals, symbol: "ladybug.fill"),
        Mission(id: "soft", traits: ["soft"], category: nil, symbol: "cloud.fill"),
        Mission(id: "green", traits: ["green", "grows"], category: .plants, symbol: "leaf.fill"),
        Mission(id: "wood", traits: ["made_of_wood"], category: nil, symbol: "tree.fill"),
        Mission(id: "sound", traits: ["makes_sound"], category: nil, symbol: "speaker.wave.2.fill"),
        Mission(id: "stone", traits: ["made_of_stone"], category: .nature, symbol: "mountain.2.fill"),
        Mission(id: "yellow", traits: ["yellow"], category: nil, symbol: "sun.max.fill")
    ]

    /// 9 bis 11 Jahre: dazu Metall, Kleines, Strom und Fliegendes.
    private static let big: [Mission] = middle + [
        Mission(id: "metal", traits: ["made_of_metal", "shiny"], category: nil, symbol: "wrench.adjustable.fill"),
        Mission(id: "tiny", traits: ["tiny"], category: nil, symbol: "magnifyingglass"),
        Mission(id: "electric", traits: ["uses_electricity"], category: .tech, symbol: "bolt.fill"),
        Mission(id: "flies", traits: ["flies"], category: nil, symbol: "bird.fill")
    ]

    static let all: [Mission] = small + big

    static func list(for band: AgeBand) -> [Mission] {
        switch band {
        case .small: return small
        case .middle: return middle
        case .big: return big
        }
    }

    /// Jeden Tag eine andere Aufgabe, je Altersstufe vorhersehbar (kein Zufall, kein Druck).
    static func ofTheDay(_ date: Date = .now, band: AgeBand = .current, calendar: Calendar = TextLanguage.calendar) -> Mission {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let choice = list(for: band)
        return choice[day % choice.count]
    }

    /// Die Aufgabe für die Startseite (Bildschirmfotos: `-shotMission red` zeigt eine bestimmte).
    static func today(_ date: Date = .now) -> Mission {
        ShotArgs.string("shotMission").flatMap { id in all.first { $0.id == id } } ?? ofTheDay(date)
    }

    /// Was der Fuchs vorliest: die Aufgabe und immer der Satz, dass ein Erwachsener dabei ist.
    var spoken: [String] { [title, T("task.adult")] }

    /// Wurde die Aufgabe heute schon erfüllt?
    static func isDone(_ mission: Mission, finds: [Find], on date: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        finds.contains { calendar.isDate($0.date, inSameDayAs: date) && mission.isMet(by: $0) }
    }
}

// MARK: - „Und jetzt du“ zu einem Fund

/// Feste kleine Aufgabe zum Malen, Erzählen oder Nachdenken. Keine führt nach draußen oder verlangt, den Fund anzufassen.
struct FindTask: Equatable {
    /// Art des Funds.
    enum Theme: String, CaseIterable { case animal, plant, vehicle, food, outside, thing }

    let id: String
    var title: String { T("task.\(id)") }
    var spoken: [String] { [title, T("task.adult")] }

    static func theme(kind: String, category: FindCategory) -> Theme {
        switch kind {
        case "animal": return .animal
        case "plant", "fungus": return .plant
        case "vehicle": return .vehicle
        case "food": return .food
        case "rock", "sky", "building": return .outside
        default: break
        }
        switch category {
        case .animals: return .animal
        case .plants: return .plant
        case .vehicles: return .vehicle
        case .food: return .food
        case .nature, .buildings: return .outside
        case .home, .tech, .toys: return .thing
        }
    }

    static func choices(band: AgeBand, theme: Theme, level: SafetyLevel) -> [FindTask] {
        let any = [FindTask(id: "\(band.word).any1"), FindTask(id: "\(band.word).any2")]
        // Dinge, die nicht sicher harmlos sind: nur das, was ganz ohne den Fund geht (malen und erzählen). „Rate, woraus das gemacht
        // ist“ lädt zum Befühlen ein und kommt darum nur bei Stuhl, Ball und Co.
        return level >= .askFirst ? any : [FindTask(id: "\(band.word).\(theme.rawValue)")] + any
    }

    /// Je Fund immer dieselbe Aufgabe, über die Funde verteilt.
    static func pick(for analysis: FindAnalysis, band: AgeBand = .current) -> FindTask {
        let list = choices(band: band, theme: theme(kind: analysis.subjectKind, category: analysis.kind), level: analysis.effectiveSafety)
        return list[analysis.name.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF } % list.count]
    }

    static var allIDs: [String] {
        AgeBand.allCases.flatMap { band in (Theme.allCases.map(\.rawValue) + ["any1", "any2"]).map { "\(band.word).\($0)" } }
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
        MonthChallenge(id: "nature", category: .nature, target: 4),
        MonthChallenge(id: "toys", category: .toys, target: 4)
    ]

    /// 3 bis 5: nur Dinge zu Hause und Spielsachen. Fahrzeuge erst ab 9, und dann nur aus der Ferne.
    static func list(for band: AgeBand) -> [MonthChallenge] {
        let allowed: [String]
        switch band {
        case .small: allowed = ["home", "toys"]
        case .middle: allowed = ["pages", "animals", "plants", "home", "nature", "toys"]
        case .big: allowed = ["pages", "animals", "plants", "vehicles", "home", "nature"]
        }
        return allowed.compactMap { id in all.first { $0.id == id } }
    }

    static func ofTheMonth(_ date: Date = .now, band: AgeBand = .current, calendar: Calendar = TextLanguage.calendar) -> MonthChallenge {
        let c = calendar.dateComponents([.year, .month], from: date)
        let choice = list(for: band)
        return choice[((c.year ?? 0) * 12 + (c.month ?? 0)) % choice.count]
    }

    func progress(finds: [Find], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let month = finds.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        if let category { return min(target, month.filter { $0.category == category }.count) }
        return min(target, Set(month.map(\.category)).count)
    }
}
