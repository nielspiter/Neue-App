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
        OpenAppReminders.start()
        ScreenshotSupport.prepare()
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        AppLanguageChoice.syncCore()
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            KlariloRoot()
                .environment(core)
                .environment(store)
                .environment(asker)
                .environment(reader)
                .environment(\.locale, AppLanguageChoice.locale(for: AppLanguageChoice(rawValue: language) ?? .system))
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

extension View {
    /// Blätter und Vollbildseiten übernehmen die Schriftgröße der App nicht von selbst; ohne dies stünde dort die kleinere vom iPhone.
    func keepsTextSize() -> some View { modifier(KeepsTextSize()) }
}

private struct KeepsTextSize: ViewModifier {
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue

    func body(content: Content) -> some View {
        content.modifier(TextSizeModifier(size: TextSize(rawValue: textSize) ?? .large))
    }
}

/// Nur für automatische Bildschirmfotos in der CI (Startargumente in screenshots.txt).
@MainActor
enum ScreenshotSupport {
    /// `-startTab ask|scam|notes`
    static var startTab: MainTab? { UserDefaults.standard.string(forKey: "startTab").flatMap(MainTab.init(rawValue:)) }
    /// `-seedDemo YES`: Beispiel-Antworten anlegen (ersetzt vorhandene).
    static var seedsDemo: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    /// `-shotNote question|scam`: die neueste Beispiel-Antwort dieser Art öffnen.
    static var openNote: AskMode? { UserDefaults.standard.string(forKey: "shotNote").flatMap(AskMode.init(rawValue:)) }
    /// `-shotNote harmless`: das neueste Beispiel mit dem Urteil „Kein klares Zeichen gefunden“ öffnen.
    static var opensHarmless: Bool { UserDefaults.standard.string(forKey: "shotNote") == "harmless" }
    /// `-shotProfile YES`: Profil öffnen.
    static var opensProfile: Bool { UserDefaults.standard.bool(forKey: "shotProfile") }
    /// `-shotConsentAsk YES`: Zustimmungs-Seite zeigen.
    static var showsConsent: Bool { UserDefaults.standard.bool(forKey: "shotConsentAsk") }

    /// `-shotDeleted YES`: die neueste Antwort löschen, damit „Rückgängig“ zu sehen ist.
    static var showsDeleted: Bool { UserDefaults.standard.bool(forKey: "shotDeleted") }

    /// `-shotReport YES`, `-shotAftermath YES`, `-shotCrisis YES`: diese Seiten öffnen bzw. zeigen.
    static var showsReport: Bool { UserDefaults.standard.bool(forKey: "shotReport") }
    static var showsAftermath: Bool { UserDefaults.standard.bool(forKey: "shotAftermath") }
    /// `-shotHappened money|password|program|click|all`: das Hilfeblatt gleich mit dieser Antwort.
    static var aftermath: Aftermath? { UserDefaults.standard.string(forKey: "shotHappened").flatMap(Aftermath.init(rawValue:)) }
    /// `-shotWays YES`: auf „Betrug?“ die Wege hinter „Anders zeigen“ offen.
    static var showsWays: Bool { UserDefaults.standard.bool(forKey: "shotWays") }
    /// `-shotNoAnswer question|scam`: Meldung „Keine Internetverbindung“ mit allem, was dazu gehört.
    static var noAnswer: AskMode? { UserDefaults.standard.string(forKey: "shotNoAnswer").flatMap(AskMode.init(rawValue:)) }
    /// `-shotWaiting YES`: „Fragen“, während die Antwort geschrieben wird.
    static var showsWaiting: Bool { UserDefaults.standard.bool(forKey: "shotWaiting") }
    static var offlineMessage: String? { AnalysisError.offline.errorDescription }
    /// `-shotPaywallAfter question|scam`: Bezahlseite, wie sie nach einer Frage erscheint (mit `-showPaywall YES`).
    static var paywallAfter: AskMode? { UserDefaults.standard.string(forKey: "shotPaywallAfter").flatMap(AskMode.init(rawValue:)) }
    static var showsCrisis: Bool { UserDefaults.standard.bool(forKey: "shotCrisis") }
    /// `-shotEmergency YES`: Notruf auf „Fragen“ zeigen.
    static var showsEmergency: Bool { UserDefaults.standard.bool(forKey: "shotEmergency") }
    /// `-shotPart step.1`: dieses Stück der Antwort als „wird gerade vorgelesen“ markieren.
    static var readPart: String? { UserDefaults.standard.string(forKey: "shotPart") }

    /// `-shotListening YES`: „Fragen“ beim Zuhören mit einem Beispielsatz (Testfassung).
    static var showsListening: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotListening")
        #else
        return false
        #endif
    }
    static let listeningSample: SpeechInput = {
        #if DEBUG
        return SpeechInput(sample: T("demo.q.question"))
        #else
        return SpeechInput()
        #endif
    }()
    /// `-shotQuestion 1|2`: Seite des Einstiegs (Schriftgröße, Vorlesen).
    static var introPage: Int { UserDefaults.standard.integer(forKey: "shotQuestion") }
    /// `-shotSearch YES`: Suche in „Antworten“ geöffnet, mit Filter.
    static var showsSearch: Bool { UserDefaults.standard.bool(forKey: "shotSearch") }

    /// `-shotScam long|photo|unclear`: die oberste Prüfung mit langer Nachricht, nur mit Foto oder mit dem Urteil „Unklar“ (Testfassung).
    static var scamSample: String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotScam")
        #else
        return nil
        #endif
    }
    /// `-shotNobody YES`: Beispiele ohne Vertrauensperson (Testfassung).
    static var hasNobody: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotNobody")
        #else
        return false
        #endif
    }

    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    static func prepare() {
        // Bildschirmfotos sollen nicht vorlesen.
        if isShot { UserDefaults.standard.set(false, forKey: Prefs.readAloud) }
    }

    static func seedIfRequested(store: NoteStore) {
        guard seedsDemo else { return }
        store.deleteAll()
        for zettel in samples(now: .now) { store.add(zettel) }
        // Damit „… anrufen“ zu sehen ist: ausgedachter Name, Nummer aus dem Bereich, den die Bundesnetzagentur für Filme freihält.
        UserDefaults.standard.set(hasNobody ? "" : T("demo.person"), forKey: Prefs.trustedName)
        UserDefaults.standard.set(hasNobody ? "" : "+49 171 39200 01", forKey: Prefs.trustedPhone)
    }

    /// Die oberste Prüfung der Beispiele, auf Wunsch in einem Sonderfall.
    private static func scamZettel(date: Date) -> Zettel {
        let note = DemoNotes.note(for: .scam)
        switch scamSample {
        case "long":
            return Zettel(date: date, mode: .scam, question: T("demo.scam.long"), photoCount: 0, note: note, source: .text)
        case "photo":
            return Zettel(date: date, mode: .scam, question: "", photoCount: 1, note: note, source: .photo)
        case "unclear":
            let unclear = HelperNote(
                mode: "scam", title: T("net.title.unclear"), shortAnswer: T("net.answer.unclear"),
                scam: HelperNote.ScamPart(verdict: "unclear", whatToDo: [T("net.todo.trusted"), T("net.todo.keep")])
            )
            return Zettel(date: date, mode: .scam, question: T("demo.call.question"), photoCount: 0, note: unclear, source: .call)
        default:
            return Zettel(date: date, mode: .scam, question: T("demo.scam.question"), photoCount: 0, note: note, source: .text)
        }
    }

    /// Fünf Beispiele: zwei von heute, drei von gestern.
    static func samples(now: Date, calendar: Calendar = TextLanguage.calendar) -> [Zettel] {
        func at(_ daysAgo: Int, _ hour: Int, _ minute: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now)) ?? now
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }
        let size = HelperNote(
            title: T("demo.q2.title"), shortAnswer: T("demo.q2.answer"), steps: [T("demo.q2.step1"), T("demo.q2.step2")]
        )
        let call = HelperNote(
            mode: "scam", title: T("demo.call.title"), shortAnswer: T("demo.call.answer"),
            scam: HelperNote.ScamPart(verdict: "likely_harmless")
        )
        let order = HelperNote(title: T("demo.q3.title"), shortAnswer: T("demo.q3.answer"))
        return [
            scamZettel(date: at(0, 9, 44)),
            Zettel(date: at(0, 9, 41), mode: .question, question: T("demo.q.question"), photoCount: 0, note: DemoNotes.note(for: .question)),
            Zettel(date: at(1, 16, 5), mode: .question, question: T("demo.q2.question"), photoCount: 0, note: size),
            Zettel(date: at(1, 11, 30), mode: .scam, question: T("demo.call.question"), photoCount: 0, note: call, source: .call),
            Zettel(date: at(1, 10, 12), mode: .question, question: T("demo.q3.question"), photoCount: 0, note: order)
        ]
    }
}
