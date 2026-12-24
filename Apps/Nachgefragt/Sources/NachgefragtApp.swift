import SwiftUI
import UIKit
import PhotoCore

@main
struct NachgefragtApp: App {
    @State private var core: CoreServices
    @State private var store = NoteStore()
    @State private var asker = Asker()
    @State private var reader = Reader()
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @Environment(\.scenePhase) private var scenePhase

    init() {
        ScreenshotSupport.prepare()
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoNotes.data(for: .question))
        AppLanguageChoice.syncCore()
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: {
                    AppRecipe.apply($0)
                    // Nach „Begrüßung neu starten“ geht es auf der Startseite weiter, nicht im Profil.
                    asker.path = []
                },
                // Keine Plan-Seite: nach dem Einstieg sofort der Fragen-Bildschirm.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(asker)
            .environment(reader)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale(for: AppLanguageChoice(rawValue: language) ?? .system))
            .environment(\.onboardingHero, AnyView(ExampleNote()))
            .environment(\.paywallHero, AnyView(FoldedNoteMark(side: 56)))
            .modifier(TextSizeModifier(size: TextSize(rawValue: textSize) ?? .large))
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                store.reloadIfNeeded()
                asker.dayChanged()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                asker.dayChanged()
            }
        }
    }
}

/// Grundgröße der Schrift aus dem Profil auf die ganze App anwenden. Wer im iPhone schon größer eingestellt hat,
/// behält die größere Schrift: Die App macht Text nie kleiner als das iPhone.
struct TextSizeModifier: ViewModifier {
    let size: TextSize
    @Environment(\.dynamicTypeSize) private var phoneSize

    func body(content: Content) -> some View {
        content.dynamicTypeSize(Self.resolved(size, phone: phoneSize))
    }

    static func resolved(_ size: TextSize, phone: DynamicTypeSize) -> DynamicTypeSize {
        guard let choice = size.dynamicType else { return phone }
        return max(swiftUISize(choice), phone)
    }

    static func swiftUISize(_ choice: DynamicTypeSizeChoice) -> DynamicTypeSize {
        switch choice {
        case .xxxLarge: return .xxxLarge
        case .accessibility1: return .accessibility1
        case .accessibility3: return .accessibility3
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (Startargumente in screenshots.txt).
@MainActor
enum ScreenshotSupport {
    /// `-startTab ask|scam|notes`
    static var startTab: MainTab? { UserDefaults.standard.string(forKey: "startTab").flatMap(MainTab.init(rawValue:)) }
    /// `-seedDemo YES`: Beispiel-Zettel anlegen.
    static var seedsDemo: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    /// `-shotNote question|scam`: den Beispiel-Zettel dieser Art öffnen.
    static var openNote: AskMode? { UserDefaults.standard.string(forKey: "shotNote").flatMap(AskMode.init(rawValue:)) }
    /// `-shotProfile YES`: Profil öffnen.
    static var opensProfile: Bool { UserDefaults.standard.bool(forKey: "shotProfile") }
    /// `-shotConsentAsk YES`: Zustimmungs-Seite zeigen.
    static var showsConsent: Bool { UserDefaults.standard.bool(forKey: "shotConsentAsk") }

    /// `-shotReport YES`, `-shotAftermath YES`, `-shotCrisis YES`: diese Seiten öffnen bzw. zeigen.
    static var showsReport: Bool { UserDefaults.standard.bool(forKey: "shotReport") }
    static var showsAftermath: Bool { UserDefaults.standard.bool(forKey: "shotAftermath") }
    static var showsCrisis: Bool { UserDefaults.standard.bool(forKey: "shotCrisis") }
    /// `-shotPart step.1`: dieses Stück des Zettels als „wird gerade vorgelesen“ markieren.
    static var readPart: String? { UserDefaults.standard.string(forKey: "shotPart") }

    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    static func prepare() {
        // Bildschirmfotos sollen nicht vorlesen.
        if isShot { UserDefaults.standard.set(false, forKey: Prefs.readAloud) }
    }

    static func seedIfRequested(store: NoteStore) {
        guard seedsDemo, store.notes.isEmpty else { return }
        let question = DemoNotes.note(for: .question)
        let scam = DemoNotes.note(for: .scam)
        let now = Date()
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 26), mode: .question, question: T("demo.q.question"), photoCount: 1, note: question))
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 3), mode: .scam, question: T("demo.scam.question"), photoCount: 1, note: scam))
        var second = question
        second.title = T("demo.q2.title")
        second.shortAnswer = T("demo.q2.answer")
        second.steps = [T("demo.q2.step1"), T("demo.q2.step2")]
        second.more = ""
        second.unsure = ""
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 50), mode: .question, question: T("demo.q2.question"), photoCount: 0, note: second))
    }
}
