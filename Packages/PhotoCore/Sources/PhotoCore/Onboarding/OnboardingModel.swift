import Foundation

/// Eine Antwortmöglichkeit mit großem Knopf.
public struct OnboardingOption: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let systemImage: String?
    /// Bei Mehrfachauswahl: Diese Antwort schließt alle anderen aus (z. B. „Nichts davon").
    /// Die Kennung `none` gilt immer als ausschließend.
    public let isExclusive: Bool

    public init(_ id: String, title: String, subtitle: String? = nil, systemImage: String? = nil, isExclusive: Bool = false) {
        self.isExclusive = isExclusive || id == "none"
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
    }
}

/// Eine Ergebniszeile unter dem Beispielfoto der Begrüßung, z. B. „go → went" und „simple past".
public struct ShowcaseLine: Identifiable, Hashable, Sendable {
    public var id: String { title + (detail ?? "") }
    public let title: String
    public let detail: String?
    public let systemImage: String?

    public init(_ title: String, detail: String? = nil, systemImage: String? = nil) {
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
    }
}

/// Eine Frage im Fragebogen am Anfang.
public struct OnboardingQuestion: Identifiable {
    public enum Kind {
        /// Erklärseite ohne Antwort.
        case info(systemImage: String, bullets: [String])
        /// Erklärseite mit einem echten Beispiel: Foto aus der App (Dateiname oder Bilder-Katalog), darunter
        /// zwei bis drei Ergebniszeilen und ein kleiner Satz (z. B. was gratis ist). Zeigt, was die App kann,
        /// statt es nur zu behaupten. Das Beispiel muss ein echtes Ergebnis der App sein.
        case showcase(imageName: String, lines: [ShowcaseLine], footnote: String?)
        /// Eine Antwort aus mehreren.
        case choice([OnboardingOption])
        /// Mehrere Antworten möglich (gespeichert als Komma-Liste).
        case multiChoice([OnboardingOption])
        /// Zahl mit Einheit, Startwert kann von früheren Antworten abhängen.
        case number(unit: String, range: ClosedRange<Double>, step: Double, defaultValue: (OnboardingAnswers) -> Double)
        /// Geburtsjahr (für die Altersgrenze).
        case birthYear
    }

    public let id: String
    public let title: String
    public let subtitle: String?
    public let kind: Kind
    /// Frage nur zeigen, wenn diese Bedingung erfüllt ist.
    public let isVisible: (OnboardingAnswers) -> Bool
    /// Frage darf ohne Antwort übersprungen werden („Überspringen" unter dem Knopf).
    public let isSkippable: Bool

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        kind: Kind,
        isSkippable: Bool = false,
        isVisible: @escaping (OnboardingAnswers) -> Bool = { _ in true }
    ) {
        self.isSkippable = isSkippable
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.kind = kind
        self.isVisible = isVisible
    }

    var needsAnswer: Bool {
        if case .info = kind { return false }
        if case .showcase = kind { return false }
        return true
    }
}

/// Alle Antworten, gespeichert nur auf dem Gerät.
public struct OnboardingAnswers: Codable, Equatable, Sendable {
    public var values: [String: String]

    public init(values: [String: String] = [:]) { self.values = values }

    public subscript(id: String) -> String? {
        get { values[id] }
        set { values[id] = newValue }
    }

    public func double(_ id: String) -> Double? { values[id].flatMap(Double.init) }
    public func int(_ id: String) -> Int? { values[id].flatMap { Int($0) ?? Double($0).map { Int($0) } } }
    public func list(_ id: String) -> [String] {
        (values[id] ?? "").split(separator: ",").map(String.init).filter { !$0.isEmpty }
    }
}

/// Speichert Antworten und den Stand des Einstiegs (Fragebogen, Plan, fertig) lokal.
public enum OnboardingStore {
    private static let answersKey = "core.onboarding.answers"

    public static func load() -> OnboardingAnswers {
        guard let data = UserDefaults.standard.data(forKey: answersKey),
              let answers = try? JSONDecoder().decode(OnboardingAnswers.self, from: data) else { return OnboardingAnswers() }
        return answers
    }

    public static func save(_ answers: OnboardingAnswers) {
        if let data = try? JSONEncoder().encode(answers) {
            UserDefaults.standard.set(data, forKey: answersKey)
        }
    }

    /// Bei welcher Frage der Nutzer zuletzt war.
    static var savedIndex: Int {
        get { UserDefaults.standard.integer(forKey: indexKey) }
        set { UserDefaults.standard.set(newValue, forKey: indexKey) }
    }
    private static let indexKey = "core.onboarding.index"

    public static func reset() {
        UserDefaults.standard.removeObject(forKey: answersKey)
        UserDefaults.standard.removeObject(forKey: indexKey)
        UserDefaults.standard.removeObject(forKey: CoreRootStage.storageKey)
    }
}

enum CoreRootStage: Int {
    case questions = 0, plan = 1, done = 2
    static let storageKey = "core.stage"
}
