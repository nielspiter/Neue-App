import SwiftUI
import PhotoCore

@main
struct NachgefragtApp: App {
    @State private var core: CoreServices
    @State private var store = NoteStore()
    @State private var asker = Asker()
    @State private var reader = Reader()
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue

    init() {
        ScreenshotSupport.prepare()
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoNotes.data(for: .question))
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                // Keine Plan-Seite: nach dem Einstieg sofort der Fragen-Bildschirm.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(asker)
            .environment(reader)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
            .modifier(TextSizeModifier(size: TextSize(rawValue: textSize) ?? .large))
        }
    }
}

/// Grundgröße der Schrift aus dem Profil auf die ganze App anwenden.
struct TextSizeModifier: ViewModifier {
    let size: TextSize

    @ViewBuilder
    func body(content: Content) -> some View {
        if let choice = size.dynamicType {
            content.dynamicTypeSize(Self.swiftUISize(choice))
        } else {
            content
        }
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

    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    static func prepare() {
        // Bildschirmfotos sollen nicht vorlesen.
        if isShot { UserDefaults.standard.set(false, forKey: Prefs.readAloud) }
    }

    static func seedIfRequested(store: NoteStore) {
        guard seedsDemo, store.notes.isEmpty,
              let question = DemoNotes.decoded(for: .question),
              let scam = DemoNotes.decoded(for: .scam) else { return }
        let now = Date()
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 26), mode: .question, question: T("demo.q.question"), photoCount: 1, note: question))
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 3), mode: .scam, question: T("demo.scam.question"), photoCount: 1, note: scam))
        var second = question
        second.title = T("demo.q2.title")
        second.shortAnswer = T("demo.q2.answer")
        second.steps = [T("demo.q2.step1"), T("demo.q2.step2")]
        second.more = ""
        second.spoken = ""
        store.add(Zettel(date: now.addingTimeInterval(-3_600 * 50), mode: .question, question: T("demo.q2.question"), photoCount: 0, note: second))
    }
}
